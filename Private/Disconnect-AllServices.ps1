function Disconnect-AllServices {
    <#
    .SYNOPSIS
        Disconnects from all Microsoft cloud services that were connected during the scan.
    #>
    [CmdletBinding()]
    param()

    Write-Host "`n  Cleaning up connections..." -ForegroundColor Gray

    if ($script:AuthState.Graph) {
        try {
            Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
            Write-Host "    Disconnected from Microsoft Graph" -ForegroundColor Gray
        }
        catch { }
    }

    if ($script:AuthState.Azure) {
        try {
            Disconnect-AzAccount -ErrorAction SilentlyContinue | Out-Null
            Write-Host "    Disconnected from Azure" -ForegroundColor Gray
        }
        catch { }
    }

    if ($script:AuthState.ExchangeOnline) {
        try {
            Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
            Write-Host "    Disconnected from Exchange Online" -ForegroundColor Gray
        }
        catch { }
    }

    if ($script:AuthState.SharePointOnline) {
        try {
            Disconnect-SPOService -ErrorAction SilentlyContinue | Out-Null
            Write-Host "    Disconnected from SharePoint Online" -ForegroundColor Gray
        }
        catch { }
    }

    if ($script:AuthState.PowerPlatform) {
        try {
            Remove-PowerAppsAccount -ErrorAction SilentlyContinue | Out-Null
            Write-Host "    Disconnected from Power Platform" -ForegroundColor Gray
        }
        catch { }
    }

    # Reset state
    $script:AuthState.Keys | ForEach-Object { $script:AuthState[$_] = $false }
    Write-Host "  Cleanup complete.`n" -ForegroundColor Gray
}
