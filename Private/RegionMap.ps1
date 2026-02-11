# Region and sovereignty zone classification lookup tables

function Get-AzureRegionMap {
    <#
    .SYNOPSIS
        Returns a hashtable mapping Azure geographyGroup values to sovereignty zones.
    #>
    return @{
        # Azure geographyGroup -> Sovereignty Zone
        'US'            = 'United States'
        'Europe'        = 'EU/EEA'
        'Asia Pacific'  = 'APAC'
        'Middle East'   = 'Middle East'
        'Africa'        = 'Africa'
        'South America' = 'South America'
    }
}

function Get-AzureGeographyDetail {
    <#
    .SYNOPSIS
        Returns a hashtable mapping Azure geography names to sovereignty sub-regions.
    #>
    return @{
        # EU/EEA
        'Europe'        = @{ Zone = 'EU/EEA';          SubRegion = 'Europe (Multi-country)' }
        'France'        = @{ Zone = 'EU/EEA';          SubRegion = 'France' }
        'Germany'       = @{ Zone = 'EU/EEA';          SubRegion = 'Germany' }
        'Norway'        = @{ Zone = 'EU/EEA';          SubRegion = 'Norway' }
        'Sweden'        = @{ Zone = 'EU/EEA';          SubRegion = 'Sweden' }
        'Switzerland'   = @{ Zone = 'EU/EEA';          SubRegion = 'Switzerland' }
        'Italy'         = @{ Zone = 'EU/EEA';          SubRegion = 'Italy' }
        'Poland'        = @{ Zone = 'EU/EEA';          SubRegion = 'Poland' }
        'Spain'         = @{ Zone = 'EU/EEA';          SubRegion = 'Spain' }
        'Austria'       = @{ Zone = 'EU/EEA';          SubRegion = 'Austria' }
        'Finland'       = @{ Zone = 'EU/EEA';          SubRegion = 'Finland' }
        'Greece'        = @{ Zone = 'EU/EEA';          SubRegion = 'Greece' }
        'Belgium'       = @{ Zone = 'EU/EEA';          SubRegion = 'Belgium' }
        'Denmark'       = @{ Zone = 'EU/EEA';          SubRegion = 'Denmark' }
        # UK - separate from EU/EEA post-Brexit
        'United Kingdom' = @{ Zone = 'United Kingdom'; SubRegion = 'United Kingdom' }
        # United States
        'United States' = @{ Zone = 'United States';   SubRegion = 'United States' }
        # APAC sub-regions
        'Asia Pacific'  = @{ Zone = 'APAC';            SubRegion = 'Asia Pacific (Multi-country)' }
        'Australia'     = @{ Zone = 'APAC';            SubRegion = 'Australia' }
        'Japan'         = @{ Zone = 'APAC';            SubRegion = 'Japan' }
        'India'         = @{ Zone = 'APAC';            SubRegion = 'India' }
        'Korea'         = @{ Zone = 'APAC';            SubRegion = 'South Korea' }
        'Southeast Asia' = @{ Zone = 'APAC';           SubRegion = 'Southeast Asia' }
        'East Asia'     = @{ Zone = 'APAC';            SubRegion = 'East Asia' }
        'New Zealand'   = @{ Zone = 'APAC';            SubRegion = 'New Zealand' }
        'Indonesia'     = @{ Zone = 'APAC';            SubRegion = 'Indonesia' }
        'Malaysia'      = @{ Zone = 'APAC';            SubRegion = 'Malaysia' }
        'Taiwan'        = @{ Zone = 'APAC';            SubRegion = 'Taiwan' }
        # Other
        'Brazil'        = @{ Zone = 'South America';   SubRegion = 'Brazil' }
        'Chile'         = @{ Zone = 'South America';   SubRegion = 'Chile' }
        'Canada'        = @{ Zone = 'Canada';          SubRegion = 'Canada' }
        'Mexico'        = @{ Zone = 'Mexico';          SubRegion = 'Mexico' }
        'South Africa'  = @{ Zone = 'Africa';          SubRegion = 'South Africa' }
        'UAE'           = @{ Zone = 'Middle East';     SubRegion = 'United Arab Emirates' }
        'Qatar'         = @{ Zone = 'Middle East';     SubRegion = 'Qatar' }
        'Israel'        = @{ Zone = 'Middle East';     SubRegion = 'Israel' }
        'Saudi Arabia'  = @{ Zone = 'Middle East';     SubRegion = 'Saudi Arabia' }
    }
}

