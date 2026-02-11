function Test-ScannerPrerequisites {
    <#
    .SYNOPSIS
        Validates PowerShell version, required modules, and Spectre.Console availability.
    .DESCRIPTION
        Checks all prerequisites and optionally installs missing modules.
        Returns $true if all prerequisites are met, $false otherwise.
    #>
    [CmdletBinding()]
    param(
        [switch]$AutoInstall
    )

    $allGood = $true

    # --- PowerShell version check ---
    if ($PSVersionTable.PSVersion.Major -lt 7) {
        Write-Host "`n[ERROR] PowerShell 7.0 or later is required. Current version: $($PSVersionTable.PSVersion)" -ForegroundColor Red
        Write-Host "        Download from: https://aka.ms/powershell-release?tag=stable`n" -ForegroundColor Yellow
        return $false
    }
    Write-Host "  [OK] PowerShell $($PSVersionTable.PSVersion)" -ForegroundColor Green

    # --- Required modules ---
    $requiredModules = @(
        @{ Name = 'Microsoft.Graph.Identity.DirectoryManagement'; Service = 'Entra ID' }
        @{ Name = 'Microsoft.Graph.Users';                        Service = 'Microsoft 365 (Multi-Geo)' }
        @{ Name = 'Az.Accounts';                                  Service = 'Azure' }
        @{ Name = 'Az.Resources';                                 Service = 'Azure' }
        @{ Name = 'ExchangeOnlineManagement';                     Service = 'Exchange Online' }
        @{ Name = 'Microsoft.Online.SharePoint.PowerShell';       Service = 'SharePoint Online' }
        @{ Name = 'Microsoft.PowerApps.Administration.PowerShell'; Service = 'Power Platform' }
        @{ Name = 'PwshSpectreConsole';                           Service = 'Terminal UI' }
    )

    $missing = @()
    foreach ($mod in $requiredModules) {
        $installed = Get-Module -ListAvailable -Name $mod.Name -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($installed) {
            Write-Host "  [OK] $($mod.Name) v$($installed.Version)" -ForegroundColor Green
        }
        else {
            Write-Host "  [MISSING] $($mod.Name) (needed for $($mod.Service))" -ForegroundColor Yellow
            $missing += $mod
        }
    }

    if ($missing.Count -gt 0) {
        Write-Host "`n  $($missing.Count) module(s) are missing." -ForegroundColor Yellow

        $doInstall = $AutoInstall
        if (-not $doInstall) {
            $response = Read-Host "  Install missing modules now? (Y/n)"
            $doInstall = ($response -eq '' -or $response -match '^[Yy]')
        }

        if ($doInstall) {
            foreach ($mod in $missing) {
                Write-Host "  Installing $($mod.Name)..." -ForegroundColor Cyan -NoNewline
                try {
                    Install-Module -Name $mod.Name -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
                    Write-Host " Done" -ForegroundColor Green
                }
                catch {
                    Write-Host " FAILED: $_" -ForegroundColor Red
                    $allGood = $false
                }
            }
        }
        else {
            Write-Host "  Skipping installation. Some services will not be available." -ForegroundColor Yellow
            # Not fatal — user can still scan services whose modules are present
        }
    }

    # --- Verify PwshSpectreConsole can load ---
    try {
        $spectreAvailable = Get-Module -ListAvailable -Name 'PwshSpectreConsole' -ErrorAction SilentlyContinue
        if ($spectreAvailable) {
            Import-Module PwshSpectreConsole -ErrorAction Stop
            Write-Host "  [OK] Spectre.Console loaded" -ForegroundColor Green
        }
        else {
            Write-Host "  [WARN] PwshSpectreConsole not available -- falling back to basic UI" -ForegroundColor Yellow
            $script:UseBasicUI = $true
        }
    }
    catch {
        Write-Host "  [WARN] Could not load PwshSpectreConsole -- falling back to basic UI" -ForegroundColor Yellow
        $script:UseBasicUI = $true
    }

    return $allGood
}

function Show-Banner {
    <#
    .SYNOPSIS
        Displays the tool startup banner.
    #>
    if (-not $script:UseBasicUI) {
        try {
            Write-SpectreHost "`n"
            Write-SpectreFigletText -Text "Sovereignty" -Color "Blue"
            Write-SpectreFigletText -Text "Scanner" -Color "Cyan"
            $panel = "Cloud Data Location & Sovereignty Scanner v1.0`n" +
                     "Scans: Entra ID | Azure | Microsoft 365 | Power Platform`n" +
                     "Classifies data against EU/EEA, US, APAC boundaries"
            Write-SpectreHost "[blue]$panel[/]"
            Write-SpectreHost ""
            return
        }
        catch {
            # Fall through to basic
        }
    }

    # Basic fallback banner
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "    Cloud Data Sovereignty Scanner v1.0" -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "  Scans: Entra ID | Azure | Microsoft 365 | Power Platform" -ForegroundColor Gray
    Write-Host "  Boundaries: EU/EEA | United States | APAC" -ForegroundColor Gray
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Get-ServiceAvailability {
    <#
    .SYNOPSIS
        Returns which services have their required PowerShell modules installed.
    #>
    $services = @(
        @{
            Name    = 'Entra ID'
            Key     = 'EntraID'
            Modules = @('Microsoft.Graph.Identity.DirectoryManagement')
        }
        @{
            Name    = 'Azure Resources'
            Key     = 'Azure'
            Modules = @('Az.Accounts', 'Az.Resources')
        }
        @{
            Name    = 'Exchange Online'
            Key     = 'ExchangeOnline'
            Modules = @('ExchangeOnlineManagement')
        }
        @{
            Name    = 'SharePoint Online'
            Key     = 'SharePointOnline'
            Modules = @('Microsoft.Online.SharePoint.PowerShell')
        }
        @{
            Name    = 'Power Platform'
            Key     = 'PowerPlatform'
            Modules = @('Microsoft.PowerApps.Administration.PowerShell')
        }
    )

    foreach ($svc in $services) {
        $available = $true
        foreach ($modName in $svc.Modules) {
            if (-not (Get-Module -ListAvailable -Name $modName -ErrorAction SilentlyContinue)) {
                $available = $false
                break
            }
        }
        $svc['Available'] = $available
    }

    return $services
}
