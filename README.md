# Cloud Data Sovereignty Scanner

A PowerShell 7+ interactive terminal tool that scans Microsoft cloud services and reports data locations classified against sovereignty boundaries (EU/EEA, US, APAC, UK, Canada).

## Supported Services

| Service | What it scans | Module used |
|---|---|---|
| **Entra ID** | Tenant data residency, user preferred data locations (Multi-Geo) | Microsoft.Graph |
| **Azure Resources** | All resources and resource groups across subscriptions | Az.Resources |
| **Exchange Online** | Tenant default mailbox region, per-user mailbox locations | ExchangeOnlineManagement |
| **SharePoint Online** | Site geo locations, Multi-Geo storage quotas | Microsoft.Online.SharePoint.PowerShell |
| **Power Platform** | All environment regions and types | Microsoft.PowerApps.Administration.PowerShell |

## Prerequisites

- **PowerShell 7.0+** — [Download](https://aka.ms/powershell-release?tag=stable)
- The tool will check for and optionally install missing modules on first run

### Required Modules

```
Microsoft.Graph.Identity.DirectoryManagement
Microsoft.Graph.Users
Az.Accounts
Az.Resources
ExchangeOnlineManagement
Microsoft.Online.SharePoint.PowerShell
Microsoft.PowerApps.Administration.PowerShell
PwshSpectreConsole
```

## Quick Start

```powershell
# Clone or download this folder, then:
Import-Module ./CloudSovereigntyScanner

# Launch the interactive scanner
Start-SovereigntyScan
```

## How It Works

1. **Select boundaries** — Choose which sovereignty zones matter to you (EU/EEA, US, APAC, UK, Canada)
2. **Select services** — Pick which Microsoft cloud services to scan (only available modules are offered)
3. **Authenticate** — Each service prompts for authentication independently (SSO via browser minimizes prompts)
4. **Scan** — Each service scanner enumerates resources and maps locations to sovereignty zones
5. **Review** — Results displayed in a color-coded terminal table with flagging for items outside your boundaries
6. **Export** — Optionally generate a self-contained HTML report for compliance documentation

## Sovereignty Classification

The tool classifies every data location into a sovereignty zone:

| Zone | Includes |
|---|---|
| EU/EEA | All EU/EEA member states + Switzerland (France, Germany, Norway, Sweden, etc.) |
| United States | US Azure regions, NAM M365 geo |
| APAC | Australia, Japan, India, South Korea, Southeast Asia, New Zealand, etc. |
| United Kingdom | UK (separate from EU/EEA post-Brexit) |
| Canada | Canadian regions |
| South America | Brazil, Chile, etc. |
| Middle East | UAE, Qatar, Israel, Saudi Arabia |
| Africa | South Africa |
| Global | Azure global resources (DNS, CDN) — not flagged |

### How Boundaries Work

Items in zones that match your selected boundaries show `OK` in green. Items in any other zone show `OUTSIDE` in red. The HTML report carries the same visual classification.

## Output

### Terminal UI

The tool uses [PwshSpectreConsole](https://www.powershellgallery.com/packages/PwshSpectreConsole) for rich colored tables with formatted zone badges. Falls back to `Write-Host` based tables if Spectre is unavailable.

### HTML Report

A self-contained HTML file with:
- Executive summary (total items, within/outside counts)
- Sovereignty zone breakdown table
- Filterable and searchable detail table of all resources
- Color-coded zone badges
- Client-side JavaScript filtering by service, zone, and flag status

Report filename: `SovereigntyReport_<TenantName>_<yyyyMMdd_HHmmss>.html`

## Permissions Required

| Service | Minimum Permission |
|---|---|
| Entra ID (Graph) | `Organization.Read.All`, `User.Read.All` |
| Azure | `Reader` role on target subscriptions |
| Exchange Online | `View-Only Recipients` role |
| SharePoint Online | SharePoint Administrator |
| Power Platform | Power Platform Administrator or Global Administrator |

## Authentication

Each service uses its own MSAL-based interactive authentication flow. The tool connects lazily — only authenticating to services you select. Browser-based SSO means you typically only enter credentials once if you're already signed in.

## Module Structure

```
CloudSovereigntyScanner/
├── CloudSovereigntyScanner.psd1          # Module manifest
├── CloudSovereigntyScanner.psm1          # Root module loader
├── Public/
│   └── Start-SovereigntyScan.ps1         # Main entry point
├── Private/
│   ├── RegionMap.ps1                     # Sovereignty zone lookup tables
│   ├── Test-Prerequisites.ps1            # Module/version checks
│   ├── Connect-Service.ps1               # Per-service authentication
│   ├── Disconnect-AllServices.ps1        # Cleanup
│   ├── Get-EntraIdLocations.ps1          # Entra ID scanner
│   ├── Get-AzureResourceLocations.ps1    # Azure scanner
│   ├── Get-M365DataLocations.ps1         # M365 scanner
│   ├── Get-PowerPlatformLocations.ps1    # Power Platform scanner
│   └── Export-SovereigntyReport.ps1      # HTML report generator
└── README.md
```

## License

MIT