function Get-M365GeoCodeMap {
    <#
    .SYNOPSIS
        Returns a hashtable mapping M365 geo codes to sovereignty zones.
    #>
    return @{
        'NAM' = @{ Zone = 'United States';   SubRegion = 'North America';    DisplayName = 'North America' }
        'EUR' = @{ Zone = 'EU/EEA';          SubRegion = 'Europe';           DisplayName = 'Europe' }
        'GBR' = @{ Zone = 'United Kingdom';  SubRegion = 'United Kingdom';   DisplayName = 'United Kingdom' }
        'APC' = @{ Zone = 'APAC';            SubRegion = 'Asia Pacific';     DisplayName = 'Asia Pacific' }
        'AUS' = @{ Zone = 'APAC';            SubRegion = 'Australia';        DisplayName = 'Australia' }
        'JPN' = @{ Zone = 'APAC';            SubRegion = 'Japan';            DisplayName = 'Japan' }
        'IND' = @{ Zone = 'APAC';            SubRegion = 'India';            DisplayName = 'India' }
        'KOR' = @{ Zone = 'APAC';            SubRegion = 'South Korea';      DisplayName = 'South Korea' }
        'CAN' = @{ Zone = 'Canada';          SubRegion = 'Canada';           DisplayName = 'Canada' }
        'BRA' = @{ Zone = 'South America';   SubRegion = 'Brazil';           DisplayName = 'Brazil' }
        'FRA' = @{ Zone = 'EU/EEA';          SubRegion = 'France';           DisplayName = 'France' }
        'DEU' = @{ Zone = 'EU/EEA';          SubRegion = 'Germany';          DisplayName = 'Germany' }
        'NOR' = @{ Zone = 'EU/EEA';          SubRegion = 'Norway';           DisplayName = 'Norway' }
        'SWE' = @{ Zone = 'EU/EEA';          SubRegion = 'Sweden';           DisplayName = 'Sweden' }
        'CHE' = @{ Zone = 'EU/EEA';          SubRegion = 'Switzerland';      DisplayName = 'Switzerland' }
        'ZAF' = @{ Zone = 'Africa';          SubRegion = 'South Africa';     DisplayName = 'South Africa' }
        'ARE' = @{ Zone = 'Middle East';     SubRegion = 'UAE';              DisplayName = 'United Arab Emirates' }
        'QAT' = @{ Zone = 'Middle East';     SubRegion = 'Qatar';            DisplayName = 'Qatar' }
        'POL' = @{ Zone = 'EU/EEA';          SubRegion = 'Poland';           DisplayName = 'Poland' }
        'ITA' = @{ Zone = 'EU/EEA';          SubRegion = 'Italy';            DisplayName = 'Italy' }
        'ISR' = @{ Zone = 'Middle East';     SubRegion = 'Israel';           DisplayName = 'Israel' }
        'ESP' = @{ Zone = 'EU/EEA';          SubRegion = 'Spain';            DisplayName = 'Spain' }
        'MEX' = @{ Zone = 'Mexico';          SubRegion = 'Mexico';           DisplayName = 'Mexico' }
        'MYS' = @{ Zone = 'APAC';            SubRegion = 'Malaysia';         DisplayName = 'Malaysia' }
        'IDN' = @{ Zone = 'APAC';            SubRegion = 'Indonesia';        DisplayName = 'Indonesia' }
        'NZL' = @{ Zone = 'APAC';            SubRegion = 'New Zealand';      DisplayName = 'New Zealand' }
        'CHL' = @{ Zone = 'South America';   SubRegion = 'Chile';            DisplayName = 'Chile' }
        'AUT' = @{ Zone = 'EU/EEA';          SubRegion = 'Austria';          DisplayName = 'Austria' }
        'TWN' = @{ Zone = 'APAC';            SubRegion = 'Taiwan';           DisplayName = 'Taiwan' }
    }
}

