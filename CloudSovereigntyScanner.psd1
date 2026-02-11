@{
    RootModule        = 'CloudSovereigntyScanner.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'a3f7c8d1-5e2b-4a9f-b6c3-d8e1f0a2b4c5'
    Author            = 'Cloud Sovereignty Scanner'
    CompanyName       = 'Community'
    Copyright         = '(c) 2026. All rights reserved.'
    Description       = 'Scans Entra ID, Azure, Microsoft 365, and Power Platform to report data locations and sovereignty classification against EU/EEA, US, and APAC boundaries.'

    PowerShellVersion = '7.0'

    FunctionsToExport = @('Start-SovereigntyScan')
    CmdletsToExport   = @()
    VariablesToExport  = @()
    AliasesToExport    = @()

    PrivateData = @{
        PSData = @{
            Tags       = @('Azure', 'Sovereignty', 'DataResidency', 'Compliance', 'EntraID', 'Microsoft365', 'PowerPlatform')
            ProjectUri = ''
            LicenseUri = ''
        }
    }
}
