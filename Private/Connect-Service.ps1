function Connect-Service {
    <#
    .SYNOPSIS
        Connects to a specific Microsoft cloud service for scanning.
    .PARAMETER ServiceName
        The service key: 'Graph', 'Azure', 'ExchangeOnline', 'SharePointOnline', 'PowerPlatform'.
    .OUTPUTS
        Returns $true if connection succeeded, $false otherwise.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('Graph', 'Azure', 'ExchangeOnline', 'SharePointOnline', 'PowerPlatform')]
        [string]$ServiceName
    )

    if ($script:AuthState[$ServiceName]) {
        Write-Host "  Already connected to $ServiceName" -ForegroundColor Green
        return $true
    }

    try {
        switch ($ServiceName) {
            'Graph' {
                Write-Host "  Connecting to Microsoft Graph..." -ForegroundColor Cyan
                $scopes = @(
                    'Organization.Read.All',
                    'User.Read.All'
                )
                Connect-MgGraph -Scopes $scopes -NoWelcome -ErrorAction Stop
                $ctx = Get-MgContext
                Write-Host "  Connected to Graph as $($ctx.Account)" -ForegroundColor Green

                # Retrieve and cache tenant info
                try {
                    $org = Get-MgOrganization -ErrorAction Stop | Select-Object -First 1
                    $script:TenantInfo.TenantId = $org.Id
                    $script:TenantInfo.TenantName = $org.DisplayName
                    $primaryDomain = ($org.VerifiedDomains | Where-Object { $_.IsDefault }).Name
                    if ($primaryDomain) {
                        $tenantPrefix = ($primaryDomain -split '\.')[0]
                        $script:TenantInfo.AdminUrl = "https://$tenantPrefix-admin.sharepoint.com"
                    }
                    Write-Host "  Tenant: $($org.DisplayName) ($primaryDomain)" -ForegroundColor Gray
                }
                catch {
                    Write-Warning "  Could not retrieve tenant info: $_"
                }
            }

            'Azure' {
                Write-Host "  Connecting to Azure..." -ForegroundColor Cyan
                Connect-AzAccount -ErrorAction Stop | Out-Null
                $ctx = Get-AzContext
                Write-Host "  Connected to Azure as $($ctx.Account.Id)" -ForegroundColor Green

                # Cache live region metadata for sovereignty classification
                try {
                    Write-Host "  Loading Azure region metadata..." -ForegroundColor Gray
                    Initialize-LiveAzureRegions
                }
                catch {
                    Write-Warning "  Could not load live region metadata, using static map: $_"
                }
            }

            'ExchangeOnline' {
                Write-Host "  Connecting to Exchange Online..." -ForegroundColor Cyan
                Connect-ExchangeOnline -ShowBanner:$false -ErrorAction Stop
                Write-Host "  Connected to Exchange Online" -ForegroundColor Green
            }

            'SharePointOnline' {
                # Requires tenant admin URL
                $adminUrl = $script:TenantInfo.AdminUrl
                if (-not $adminUrl) {
                    Write-Host "  SharePoint admin URL not detected. Enter it manually." -ForegroundColor Yellow
                    $adminUrl = Read-Host "  SharePoint admin URL (e.g., https://contoso-admin.sharepoint.com)"
                    if ([string]::IsNullOrWhiteSpace($adminUrl)) {
                        Write-Warning "  No admin URL provided. Skipping SharePoint."
                        return $false
                    }
                }
                Write-Host "  Connecting to SharePoint Online ($adminUrl)..." -ForegroundColor Cyan
                Connect-SPOService -Url $adminUrl -ErrorAction Stop
                Write-Host "  Connected to SharePoint Online" -ForegroundColor Green
            }

            'PowerPlatform' {
                Write-Host "  Connecting to Power Platform..." -ForegroundColor Cyan
                Add-PowerAppsAccount -ErrorAction Stop
                Write-Host "  Connected to Power Platform" -ForegroundColor Green
            }
        }

        $script:AuthState[$ServiceName] = $true
        return $true
    }
    catch {
        Write-Host "  [FAILED] Could not connect to $ServiceName : $_" -ForegroundColor Red
        $script:AuthState[$ServiceName] = $false
        return $false
    }
}

function Initialize-LiveAzureRegions {
    <#
    .SYNOPSIS
        Fetches live Azure region metadata via REST API and caches it.
    #>
    $script:LiveAzureRegions = @{}

    $subscriptions = Get-AzSubscription -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $subscriptions) { return }

    $subId = $subscriptions.Id
    $response = Invoke-AzRestMethod -Path "/subscriptions/$subId/locations?api-version=2022-12-01" -Method GET -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        $locations = ($response.Content | ConvertFrom-Json).value
        $geoDetail = Get-AzureGeographyDetail
        foreach ($loc in $locations) {
            $key = $loc.name.ToLower()
            $geography = $loc.metadata.geography
            $zone = 'Unknown'
            $subRegion = $geography

            if ($geoDetail.ContainsKey($geography)) {
                $zone = $geoDetail[$geography].Zone
                $subRegion = $geoDetail[$geography].SubRegion
            }

            $script:LiveAzureRegions[$key] = @{
                DisplayName    = $loc.displayName
                Geography      = $geography
                GeographyGroup = $loc.metadata.geographyGroup
                Zone           = $zone
                SubRegion      = $subRegion
            }
        }
        Write-Host "  Loaded $($script:LiveAzureRegions.Count) Azure regions" -ForegroundColor Gray
    }
}

function Select-AzureSubscriptions {
    <#
    .SYNOPSIS
        Lets the user select which Azure subscriptions to scan.
    .OUTPUTS
        Array of subscription objects.
    #>
    $allSubs = Get-AzSubscription -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Enabled' }
    if (-not $allSubs -or $allSubs.Count -eq 0) {
        Write-Warning "  No active Azure subscriptions found."
        return @()
    }

    if ($allSubs.Count -eq 1) {
        Write-Host "  Using subscription: $($allSubs[0].Name) ($($allSubs[0].Id))" -ForegroundColor Gray
        return @($allSubs)
    }

    Write-Host "`n  Available Azure Subscriptions:" -ForegroundColor White
    for ($i = 0; $i -lt $allSubs.Count; $i++) {
        Write-Host "    [$($i + 1)] $($allSubs[$i].Name) ($($allSubs[$i].Id))" -ForegroundColor Gray
    }
    Write-Host "    [A] All subscriptions" -ForegroundColor Gray

    $selection = Read-Host "`n  Select subscriptions (comma-separated numbers, or A for all)"

    if ($selection -match '^[Aa]') {
        return $allSubs
    }

    $indices = $selection -split ',' | ForEach-Object {
        $idx = $_.Trim() -as [int]
        if ($idx -and $idx -gt 0 -and $idx -le $allSubs.Count) { $idx - 1 }
    }

    if ($indices.Count -eq 0) {
        Write-Host "  No valid selection. Using all subscriptions." -ForegroundColor Yellow
        return $allSubs
    }

    return $allSubs[$indices]
}