function Get-PowerPlatformRegionMap {
    <#
    .SYNOPSIS
        Returns a hashtable mapping Power Platform region identifiers to sovereignty zones.
    #>
    return @{
        'unitedstates'      = @{ Zone = 'United States';   SubRegion = 'United States';       DisplayName = 'United States' }
        'unitedstatesfirstrelease' = @{ Zone = 'United States'; SubRegion = 'United States'; DisplayName = 'United States (First Release)' }
        'europe'            = @{ Zone = 'EU/EEA';          SubRegion = 'Europe';              DisplayName = 'Europe' }
        'asia'              = @{ Zone = 'APAC';            SubRegion = 'Asia Pacific';        DisplayName = 'Asia' }
        'australia'         = @{ Zone = 'APAC';            SubRegion = 'Australia';           DisplayName = 'Australia' }
        'japan'             = @{ Zone = 'APAC';            SubRegion = 'Japan';               DisplayName = 'Japan' }
        'india'             = @{ Zone = 'APAC';            SubRegion = 'India';               DisplayName = 'India' }
        'canada'            = @{ Zone = 'Canada';          SubRegion = 'Canada';              DisplayName = 'Canada' }
        'southamerica'      = @{ Zone = 'South America';   SubRegion = 'South America';      DisplayName = 'South America' }
        'unitedkingdom'     = @{ Zone = 'United Kingdom';  SubRegion = 'United Kingdom';     DisplayName = 'United Kingdom' }
        'france'            = @{ Zone = 'EU/EEA';          SubRegion = 'France';              DisplayName = 'France' }
        'germany'           = @{ Zone = 'EU/EEA';          SubRegion = 'Germany';             DisplayName = 'Germany' }
        'unitedarabemirates' = @{ Zone = 'Middle East';    SubRegion = 'United Arab Emirates'; DisplayName = 'UAE' }
        'southafrica'       = @{ Zone = 'Africa';          SubRegion = 'South Africa';       DisplayName = 'South Africa' }
        'switzerland'       = @{ Zone = 'EU/EEA';          SubRegion = 'Switzerland';        DisplayName = 'Switzerland' }
        'korea'             = @{ Zone = 'APAC';            SubRegion = 'South Korea';        DisplayName = 'South Korea' }
        'norway'            = @{ Zone = 'EU/EEA';          SubRegion = 'Norway';              DisplayName = 'Norway' }
        'singapore'         = @{ Zone = 'APAC';            SubRegion = 'Southeast Asia';     DisplayName = 'Singapore' }
        'sweden'            = @{ Zone = 'EU/EEA';          SubRegion = 'Sweden';              DisplayName = 'Sweden' }
    }
}

function Get-EntraCountryToGeoMap {
    <#
    .SYNOPSIS
        Returns the Entra ID country-code to data-geo mapping.
        Based on Microsoft documentation for Entra ID data residency.
    #>
    return @{
        # North America
        'US' = @{ Geo = 'North America'; Zone = 'United States'; SubRegion = 'United States' }
        'CA' = @{ Geo = 'North America'; Zone = 'Canada';        SubRegion = 'Canada' }
        'MX' = @{ Geo = 'North America'; Zone = 'Mexico';        SubRegion = 'Mexico' }
        'PR' = @{ Geo = 'North America'; Zone = 'United States'; SubRegion = 'United States' }
        # EMEA -> EU/EEA (select countries)
        'DE' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Germany' }
        'FR' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'France' }
        'NL' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Netherlands' }
        'AT' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Austria' }
        'BE' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Belgium' }
        'IT' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Italy' }
        'ES' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Spain' }
        'PT' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Portugal' }
        'IE' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Ireland' }
        'FI' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Finland' }
        'SE' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Sweden' }
        'NO' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Norway' }
        'DK' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Denmark' }
        'PL' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Poland' }
        'CZ' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Czech Republic' }
        'GR' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Greece' }
        'HU' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Hungary' }
        'RO' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Romania' }
        'BG' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Bulgaria' }
        'HR' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Croatia' }
        'SK' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Slovakia' }
        'SI' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Slovenia' }
        'LT' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Lithuania' }
        'LV' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Latvia' }
        'EE' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Estonia' }
        'LU' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Luxembourg' }
        'MT' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Malta' }
        'CY' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Cyprus' }
        'IS' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Iceland' }
        'LI' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Liechtenstein' }
        'CH' = @{ Geo = 'EMEA'; Zone = 'EU/EEA';          SubRegion = 'Switzerland' }
        # EMEA -> UK
        'GB' = @{ Geo = 'EMEA'; Zone = 'United Kingdom';  SubRegion = 'United Kingdom' }
        # EMEA -> Middle East
        'AE' = @{ Geo = 'EMEA'; Zone = 'Middle East';     SubRegion = 'United Arab Emirates' }
        'IL' = @{ Geo = 'EMEA'; Zone = 'Middle East';     SubRegion = 'Israel' }
        'QA' = @{ Geo = 'EMEA'; Zone = 'Middle East';     SubRegion = 'Qatar' }
        'SA' = @{ Geo = 'EMEA'; Zone = 'Middle East';     SubRegion = 'Saudi Arabia' }
        # EMEA -> Africa
        'ZA' = @{ Geo = 'EMEA'; Zone = 'Africa';          SubRegion = 'South Africa' }
        # Asia Pacific
        'AU' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Australia' }
        'NZ' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'New Zealand' }
        'JP' = @{ Geo = 'Japan';        Zone = 'APAC';    SubRegion = 'Japan' }
        'IN' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'India' }
        'KR' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'South Korea' }
        'SG' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Singapore' }
        'MY' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Malaysia' }
        'ID' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Indonesia' }
        'TW' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Taiwan' }
        'TH' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Thailand' }
        'PH' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Philippines' }
        'HK' = @{ Geo = 'Asia/Pacific'; Zone = 'APAC';    SubRegion = 'Hong Kong' }
        # South America
        'BR' = @{ Geo = 'South America'; Zone = 'South America'; SubRegion = 'Brazil' }
        'CL' = @{ Geo = 'South America'; Zone = 'South America'; SubRegion = 'Chile' }
        'AR' = @{ Geo = 'South America'; Zone = 'South America'; SubRegion = 'Argentina' }
        'CO' = @{ Geo = 'South America'; Zone = 'South America'; SubRegion = 'Colombia' }
    }
}

