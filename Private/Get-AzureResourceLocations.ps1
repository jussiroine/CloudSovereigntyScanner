function Get-AzureResourceLocations {
    <#
    .SYNOPSIS
        Scans Azure subscriptions and enumerates all resources with their locations.
    .PARAMETER TargetBoundaries
        Array of sovereignty boundary names the user wants to check against.
    .PARAMETER Subscriptions
        Array of subscription objects to scan. If empty, scans all available subscriptions.
    .OUTPUTS
        Array of PSCustomObjects with standardized location result properties.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$TargetBoundaries,

        [Parameter()]
        [object[]]$Subscriptions
    )

    $results = [System.Collections.Generic.List[PSCustomObject]]::new()

    if (-not $Subscriptions -or $Subscriptions.Count -eq 0) {
        $Subscriptions = Get-AzSubscription -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Enabled' }
    }

    if (-not $Subscriptions -or $Subscriptions.Count -eq 0) {
        Write-Warning "  No Azure subscriptions available to scan."
        return $results
    }

    Write-Host "  Scanning $($Subscriptions.Count) Azure subscription(s)..." -ForegroundColor Cyan
    $totalResources = 0

    foreach ($sub in $Subscriptions) {
        Write-Host "    Subscription: $($sub.Name) ($($sub.Id))" -ForegroundColor Gray

        try {
            Set-AzContext -SubscriptionId $sub.Id -ErrorAction Stop | Out-Null
        }
        catch {
            Write-Warning "    Could not switch to subscription $($sub.Name): $_"
            continue
        }

        # --- Resource Groups ---
        try {
            $resourceGroups = Get-AzResourceGroup -ErrorAction Stop
            foreach ($rg in $resourceGroups) {
                $sovereignty = Resolve-SovereigntyZone -Location $rg.Location -Source 'AzureRegion'
                $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                $results.Add([PSCustomObject]@{
                    Service              = 'Azure'
                    ResourceType         = 'Resource Group'
                    ResourceName         = $rg.ResourceGroupName
                    Location             = $rg.Location
                    LocationDisplayName  = $sovereignty.DisplayName
                    SovereigntyZone      = $sovereignty.Zone
                    SubRegion            = $sovereignty.SubRegion
                    OutsideBoundary      = $outsideBoundary
                    Details              = "Subscription=$($sub.Name)"
                })
            }
        }
        catch {
            Write-Warning "    Could not enumerate resource groups: $_"
        }

        # --- All resources ---
        try {
            $resources = Get-AzResource -ErrorAction Stop
            $totalResources += $resources.Count

            foreach ($res in $resources) {
                $location = $res.Location
                if ([string]::IsNullOrWhiteSpace($location) -or $location -eq 'global') {
                    # Global resources (e.g., DNS zones, CDN profiles) — mark specially
                    $results.Add([PSCustomObject]@{
                        Service              = 'Azure'
                        ResourceType         = $res.ResourceType
                        ResourceName         = $res.Name
                        Location             = 'global'
                        LocationDisplayName  = 'Global (no fixed region)'
                        SovereigntyZone      = 'Global'
                        SubRegion            = 'Global'
                        OutsideBoundary      = $false  # Global resources are not pinned
                        Details              = "Subscription=$($sub.Name)"
                    })
                    continue
                }

                $sovereignty = Resolve-SovereigntyZone -Location $location -Source 'AzureRegion'
                $outsideBoundary = Test-OutsideBoundary -Zone $sovereignty.Zone -TargetBoundaries $TargetBoundaries

                $results.Add([PSCustomObject]@{
                    Service              = 'Azure'
                    ResourceType         = $res.ResourceType
                    ResourceName         = $res.Name
                    Location             = $location
                    LocationDisplayName  = $sovereignty.DisplayName
                    SovereigntyZone      = $sovereignty.Zone
                    SubRegion            = $sovereignty.SubRegion
                    OutsideBoundary      = $outsideBoundary
                    Details              = "Subscription=$($sub.Name); RG=$($res.ResourceGroupName)"
                })
            }

            Write-Host "    Found $($resources.Count) resources" -ForegroundColor Gray
        }
        catch {
            Write-Warning "    Could not enumerate resources: $_"
        }
    }

    Write-Host "  Azure scan complete: $totalResources resource(s) across $($Subscriptions.Count) subscription(s)" -ForegroundColor Green
    return $results
}
