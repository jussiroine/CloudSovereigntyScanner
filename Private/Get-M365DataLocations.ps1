function Get-M365DataLocations {
    <#
    .SYNOPSIS
        Scans Microsoft 365 services (Exchange Online, SharePoint Online) for data locations.
    .PARAMETER TargetBoundaries
        Array of sovereignty boundary names the user wants to check against.
    .PARAMETER ScanExchange
        Whether to scan Exchange Online mailbox locations.
    .PARAMETER ScanSharePoint
        Whether to scan SharePoint Online site locations.
    .PARAMETER DetailedMailboxScan
        If true, enumerates per-user mailbox locations (slower, may throttle).
        If false, reports only the tenant default mailbox region.
    .OUTPUTS
        Array of PSCustomObjects with standardized location result properties.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$TargetBoundaries,

        [switch]$ScanExchange,
        [switch]$ScanSharePoint,
        [switch]$DetailedMailboxScan
    )

    $results = [System.Collections.Generic.List[PSCustomObject]]::new()

    # =====================================================================
    #  EXCHANGE ONLINE
    # =====================================================================
    if ($ScanExchange) {
        Write-Host "  Scanning Exchange Online data locations..." -ForegroundColor Cyan

        # --- Organization-level default region ---
        try {
            $orgConfig = Get-OrganizationConfig -ErrorAction Stop
            $defaultRegion = $orgConfig.DefaultMailboxRegion
            $allowedRegions = $orgConfig.AllowedMailboxRegions

            if ($defaultRegion) {
                $sovereignty = Resolve-SovereigntyZone -Location $defaultRegion -Source 'M365Geo'
                $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                $results.Add([PSCustomObject]@{
                    Service              = 'Microsoft 365'
                    ResourceType         = 'Exchange Online (Default Region)'
                    ResourceName         = 'Tenant Default Mailbox Region'
                    Location             = $defaultRegion
                    LocationDisplayName  = $sovereignty.DisplayName
                    SovereigntyZone      = $sovereignty.Zone
                    SubRegion            = $sovereignty.SubRegion
                    OutsideBoundary      = $outsideBoundary
                    Details              = "AllowedRegions=$($allowedRegions -join ',')"
                })
            }

            # Report all allowed regions
            if ($allowedRegions -and $allowedRegions.Count -gt 1) {
                foreach ($region in $allowedRegions) {
                    if ($region -eq $defaultRegion) { continue }
                    $rSov = Resolve-SovereigntyZone -Location $region -Source 'M365Geo'
                    $rOutside = Test-OutsideBoundary -Zone $rSov.Zone -TargetBoundaries $TargetBoundaries

                    $results.Add([PSCustomObject]@{
                        Service              = 'Microsoft 365'
                        ResourceType         = 'Exchange Online (Allowed Region)'
                        ResourceName         = "Allowed Mailbox Region: $region"
                        Location             = $region
                        LocationDisplayName  = $rSov.DisplayName
                        SovereigntyZone      = $rSov.Zone
                        SubRegion            = $rSov.SubRegion
                        OutsideBoundary      = $rOutside
                        Details              = "Multi-Geo allowed region"
                    })
                }
            }
        }
        catch {
            Write-Warning "  Could not retrieve Exchange organization config: $_"
        }

        # --- Per-user mailbox locations (optional) ---
        if ($DetailedMailboxScan) {
            Write-Host "  Scanning individual mailbox locations (this may take a while)..." -ForegroundColor Yellow
            try {
                $mailboxes = Get-EXOMailbox -ResultSize Unlimited `
                    -Properties MailboxRegion, MailboxRegionLastUpdateTime `
                    -ErrorAction Stop

                $regionGroups = $mailboxes | Where-Object { $_.MailboxRegion } | Group-Object -Property MailboxRegion

                foreach ($group in $regionGroups) {
                    $geoCode = $group.Name
                    $count = $group.Count
                    $sovereignty = Resolve-SovereigntyZone -Location $geoCode -Source 'M365Geo'
                    $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                    $results.Add([PSCustomObject]@{
                        Service              = 'Microsoft 365'
                        ResourceType         = 'Exchange Online Mailboxes'
                        ResourceName         = "$count mailbox(es) in $geoCode"
                        Location             = $geoCode
                        LocationDisplayName  = $sovereignty.DisplayName
                        SovereigntyZone      = $sovereignty.Zone
                        SubRegion            = $sovereignty.SubRegion
                        OutsideBoundary      = $outsideBoundary
                        Details              = "Per-mailbox scan"
                    })
                }

                Write-Host "  Exchange scan: $($mailboxes.Count) mailbox(es) across $($regionGroups.Count) region(s)" -ForegroundColor Gray
            }
            catch {
                Write-Warning "  Could not enumerate mailboxes: $_"
            }
        }
    }

    # =====================================================================
    #  SHAREPOINT ONLINE
    # =====================================================================
    if ($ScanSharePoint) {
        Write-Host "  Scanning SharePoint Online data locations..." -ForegroundColor Cyan

        # --- Multi-Geo storage quotas (if Multi-Geo) ---
        try {
            $geoQuotas = Get-SPOGeoStorageQuota -ErrorAction Stop
            if ($geoQuotas -and $geoQuotas.Count -gt 0) {
                foreach ($geo in $geoQuotas) {
                    $geoCode = $geo.GeoLocation
                    $sovereignty = Resolve-SovereigntyZone -Location $geoCode -Source 'M365Geo'
                    $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                    $results.Add([PSCustomObject]@{
                        Service              = 'Microsoft 365'
                        ResourceType         = 'SharePoint Online Geo Location'
                        ResourceName         = "SPO Geo: $geoCode"
                        Location             = $geoCode
                        LocationDisplayName  = $sovereignty.DisplayName
                        SovereigntyZone      = $sovereignty.Zone
                        SubRegion            = $sovereignty.SubRegion
                        OutsideBoundary      = $outsideBoundary
                        Details              = "StorageQuota=$($geo.StorageQuota)MB; UsedStorage=$($geo.StorageUsageCurrent)MB"
                    })
                }
            }
        }
        catch {
            # Not a Multi-Geo tenant or insufficient permissions — try basic site enumeration
            Write-Host "  Not a Multi-Geo SPO tenant or insufficient perms. Scanning sites..." -ForegroundColor Gray
        }

        # --- Enumerate sites ---
        try {
            $sites = Get-SPOSite -Limit All -ErrorAction Stop
            $siteCount = 0

            # Group by geo if available, otherwise infer from tenant default
            $sitesByGeo = @{}
            foreach ($site in $sites) {
                $geo = $site.GeoLocation
                if (-not $geo) { $geo = 'DEFAULT' }
                if (-not $sitesByGeo.ContainsKey($geo)) {
                    $sitesByGeo[$geo] = 0
                }
                $sitesByGeo[$geo]++
                $siteCount++
            }

            foreach ($geo in $sitesByGeo.Keys) {
                $count = $sitesByGeo[$geo]
                if ($geo -eq 'DEFAULT') {
                    # Use the tenant's primary domain to infer location
                    $displayGeo = 'Tenant Default'
                    $sovereignty = @{ Zone = 'Unknown'; SubRegion = 'Unknown'; DisplayName = 'Tenant Default Region' }

                    # Try to resolve from organization config
                    try {
                        $orgConfig = Get-OrganizationConfig -ErrorAction SilentlyContinue
                        if ($orgConfig.DefaultMailboxRegion) {
                            $sovereignty = Resolve-SovereigntyZone -Location $orgConfig.DefaultMailboxRegion -Source 'M365Geo'
                            $displayGeo = $orgConfig.DefaultMailboxRegion
                        }
                    }
                    catch { }

                    $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                    $results.Add([PSCustomObject]@{
                        Service              = 'Microsoft 365'
                        ResourceType         = 'SharePoint Online Sites'
                        ResourceName         = "$count site(s) in default region"
                        Location             = $displayGeo
                        LocationDisplayName  = $sovereignty.DisplayName
                        SovereigntyZone      = $sovereignty.Zone
                        SubRegion            = $sovereignty.SubRegion
                        OutsideBoundary      = $outsideBoundary
                        Details              = "Non-Multi-Geo sites"
                    })
                }
                else {
                    $sovereignty = Resolve-SovereigntyZone -Location $geo -Source 'M365Geo'
                    $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                    $results.Add([PSCustomObject]@{
                        Service              = 'Microsoft 365'
                        ResourceType         = 'SharePoint Online Sites'
                        ResourceName         = "$count site(s) in $geo"
                        Location             = $geo
                        LocationDisplayName  = $sovereignty.DisplayName
                        SovereigntyZone      = $sovereignty.Zone
                        SubRegion            = $sovereignty.SubRegion
                        OutsideBoundary      = $outsideBoundary
                        Details              = "Multi-Geo site distribution"
                    })
                }
            }

            Write-Host "  SharePoint scan: $siteCount site(s)" -ForegroundColor Gray
        }
        catch {
            Write-Warning "  Could not enumerate SharePoint sites: $_"
        }
    }

    $svcLabel = @()
    if ($ScanExchange) { $svcLabel += 'Exchange' }
    if ($ScanSharePoint) { $svcLabel += 'SharePoint' }
    Write-Host "  M365 scan complete ($($svcLabel -join ', ')): $($results.Count) location(s) found" -ForegroundColor Green

    return $results
}