function Get-AzureRegionDisplayNames {
    <#
    .SYNOPSIS
        Returns a hashtable mapping Azure region short names to display names.
        Used as a fallback when the live API is not available.
    #>
    return @{
        'eastus'             = @{ DisplayName = 'East US';              Geography = 'United States';  GeographyGroup = 'US' }
        'eastus2'            = @{ DisplayName = 'East US 2';            Geography = 'United States';  GeographyGroup = 'US' }
        'westus'             = @{ DisplayName = 'West US';              Geography = 'United States';  GeographyGroup = 'US' }
        'westus2'            = @{ DisplayName = 'West US 2';            Geography = 'United States';  GeographyGroup = 'US' }
        'westus3'            = @{ DisplayName = 'West US 3';            Geography = 'United States';  GeographyGroup = 'US' }
        'centralus'          = @{ DisplayName = 'Central US';           Geography = 'United States';  GeographyGroup = 'US' }
        'northcentralus'     = @{ DisplayName = 'North Central US';     Geography = 'United States';  GeographyGroup = 'US' }
        'southcentralus'     = @{ DisplayName = 'South Central US';     Geography = 'United States';  GeographyGroup = 'US' }
        'westcentralus'      = @{ DisplayName = 'West Central US';      Geography = 'United States';  GeographyGroup = 'US' }
        'northeurope'        = @{ DisplayName = 'North Europe';         Geography = 'Europe';         GeographyGroup = 'Europe' }
        'westeurope'         = @{ DisplayName = 'West Europe';          Geography = 'Europe';         GeographyGroup = 'Europe' }
        'uksouth'            = @{ DisplayName = 'UK South';             Geography = 'United Kingdom'; GeographyGroup = 'Europe' }
        'ukwest'             = @{ DisplayName = 'UK West';              Geography = 'United Kingdom'; GeographyGroup = 'Europe' }
        'francecentral'      = @{ DisplayName = 'France Central';       Geography = 'France';         GeographyGroup = 'Europe' }
        'francesouth'        = @{ DisplayName = 'France South';         Geography = 'France';         GeographyGroup = 'Europe' }
        'germanywestcentral' = @{ DisplayName = 'Germany West Central'; Geography = 'Germany';        GeographyGroup = 'Europe' }
        'germanynorth'       = @{ DisplayName = 'Germany North';        Geography = 'Germany';        GeographyGroup = 'Europe' }
        'switzerlandnorth'   = @{ DisplayName = 'Switzerland North';    Geography = 'Switzerland';    GeographyGroup = 'Europe' }
        'switzerlandwest'    = @{ DisplayName = 'Switzerland West';     Geography = 'Switzerland';    GeographyGroup = 'Europe' }
        'norwayeast'         = @{ DisplayName = 'Norway East';          Geography = 'Norway';         GeographyGroup = 'Europe' }
        'norwaywest'         = @{ DisplayName = 'Norway West';          Geography = 'Norway';         GeographyGroup = 'Europe' }
        'swedencentral'      = @{ DisplayName = 'Sweden Central';       Geography = 'Sweden';         GeographyGroup = 'Europe' }
        'swedensouth'        = @{ DisplayName = 'Sweden South';         Geography = 'Sweden';         GeographyGroup = 'Europe' }
        'polandcentral'      = @{ DisplayName = 'Poland Central';       Geography = 'Poland';         GeographyGroup = 'Europe' }
        'italynorth'         = @{ DisplayName = 'Italy North';          Geography = 'Italy';          GeographyGroup = 'Europe' }
        'spaincentral'       = @{ DisplayName = 'Spain Central';        Geography = 'Spain';          GeographyGroup = 'Europe' }
        'austriaeast'        = @{ DisplayName = 'Austria East';         Geography = 'Austria';        GeographyGroup = 'Europe' }
        'finlandcentral'     = @{ DisplayName = 'Finland Central';      Geography = 'Finland';        GeographyGroup = 'Europe' }
        'greececentral'      = @{ DisplayName = 'Greece Central';       Geography = 'Greece';         GeographyGroup = 'Europe' }
        'belgiumcentral'     = @{ DisplayName = 'Belgium Central';      Geography = 'Belgium';        GeographyGroup = 'Europe' }
        'denmarkeast'        = @{ DisplayName = 'Denmark East';         Geography = 'Denmark';        GeographyGroup = 'Europe' }
        'eastasia'           = @{ DisplayName = 'East Asia';            Geography = 'Asia Pacific';   GeographyGroup = 'Asia Pacific' }
        'southeastasia'      = @{ DisplayName = 'Southeast Asia';       Geography = 'Asia Pacific';   GeographyGroup = 'Asia Pacific' }
        'australiaeast'      = @{ DisplayName = 'Australia East';       Geography = 'Australia';      GeographyGroup = 'Asia Pacific' }
        'australiasoutheast' = @{ DisplayName = 'Australia Southeast';  Geography = 'Australia';      GeographyGroup = 'Asia Pacific' }
        'australiacentral'   = @{ DisplayName = 'Australia Central';    Geography = 'Australia';      GeographyGroup = 'Asia Pacific' }
        'australiacentral2'  = @{ DisplayName = 'Australia Central 2';  Geography = 'Australia';      GeographyGroup = 'Asia Pacific' }
        'japaneast'          = @{ DisplayName = 'Japan East';           Geography = 'Japan';          GeographyGroup = 'Asia Pacific' }
        'japanwest'          = @{ DisplayName = 'Japan West';           Geography = 'Japan';          GeographyGroup = 'Asia Pacific' }
        'koreacentral'       = @{ DisplayName = 'Korea Central';        Geography = 'Korea';          GeographyGroup = 'Asia Pacific' }
        'koreasouth'         = @{ DisplayName = 'Korea South';          Geography = 'Korea';          GeographyGroup = 'Asia Pacific' }
        'centralindia'       = @{ DisplayName = 'Central India';        Geography = 'India';          GeographyGroup = 'Asia Pacific' }
        'southindia'         = @{ DisplayName = 'South India';          Geography = 'India';          GeographyGroup = 'Asia Pacific' }
        'westindia'          = @{ DisplayName = 'West India';           Geography = 'India';          GeographyGroup = 'Asia Pacific' }
        'jioindiawest'       = @{ DisplayName = 'Jio India West';      Geography = 'India';          GeographyGroup = 'Asia Pacific' }
        'jioindiacentral'    = @{ DisplayName = 'Jio India Central';    Geography = 'India';          GeographyGroup = 'Asia Pacific' }
        'newzealandnorth'    = @{ DisplayName = 'New Zealand North';    Geography = 'New Zealand';    GeographyGroup = 'Asia Pacific' }
        'indonesiacentral'   = @{ DisplayName = 'Indonesia Central';    Geography = 'Indonesia';      GeographyGroup = 'Asia Pacific' }
        'malaysiawest'       = @{ DisplayName = 'Malaysia West';        Geography = 'Malaysia';       GeographyGroup = 'Asia Pacific' }
        'taiwannorth'        = @{ DisplayName = 'Taiwan North';         Geography = 'Taiwan';         GeographyGroup = 'Asia Pacific' }
        'canadacentral'      = @{ DisplayName = 'Canada Central';       Geography = 'Canada';         GeographyGroup = 'US' }
        'canadaeast'         = @{ DisplayName = 'Canada East';          Geography = 'Canada';         GeographyGroup = 'US' }
        'brazilsouth'        = @{ DisplayName = 'Brazil South';         Geography = 'Brazil';         GeographyGroup = 'South America' }
        'brazilsoutheast'    = @{ DisplayName = 'Brazil Southeast';     Geography = 'Brazil';         GeographyGroup = 'South America' }
        'southafricanorth'   = @{ DisplayName = 'South Africa North';   Geography = 'South Africa';   GeographyGroup = 'Africa' }
        'southafricawest'    = @{ DisplayName = 'South Africa West';    Geography = 'South Africa';   GeographyGroup = 'Africa' }
        'uaenorth'           = @{ DisplayName = 'UAE North';            Geography = 'UAE';            GeographyGroup = 'Middle East' }
        'uaecentral'         = @{ DisplayName = 'UAE Central';          Geography = 'UAE';            GeographyGroup = 'Middle East' }
        'qatarcentral'       = @{ DisplayName = 'Qatar Central';        Geography = 'Qatar';          GeographyGroup = 'Middle East' }
        'israelcentral'      = @{ DisplayName = 'Israel Central';       Geography = 'Israel';         GeographyGroup = 'Middle East' }
        'mexicocentral'      = @{ DisplayName = 'Mexico Central';       Geography = 'Mexico';         GeographyGroup = 'US' }
    }
}

