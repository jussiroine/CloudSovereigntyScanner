function Start-SovereigntyScan {
    <#
    .SYNOPSIS
        Interactive cloud data sovereignty scanner.
    .DESCRIPTION
        Scans Entra ID, Azure, Microsoft 365, and Power Platform services to report
        data locations and classify them against EU/EEA, US, and APAC sovereignty boundaries.
        Displays results in a rich terminal UI and optionally exports an HTML report.
    .EXAMPLE
        Start-SovereigntyScan
    #>
    [CmdletBinding()]
    param()

    # =====================================================================
    #  STEP 0 — Prerequisites & Banner
    # =====================================================================
    $script:UseBasicUI = $false
    Show-Banner
    Write-Host "  Checking prerequisites..." -ForegroundColor White
    $prereqOk = Test-ScannerPrerequisites
    Write-Host ""

    # =====================================================================
    #  STEP 1 — Select sovereignty boundaries
    # =====================================================================
    Write-Host "  ╔══════════════════════════════════════════════════════╗" -ForegroundColor Blue
    Write-Host "  ║   Step 1: Select Target Sovereignty Boundaries     ║" -ForegroundColor Blue
    Write-Host "  ╚══════════════════════════════════════════════════════╝" -ForegroundColor Blue
    Write-Host ""

    $boundaryOptions = @(
        @{ Key = '1'; Name = 'EU/EEA';         Desc = 'European Union / European Economic Area' }
        @{ Key = '2'; Name = 'United States';   Desc = 'United States of America' }
        @{ Key = '3'; Name = 'APAC';            Desc = 'Asia-Pacific (Australia, Japan, India, SEA, Korea, etc.)' }
        @{ Key = '4'; Name = 'United Kingdom';  Desc = 'United Kingdom (post-Brexit, separate from EU/EEA)' }
        @{ Key = '5'; Name = 'Canada';          Desc = 'Canada' }
        @{ Key = 'A'; Name = 'ALL';             Desc = 'All of the above' }
    )

    $targetBoundaries = Select-Boundaries -Options $boundaryOptions
    if (-not $targetBoundaries -or $targetBoundaries.Count -eq 0) {
        Write-Host "  No boundaries selected. Defaulting to EU/EEA + US + APAC." -ForegroundColor Yellow
        $targetBoundaries = @('EU/EEA', 'United States', 'APAC')
    }

    Write-Host ""
    Write-Host "  Selected boundaries: $($targetBoundaries -join ', ')" -ForegroundColor Green
    Write-Host ""

    # =====================================================================
    #  STEP 2 — Select services to scan
    # =====================================================================
    Write-Host "  ╔══════════════════════════════════════════════════════╗" -ForegroundColor Blue
    Write-Host "  ║   Step 2: Select Services to Scan                  ║" -ForegroundColor Blue
    Write-Host "  ╚══════════════════════════════════════════════════════╝" -ForegroundColor Blue
    Write-Host ""

    $serviceAvailability = Get-ServiceAvailability

    $selectedServices = Select-Services -Services $serviceAvailability
    if (-not $selectedServices -or $selectedServices.Count -eq 0) {
        Write-Host "  No services selected. Exiting." -ForegroundColor Red
        return
    }

    # Additional M365 options
    $scanExchange = $false
    $scanSharePoint = $false
    $detailedMailboxScan = $false

    if ('ExchangeOnline' -in $selectedServices) {
        $scanExchange = $true
        $response = Read-Host "  Scan individual mailbox locations? (slower for large tenants) (y/N)"
        $detailedMailboxScan = $response -match '^[Yy]'
    }
    if ('SharePointOnline' -in $selectedServices) {
        $scanSharePoint = $true
    }

    Write-Host ""

    # =====================================================================
    #  STEP 3 — Authenticate to selected services
    # =====================================================================
    Write-Host "  ╔══════════════════════════════════════════════════════╗" -ForegroundColor Blue
    Write-Host "  ║   Step 3: Authentication                           ║" -ForegroundColor Blue
    Write-Host "  ╚══════════════════════════════════════════════════════╝" -ForegroundColor Blue
    Write-Host ""

    $connectedServices = [System.Collections.Generic.List[string]]::new()
    $selectedSubscriptions = @()

    # Determine required auth sessions
    $authRequired = [System.Collections.Generic.List[string]]::new()
    if ('EntraID' -in $selectedServices) { $authRequired.Add('Graph') }
    if ('Azure' -in $selectedServices) { $authRequired.Add('Azure') }
    if ('ExchangeOnline' -in $selectedServices) {
        $authRequired.Add('Graph')   # Need Graph for tenant info
        $authRequired.Add('ExchangeOnline')
    }
    if ('SharePointOnline' -in $selectedServices) {
        $authRequired.Add('Graph')   # Need Graph for tenant info / admin URL
        $authRequired.Add('SharePointOnline')
    }
    if ('PowerPlatform' -in $selectedServices) { $authRequired.Add('PowerPlatform') }

    $authRequired = $authRequired | Select-Object -Unique

    foreach ($svc in $authRequired) {
        $success = Connect-Service -ServiceName $svc
        if ($success) {
            $connectedServices.Add($svc)
        }
        else {
            Write-Host "  Skipping $svc due to authentication failure." -ForegroundColor Yellow
        }
    }

    # Select Azure subscriptions if Azure is connected
    if ('Azure' -in $connectedServices -and 'Azure' -in $selectedServices) {
        $selectedSubscriptions = Select-AzureSubscriptions
    }

    Write-Host ""

    # =====================================================================
    #  STEP 4 — Run scans
    # =====================================================================
    Write-Host "  ╔══════════════════════════════════════════════════════╗" -ForegroundColor Blue
    Write-Host "  ║   Step 4: Scanning Data Locations                  ║" -ForegroundColor Blue
    Write-Host "  ╚══════════════════════════════════════════════════════╝" -ForegroundColor Blue
    Write-Host ""

    $allResults = [System.Collections.Generic.List[PSCustomObject]]::new()

    try {
        # --- Entra ID ---
        if ('EntraID' -in $selectedServices -and 'Graph' -in $connectedServices) {
            $entraResults = Get-EntraIdLocations -TargetBoundaries $targetBoundaries
            if ($entraResults) { $entraResults | ForEach-Object { $allResults.Add($_) } }
            Write-Host ""
        }

        # --- Azure ---
        if ('Azure' -in $selectedServices -and 'Azure' -in $connectedServices) {
            $azureResults = Get-AzureResourceLocations -TargetBoundaries $targetBoundaries -Subscriptions $selectedSubscriptions
            if ($azureResults) { $azureResults | ForEach-Object { $allResults.Add($_) } }
            Write-Host ""
        }

        # --- Microsoft 365 ---
        if (('ExchangeOnline' -in $selectedServices -or 'SharePointOnline' -in $selectedServices) -and
            ('ExchangeOnline' -in $connectedServices -or 'SharePointOnline' -in $connectedServices)) {
            $m365Results = Get-M365DataLocations -TargetBoundaries $targetBoundaries `
                -ScanExchange:$scanExchange `
                -ScanSharePoint:$scanSharePoint `
                -DetailedMailboxScan:$detailedMailboxScan
            if ($m365Results) { $m365Results | ForEach-Object { $allResults.Add($_) } }
            Write-Host ""
        }

        # --- Power Platform ---
        if ('PowerPlatform' -in $selectedServices -and 'PowerPlatform' -in $connectedServices) {
            $ppResults = Get-PowerPlatformLocations -TargetBoundaries $targetBoundaries
            if ($ppResults) { $ppResults | ForEach-Object { $allResults.Add($_) } }
            Write-Host ""
        }
    }
    catch {
        Write-Warning "An error occurred during scanning: $_"
    }

    # =====================================================================
    #  STEP 5 — Display results
    # =====================================================================
    if ($allResults.Count -eq 0) {
        Write-Host "  No data locations found. Check your service selections and permissions." -ForegroundColor Yellow
    }
    else {
        Write-Host "  ╔══════════════════════════════════════════════════════╗" -ForegroundColor Blue
        Write-Host "  ║   Step 5: Results                                  ║" -ForegroundColor Blue
        Write-Host "  ╚══════════════════════════════════════════════════════╝" -ForegroundColor Blue
        Write-Host ""

        Show-Results -Results $allResults -TargetBoundaries $targetBoundaries
    }

    # =====================================================================
    #  STEP 6 — Export HTML report
    # =====================================================================
    if ($allResults.Count -gt 0) {
        Write-Host ""
        $exportResponse = Read-Host "  Export HTML report? (Y/n)"
        if ($exportResponse -eq '' -or $exportResponse -match '^[Yy]') {
            $tenantName = if ($script:TenantInfo.TenantName) { $script:TenantInfo.TenantName } else { 'Unknown' }
            $reportPath = Export-SovereigntyReport -Results $allResults -TargetBoundaries $targetBoundaries -TenantName $tenantName

            if ($reportPath) {
                $openResponse = Read-Host "  Open report in browser? (Y/n)"
                if ($openResponse -eq '' -or $openResponse -match '^[Yy]') {
                    Start-Process $reportPath
                }
            }
        }
    }

    # =====================================================================
    #  STEP 7 — Cleanup
    # =====================================================================
    Write-Host ""
    $dcResponse = Read-Host "  Disconnect from all services? (Y/n)"
    if ($dcResponse -eq '' -or $dcResponse -match '^[Yy]') {
        Disconnect-AllServices
    }

    Write-Host "  Scan complete. Thank you for using Cloud Sovereignty Scanner." -ForegroundColor Cyan
    Write-Host ""
}

# =========================================================================
#  Helper functions for the interactive flow
# =========================================================================

function Select-Boundaries {
    [CmdletBinding()]
    param([Parameter(Mandatory)][array]$Options)

    foreach ($opt in $Options) {
        Write-Host "    [$($opt.Key)] $($opt.Name)" -ForegroundColor White -NoNewline
        Write-Host "  $($opt.Desc)" -ForegroundColor Gray
    }
    Write-Host ""

    $selection = Read-Host "  Select boundaries (comma-separated, e.g. 1,2,3 or A for all)"

    if ($selection -match '^[Aa]') {
        return @('EU/EEA', 'United States', 'APAC', 'United Kingdom', 'Canada')
    }

    $indices = $selection -split ',' | ForEach-Object { $_.Trim() }
    $selected = @()
    foreach ($idx in $indices) {
        $match = $Options | Where-Object { $_.Key -eq $idx }
        if ($match -and $match.Name -ne 'ALL') {
            $selected += $match.Name
        }
    }

    return $selected
}

function Select-Services {
    [CmdletBinding()]
    param([Parameter(Mandatory)][array]$Services)

    Write-Host "    Available services:" -ForegroundColor White
    for ($i = 0; $i -lt $Services.Count; $i++) {
        $svc = $Services[$i]
        $availLabel = if ($svc.Available) { "[ready]" } else { "[module missing]" }
        $color = if ($svc.Available) { 'Green' } else { 'Yellow' }
        Write-Host "      [$($i + 1)] $($svc.Name) " -ForegroundColor White -NoNewline
        Write-Host $availLabel -ForegroundColor $color
    }
    Write-Host "      [A] All available services" -ForegroundColor White
    Write-Host ""

    $selection = Read-Host "  Select services to scan (comma-separated, e.g. 1,2 or A for all)"

    if ($selection -match '^[Aa]') {
        return ($Services | Where-Object { $_.Available }).Key
    }

    $indices = $selection -split ',' | ForEach-Object {
        $idx = $_.Trim() -as [int]
        if ($idx -and $idx -gt 0 -and $idx -le $Services.Count) { $idx - 1 }
    }

    $selected = @()
    foreach ($idx in $indices) {
        $svc = $Services[$idx]
        if ($svc.Available) {
            $selected += $svc.Key
        }
        else {
            Write-Host "  Skipping $($svc.Name) — required module(s) not installed." -ForegroundColor Yellow
        }
    }

    return $selected
}

function Show-Results {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][PSCustomObject[]]$Results,
        [Parameter(Mandatory)][string[]]$TargetBoundaries
    )

    $outsideCount = ($Results | Where-Object { $_.OutsideBoundary -eq $true }).Count
    $insideCount = $Results.Count - $outsideCount

    # ---- Summary ----
    Write-Host "  ┌─────────────────────────────────────────────────────────┐" -ForegroundColor White
    Write-Host "  │  SUMMARY                                               │" -ForegroundColor White
    Write-Host "  ├─────────────────────────────────────────────────────────┤" -ForegroundColor White
    Write-Host "  │  Total data locations scanned:  " -ForegroundColor White -NoNewline
    Write-Host "$($Results.Count.ToString().PadLeft(5))" -ForegroundColor Cyan -NoNewline
    Write-Host "                    │" -ForegroundColor White
    Write-Host "  │  Within target boundaries:      " -ForegroundColor White -NoNewline
    Write-Host "$($insideCount.ToString().PadLeft(5))" -ForegroundColor Green -NoNewline
    Write-Host "                    │" -ForegroundColor White
    Write-Host "  │  OUTSIDE target boundaries:     " -ForegroundColor White -NoNewline
    $outsideColor = if ($outsideCount -gt 0) { 'Red' } else { 'Green' }
    Write-Host "$($outsideCount.ToString().PadLeft(5))" -ForegroundColor $outsideColor -NoNewline
    Write-Host "                    │" -ForegroundColor White
    Write-Host "  └─────────────────────────────────────────────────────────┘" -ForegroundColor White
    Write-Host ""

    # ---- Zone breakdown ----
    Write-Host "  Sovereignty Zone Breakdown:" -ForegroundColor White
    Write-Host "  ─────────────────────────────────────────────" -ForegroundColor Gray
    $byZone = $Results | Group-Object -Property SovereigntyZone | Sort-Object -Property Count -Descending
    foreach ($z in $byZone) {
        $isTarget = $z.Name -in $TargetBoundaries
        $icon = if ($isTarget) { [char]0x2713 } else { [char]0x26A0 }
        $color = if ($isTarget) { 'Green' } else { 'Red' }
        $status = if ($isTarget) { 'WITHIN' } else { 'OUTSIDE' }
        Write-Host "    $icon " -ForegroundColor $color -NoNewline
        Write-Host "$($z.Name.PadRight(20))" -ForegroundColor White -NoNewline
        Write-Host "$($z.Count.ToString().PadLeft(4)) item(s)  " -ForegroundColor Gray -NoNewline
        Write-Host "[$status]" -ForegroundColor $color
    }
    Write-Host ""

    # ---- Detailed table ----
    Write-Host "  Detailed Results:" -ForegroundColor White
    Write-Host "  ─────────────────────────────────────────────" -ForegroundColor Gray

    # Use Spectre table if available
    if (-not $script:UseBasicUI) {
        try {
            Show-SpectreResults -Results $Results -TargetBoundaries $TargetBoundaries
            return
        }
        catch {
            # Fall through to basic table
        }
    }

    # Basic table fallback
    $fmt = "  {0,-16} {1,-30} {2,-28} {3,-22} {4,-16} {5,-5}"
    Write-Host ($fmt -f 'Service', 'Resource Type', 'Resource Name', 'Location', 'Zone', 'Flag') -ForegroundColor Gray
    Write-Host ("  " + ("-" * 120)) -ForegroundColor DarkGray

    foreach ($r in ($Results | Sort-Object Service, ResourceType, ResourceName)) {
        $flag = if ($r.OutsideBoundary) { "$([char]0x26A0) OUT" } else { '  OK ' }
        $color = if ($r.OutsideBoundary) { 'Red' } else { 'White' }

        $name = if ($r.ResourceName.Length -gt 26) { $r.ResourceName.Substring(0, 23) + '...' } else { $r.ResourceName }
        $resType = if ($r.ResourceType.Length -gt 28) { $r.ResourceType.Substring(0, 25) + '...' } else { $r.ResourceType }
        $loc = if ($r.LocationDisplayName.Length -gt 20) { $r.LocationDisplayName.Substring(0, 17) + '...' } else { $r.LocationDisplayName }

        Write-Host ($fmt -f $r.Service, $resType, $name, $loc, $r.SovereigntyZone, $flag) -ForegroundColor $color
    }
}

function Show-SpectreResults {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][PSCustomObject[]]$Results,
        [Parameter(Mandatory)][string[]]$TargetBoundaries
    )

    # Build Spectre table
    $tableData = $Results | Sort-Object Service, ResourceType, ResourceName | ForEach-Object {
        $flagText = if ($_.OutsideBoundary) { "[red]$([char]0x26A0) OUTSIDE[/]" } else { "[green]$([char]0x2713) OK[/]" }
        $zoneText = switch ($_.SovereigntyZone) {
            'EU/EEA'         { "[blue]$($_.SovereigntyZone)[/]" }
            'United States'  { "[red]$($_.SovereigntyZone)[/]" }
            'APAC'           { "[green]$($_.SovereigntyZone)[/]" }
            'United Kingdom' { "[purple]$($_.SovereigntyZone)[/]" }
            'Global'         { "[grey]$($_.SovereigntyZone)[/]" }
            default          { $_.SovereigntyZone }
        }

        [PSCustomObject]@{
            Service   = $_.Service
            Type      = $_.ResourceType
            Name      = $_.ResourceName
            Location  = $_.LocationDisplayName
            Zone      = $zoneText
            SubRegion = $_.SubRegion
            Status    = $flagText
        }
    }

    $tableData | Format-SpectreTable -Border Rounded -Color Blue
}
