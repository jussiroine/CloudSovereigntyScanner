function Get-PowerPlatformLocations {
    <#
    .SYNOPSIS
        Scans Power Platform environments and their data locations.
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

    Write-Host "  Scanning Power Platform environments..." -ForegroundColor Cyan

    try {
        $environments = Get-AdminPowerAppEnvironment -ErrorAction Stop
    }
    catch {
        Write-Warning "  Failed to query Power Platform environments: $_"
        return $results
    }

    if (-not $environments -or $environments.Count -eq 0) {
        Write-Host "  No Power Platform environments found." -ForegroundColor Gray
        return $results
    }

    foreach ($env in $environments) {
        $envName = $env.DisplayName
        $envType = $env.EnvironmentType       # Production, Sandbox, Developer, Default, Trial
        $envRegion = $env.Location             # e.g., 'unitedstates', 'europe', 'asia'

        if (-not $envRegion) {
            # Some older environments may not have Location; try Internal.Properties
            try {
                $envRegion = $env.Internal.Properties.azureRegionHint
            }
            catch { }
        }

        if (-not $envRegion) {
            $envRegion = 'unknown'
        }

        $sovereignty = Resolve-SovereigntyZone -Location $envRegion -Source 'PowerPlatform'
        $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

        # Build details string
        $detailParts = @("Type=$envType")
        if ($env.Internal.Properties.linkedEnvironmentMetadata.instanceUrl) {
            $detailParts += "URL=$($env.Internal.Properties.linkedEnvironmentMetadata.instanceUrl)"
        }

        $results.Add([PSCustomObject]@{
            Service              = 'Power Platform'
            ResourceType         = "Environment ($envType)"
            ResourceName         = $envName
            Location             = $envRegion
            LocationDisplayName  = $sovereignty.DisplayName
            SovereigntyZone      = $sovereignty.Zone
            SubRegion            = $sovereignty.SubRegion
            OutsideBoundary      = $outsideBoundary
            Details              = ($detailParts -join '; ')
        })
    }

    Write-Host "  Power Platform scan complete: $($results.Count) environment(s) found" -ForegroundColor Green
    return $results
}