function Resolve-SovereigntyZone {
    <#
    .SYNOPSIS
        Resolves a location string to a sovereignty zone and sub-region.
    .PARAMETER Location
        The Azure region name, M365 geo code, Power Platform region, or Entra country code.
    .PARAMETER Source
        The source type: 'AzureRegion', 'M365Geo', 'PowerPlatform', 'EntraCountry'.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Location,
        [Parameter(Mandatory)][ValidateSet('AzureRegion', 'M365Geo', 'PowerPlatform', 'EntraCountry')]
        [string]$Source
    )

    $result = @{
        Zone         = 'Unknown'
        SubRegion    = 'Unknown'
        DisplayName  = $Location
    }

    switch ($Source) {
        'AzureRegion' {
            $regionMap = Get-AzureRegionDisplayNames
            $geoDetail = Get-AzureGeographyDetail
            $key = $Location.ToLower() -replace '\s', ''
            if ($regionMap.ContainsKey($key)) {
                $entry = $regionMap[$key]
                $result.DisplayName = $entry.DisplayName
                if ($geoDetail.ContainsKey($entry.Geography)) {
                    $result.Zone = $geoDetail[$entry.Geography].Zone
                    $result.SubRegion = $geoDetail[$entry.Geography].SubRegion
                }
            }
            # Try live data stored in script scope if available
            if ($result.Zone -eq 'Unknown' -and $script:LiveAzureRegions -and $script:LiveAzureRegions.ContainsKey($key)) {
                $live = $script:LiveAzureRegions[$key]
                $result.DisplayName = $live.DisplayName
                $result.Zone = $live.Zone
                $result.SubRegion = $live.SubRegion
            }
        }
        'M365Geo' {
            $m365Map = Get-M365GeoCodeMap
            $key = $Location.ToUpper()
            if ($m365Map.ContainsKey($key)) {
                $entry = $m365Map[$key]
                $result.Zone = $entry.Zone
                $result.SubRegion = $entry.SubRegion
                $result.DisplayName = $entry.DisplayName
            }
        }
        'PowerPlatform' {
            $ppMap = Get-PowerPlatformRegionMap
            $key = $Location.ToLower() -replace '\s', ''
            if ($ppMap.ContainsKey($key)) {
                $entry = $ppMap[$key]
                $result.Zone = $entry.Zone
                $result.SubRegion = $entry.SubRegion
                $result.DisplayName = $entry.DisplayName
            }
        }
        'EntraCountry' {
            $entraMap = Get-EntraCountryToGeoMap
            $key = $Location.ToUpper()
            if ($entraMap.ContainsKey($key)) {
                $entry = $entraMap[$key]
                $result.Zone = $entry.Zone
                $result.SubRegion = $entry.SubRegion
                $result.DisplayName = "$($entry.SubRegion) ($($entry.Geo) geo)"
            }
        }
    }

    return [PSCustomObject]$result
}

function Test-OutsideBoundary {
    <#
    .SYNOPSIS
        Checks whether a sovereignty zone is outside the user-selected target boundaries.
    .PARAMETER Zone
        The sovereignty zone of the data location.
    .PARAMETER TargetBoundaries
        Array of user-selected boundary names (e.g., 'EU/EEA', 'United States', 'APAC').
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Zone,
        [Parameter(Mandatory)][string[]]$TargetBoundaries
    )

    if ($Zone -eq 'Unknown') { return $true }
    return -not ($Zone -in $TargetBoundaries)
}
