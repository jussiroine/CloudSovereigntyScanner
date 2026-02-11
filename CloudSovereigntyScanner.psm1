#Requires -Version 7.0

# CloudSovereigntyScanner Root Module
# Dot-source all private and public functions

$script:AuthState = @{
    Graph         = $false
    Azure         = $false
    ExchangeOnline = $false
    SharePointOnline = $false
    PowerPlatform = $false
}

$script:TenantInfo = @{
    TenantId    = $null
    TenantName  = $null
    AdminUrl    = $null
}

# Dot-source private functions
$PrivatePath = Join-Path $PSScriptRoot 'Private'
if (Test-Path $PrivatePath) {
    $PrivateFiles = Get-ChildItem -Path $PrivatePath -Filter '*.ps1' -ErrorAction SilentlyContinue
    foreach ($File in $PrivateFiles) {
        try {
            . $File.FullName
        }
        catch {
            Write-Warning "Failed to load private function: $($File.Name) - $_"
        }
    }
}

# Dot-source public functions
$PublicPath = Join-Path $PSScriptRoot 'Public'
if (Test-Path $PublicPath) {
    $PublicFiles = Get-ChildItem -Path $PublicPath -Filter '*.ps1' -ErrorAction SilentlyContinue
    foreach ($File in $PublicFiles) {
        try {
            . $File.FullName
        }
        catch {
            Write-Warning "Failed to load public function: $($File.Name) - $_"
        }
    }
}

Export-ModuleMember -Function 'Start-SovereigntyScan'
