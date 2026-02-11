function Get-EntraIdLocations {
    <#
    .SYNOPSIS
        Scans Entra ID (Azure AD) tenant to determine data residency location.
    .PARAMETER TargetBoundaries
        Array of sovereignty boundary names the user wants to check against.
    .OUTPUTS
        Array of PSCustomObjects with standardized location result properties.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$TargetBoundaries
    )

    $results = [System.Collections.Generic.List[PSCustomObject]]::new()

    Write-Host "  Scanning Entra ID tenant data location..." -ForegroundColor Cyan

    try {
        $org = Get-MgOrganization -ErrorAction Stop | Select-Object -First 1
    }
    catch {
        Write-Warning "  Failed to query Entra ID organization: $_"
        return $results
    }

    if (-not $org) {
        Write-Warning "  No organization object returned from Entra ID."
        return $results
    }

    # --- Tenant-level data location ---
    $countryCode = $org.CountryLetterCode
    $defaultUsageLocation = $org.DefaultUsageLocation
    $multiGeo = $org.IsMultipleDataLocationsForServicesEnabled
    $tenantType = $org.TenantType

    # Resolve sovereignty from country code
    $sovereignty = Resolve-SovereigntyZone -Location $countryCode -Source 'EntraCountry'
    $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

    $results.Add([PSCustomObject]@{
        Service              = 'Entra ID'
        ResourceType         = 'Tenant Directory'
        ResourceName         = $org.DisplayName
        Location             = $countryCode
        LocationDisplayName  = $sovereignty.DisplayName
        SovereigntyZone      = $sovereignty.Zone
        SubRegion            = $sovereignty.SubRegion
        OutsideBoundary      = $outsideBoundary
        Details              = "TenantType=$tenantType; MultiGeo=$multiGeo"
    })

    # --- Default usage location ---
    if ($defaultUsageLocation -and $defaultUsageLocation -ne $countryCode) {
        $usageSovereignty = Resolve-SovereigntyZone -Location $defaultUsageLocation -Source 'EntraCountry'
        $usageOutside = Test-OutsideBoundary -Zone $usageSovereignty.Zone -TargetBoundaries $TargetBoundaries

        $results.Add([PSCustomObject]@{
            Service              = 'Entra ID'
            ResourceType         = 'Default Usage Location'
            ResourceName         = $org.DisplayName
            Location             = $defaultUsageLocation
            LocationDisplayName  = $usageSovereignty.DisplayName
            SovereigntyZone      = $usageSovereignty.Zone
            SubRegion            = $usageSovereignty.SubRegion
            OutsideBoundary      = $usageOutside
            Details              = "DefaultUsageLocation for new users"
        })
    }

    # --- Scan user preferred data locations if Multi-Geo is enabled ---
    if ($multiGeo) {
        Write-Host "  Multi-Geo enabled — scanning user preferred data locations..." -ForegroundColor Gray
        try {
            $users = Get-MgUser -All -Property 'displayName,userPrincipalName,preferredDataLocation' `
                -Filter "preferredDataLocation ne null" -ErrorAction Stop

            $geoGroups = $users | Group-Object -Property PreferredDataLocation
            foreach ($group in $geoGroups) {
                $geoCode = $group.Name
                $userCount = $group.Count
                $geoSovereignty = Resolve-SovereigntyZone -Location $geoCode -Source 'M365Geo'
                $geoOutside = Test-OutsideBoundary -Zone $geoSovereignty.Zone -TargetBoundaries $TargetBoundaries

                $results.Add([PSCustomObject]@{
                    Service              = 'Entra ID'
                    ResourceType         = 'User Preferred Data Location'
                    ResourceName         = "$userCount user(s) in $geoCode"
                    Location             = $geoCode
                    LocationDisplayName  = $geoSovereignty.DisplayName
                    SovereigntyZone      = $geoSovereignty.Zone
                    SubRegion            = $geoSovereignty.SubRegion
                    OutsideBoundary      = $geoOutside
                    Details              = "Multi-Geo user assignment"
                })
            }
        }
        catch {
            Write-Warning "  Could not enumerate user preferred data locations: $_"
        }
    }

    Write-Host "  Entra ID scan complete: $($results.Count) location(s) found" -ForegroundColor Green
    return $results
}
