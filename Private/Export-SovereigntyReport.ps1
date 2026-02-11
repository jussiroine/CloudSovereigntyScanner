function Export-SovereigntyReport {
    <#
    .SYNOPSIS
        Generates a self-contained HTML report of data sovereignty scan results.
    .PARAMETER Results
        Array of scan result objects from all scanners.
    .PARAMETER TargetBoundaries
        Array of sovereignty boundary names used in the scan.
    .PARAMETER TenantName
        Name of the scanned tenant.
    .PARAMETER OutputPath
        Optional output file path. Defaults to current directory with timestamped name.
    .OUTPUTS
        The full path to the generated HTML file.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [PSCustomObject[]]$Results,

        [Parameter(Mandatory)]
        [string[]]$TargetBoundaries,

        [string]$TenantName = 'Unknown Tenant',

        [string]$OutputPath
    )

    if (-not $OutputPath) {
        $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
        $safeName = $TenantName -replace '[^a-zA-Z0-9\-_]', '_'
        $OutputPath = Join-Path (Get-Location) "SovereigntyReport_${safeName}_${timestamp}.html"
    }

    # --- Compute summary statistics ---
    $totalItems = $Results.Count
    $outsideCount = ($Results | Where-Object { $_.OutsideBoundary -eq $true }).Count
    $insideCount = $totalItems - $outsideCount

    $byZone = $Results | Group-Object -Property SovereigntyZone | Sort-Object -Property Count -Descending
    $byService = $Results | Group-Object -Property Service | Sort-Object -Property Name

    # Zone badge colors
    $zoneColors = @{
        'EU/EEA'         = '#2563eb'
        'United States'  = '#dc2626'
        'APAC'           = '#059669'
        'United Kingdom' = '#7c3aed'
        'Canada'         = '#d97706'
        'South America'  = '#0891b2'
        'Middle East'    = '#be185d'
        'Africa'         = '#65a30d'
        'Mexico'         = '#ea580c'
        'Global'         = '#6b7280'
        'Unknown'        = '#9ca3af'
    }

    # --- Build the rows for the detail table ---
    $tableRows = ""
    foreach ($r in ($Results | Sort-Object Service, ResourceType, ResourceName)) {
        $flagIcon = if ($r.OutsideBoundary) { '&#9888;' } else { '&#10003;' }
        $flagClass = if ($r.OutsideBoundary) { 'flag-outside' } else { 'flag-inside' }
        $zoneColor = if ($zoneColors.ContainsKey($r.SovereigntyZone)) { $zoneColors[$r.SovereigntyZone] } else { '#6b7280' }

        $escapedName = [System.Net.WebUtility]::HtmlEncode($r.ResourceName)
        $escapedDetails = [System.Net.WebUtility]::HtmlEncode($r.Details)

        $tableRows += @"
        <tr class="$flagClass">
            <td>$($r.Service)</td>
            <td>$($r.ResourceType)</td>
            <td class="resource-name">$escapedName</td>
            <td>$($r.LocationDisplayName)</td>
            <td><span class="zone-badge" style="background-color:$zoneColor">$($r.SovereigntyZone)</span></td>
            <td>$($r.SubRegion)</td>
            <td class="flag-cell"><span class="$flagClass">$flagIcon</span></td>
            <td class="details">$escapedDetails</td>
        </tr>
"@
    }

    # --- Zone summary rows ---
    $zoneSummaryRows = ""
    foreach ($z in $byZone) {
        $isTarget = $z.Name -in $TargetBoundaries
        $statusClass = if ($isTarget) { 'zone-ok' } else { 'zone-warn' }
        $zoneColor = if ($zoneColors.ContainsKey($z.Name)) { $zoneColors[$z.Name] } else { '#6b7280' }
        $svcBreakdown = ($z.Group | Group-Object Service | ForEach-Object { "$($_.Name): $($_.Count)" }) -join ', '

        $zoneSummaryRows += @"
        <tr class="$statusClass">
            <td><span class="zone-badge" style="background-color:$zoneColor">$($z.Name)</span></td>
            <td>$($z.Count)</td>
            <td>$svcBreakdown</td>
            <td>$(if ($isTarget) { 'Within boundary' } else { 'OUTSIDE boundary' })</td>
        </tr>
"@
    }

    # --- Service filter options ---
    $serviceOptions = ($byService | ForEach-Object { "<option value='$($_.Name)'>$($_.Name)</option>" }) -join "`n            "

    # --- Boundary tags ---
    $boundaryTags = ($TargetBoundaries | ForEach-Object { "<span class='boundary-tag'>$_</span>" }) -join "`n        "

    $reportDate = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $escapedTenant = [System.Net.WebUtility]::HtmlEncode($TenantName)

    # --- Generate HTML ---
    $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Data Sovereignty Report - $escapedTenant</title>
    <style>
        :root {
            --bg: #f8fafc; --card-bg: #ffffff; --text: #1e293b; --text-muted: #64748b;
            --border: #e2e8f0; --accent: #2563eb; --danger: #dc2626; --success: #059669;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
               background: var(--bg); color: var(--text); line-height: 1.6; padding: 2rem; }
        .container { max-width: 1400px; margin: 0 auto; }
        h1 { font-size: 1.75rem; margin-bottom: 0.25rem; }
        h2 { font-size: 1.25rem; margin: 2rem 0 1rem; color: var(--accent); border-bottom: 2px solid var(--accent); padding-bottom: 0.5rem; }
        .meta { color: var(--text-muted); font-size: 0.875rem; margin-bottom: 2rem; }
        .summary-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-bottom: 2rem; }
        .summary-card { background: var(--card-bg); border: 1px solid var(--border); border-radius: 8px;
                        padding: 1.25rem; text-align: center; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .summary-card .number { font-size: 2.5rem; font-weight: 700; }
        .summary-card .label { font-size: 0.875rem; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.05em; }
        .number.ok { color: var(--success); }
        .number.warn { color: var(--danger); }
        table { width: 100%; border-collapse: collapse; background: var(--card-bg);
                border: 1px solid var(--border); border-radius: 8px; overflow: hidden;
                box-shadow: 0 1px 3px rgba(0,0,0,0.05); margin-bottom: 2rem; }
        th { background: #f1f5f9; text-align: left; padding: 0.75rem 1rem; font-size: 0.8rem;
             text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); position: sticky; top: 0; }
        td { padding: 0.6rem 1rem; border-top: 1px solid var(--border); font-size: 0.875rem; }
        tr:hover { background: #f8fafc; }
        .zone-badge { display: inline-block; padding: 0.2em 0.6em; border-radius: 4px; color: white;
                      font-size: 0.75rem; font-weight: 600; white-space: nowrap; }
        .flag-outside span { color: var(--danger); font-weight: bold; font-size: 1.1rem; }
        .flag-inside span { color: var(--success); font-size: 1.1rem; }
        .resource-name { max-width: 300px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .details { max-width: 250px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
                   color: var(--text-muted); font-size: 0.8rem; }
        .zone-ok td:last-child { color: var(--success); font-weight: 600; }
        .zone-warn td:last-child { color: var(--danger); font-weight: 600; }
        .filter-bar { margin-bottom: 1rem; display: flex; gap: 1rem; flex-wrap: wrap; align-items: center; }
        .filter-bar input, .filter-bar select { padding: 0.5rem 0.75rem; border: 1px solid var(--border);
            border-radius: 6px; font-size: 0.875rem; }
        .filter-bar input { min-width: 250px; }
        .filter-bar label { font-size: 0.8rem; color: var(--text-muted); }
        .boundaries { display: flex; gap: 0.5rem; flex-wrap: wrap; margin-bottom: 1.5rem; }
        .boundary-tag { background: var(--accent); color: white; padding: 0.3em 0.8em; border-radius: 20px;
                        font-size: 0.8rem; font-weight: 600; }
        footer { margin-top: 3rem; padding-top: 1rem; border-top: 1px solid var(--border);
                 color: var(--text-muted); font-size: 0.8rem; text-align: center; }
    </style>
</head>
<body>
<div class="container">
    <h1>&#128737; Cloud Data Sovereignty Report</h1>
    <p class="meta">
        Tenant: <strong>$escapedTenant</strong> &nbsp;|&nbsp;
        Generated: <strong>$reportDate</strong>
    </p>

    <div class="boundaries">
        <span style="font-size:0.85rem;color:var(--text-muted);margin-right:0.25rem;">Target boundaries:</span>
        $boundaryTags
    </div>

    <div class="summary-grid">
        <div class="summary-card">
            <div class="number">$totalItems</div>
            <div class="label">Total Data Locations</div>
        </div>
        <div class="summary-card">
            <div class="number ok">$insideCount</div>
            <div class="label">Within Boundaries</div>
        </div>
        <div class="summary-card">
            <div class="number warn">$outsideCount</div>
            <div class="label">Outside Boundaries</div>
        </div>
        <div class="summary-card">
            <div class="number">$($byZone.Count)</div>
            <div class="label">Sovereignty Zones</div>
        </div>
    </div>

    <h2>Sovereignty Zone Summary</h2>
    <table>
        <thead><tr><th>Zone</th><th>Count</th><th>Services</th><th>Status</th></tr></thead>
        <tbody>$zoneSummaryRows</tbody>
    </table>

    <h2>Detailed Results</h2>
    <div class="filter-bar">
        <input type="text" id="searchInput" placeholder="Filter by name, type, location..." oninput="filterTable()">
        <select id="serviceFilter" onchange="filterTable()">
            <option value="">All Services</option>
            $serviceOptions
        </select>
        <select id="flagFilter" onchange="filterTable()">
            <option value="">All</option>
            <option value="outside">Outside boundary only</option>
            <option value="inside">Within boundary only</option>
        </select>
    </div>
    <table id="detailTable">
        <thead>
            <tr>
                <th>Service</th><th>Resource Type</th><th>Resource Name</th>
                <th>Location</th><th>Sovereignty Zone</th><th>Sub-Region</th>
                <th>Flag</th><th>Details</th>
            </tr>
        </thead>
        <tbody>$tableRows</tbody>
    </table>
</div>

<footer>
    Cloud Data Sovereignty Scanner v1.0 &mdash; Report generated $reportDate
</footer>

<script>
function filterTable() {
    const search = document.getElementById('searchInput').value.toLowerCase();
    const svc = document.getElementById('serviceFilter').value;
    const flag = document.getElementById('flagFilter').value;
    const rows = document.querySelectorAll('#detailTable tbody tr');
    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        const service = row.cells[0].textContent;
        const isOutside = row.classList.contains('flag-outside');
        let show = true;
        if (search && !text.includes(search)) show = false;
        if (svc && service !== svc) show = false;
        if (flag === 'outside' && !isOutside) show = false;
        if (flag === 'inside' && isOutside) show = false;
        row.style.display = show ? '' : 'none';
    });
}
</script>
</body>
</html>
"@

    try {
        $html | Out-File -FilePath $OutputPath -Encoding utf8 -Force
        Write-Host "  HTML report saved to: $OutputPath" -ForegroundColor Green
        return $OutputPath
    }
    catch {
        Write-Warning "  Failed to save HTML report: $_"
        return $null
    }
}
