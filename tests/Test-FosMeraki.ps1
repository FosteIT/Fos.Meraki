<#
.SYNOPSIS
    Read-only smoke test of Fos.Meraki against your Meraki dashboard.
.DESCRIPTION
    Reads your organizations, one organization by id, and a few networks, devices and admins of an organization.
    Nothing is written: only Get cmdlets are called, and lists stop after -Count items. A failed call - an error, or
    the warning a failed Get gives - fails its step; the script exits 1 if any step failed.
.PARAMETER ApiKey
    A Dashboard API key (Organization > API & webhooks). Default: $env:MERAKI_DASHBOARD_API_KEY.
.PARAMETER OrganizationId
    The organization to read networks, devices and admins from. Default: the first one listed.
.PARAMETER BaseUrl
    Another region's dashboard, e.g. https://api.meraki.cn. Default: https://api.meraki.com.
.PARAMETER Count
    How many items each list reads. Default 5.
.EXAMPLE
    ./build.ps1; ./tests/Test-FosMeraki.ps1
#>
[CmdletBinding()]
param(
    [string]$ApiKey = $env:MERAKI_DASHBOARD_API_KEY,
    [string]$OrganizationId,
    [string]$BaseUrl,
    [ValidateRange(1, 100)]
    [int]$Count = 5
)

$ErrorActionPreference = 'Stop'
if (-not $ApiKey) { throw 'Give -ApiKey, or set $env:MERAKI_DASHBOARD_API_KEY.' }
$modules = Join-Path $PSScriptRoot '..' 'out' 'modules'
# One engine per session: build-all.ps1, or an earlier test, may have imported it already.
if (-not (Get-Module FosRest.Engine)) { Import-Module (Join-Path $modules 'FosRest.Engine') }
Import-Module (Join-Path $modules 'Fos.Meraki')

$script:failed = 0
function Step([string]$Title, [scriptblock]$Body) {
    Write-Host "`n== $Title" -ForegroundColor Cyan
    try {
        $output = & $Body 3>&1
        $warnings = @($output | Where-Object { $_ -is [System.Management.Automation.WarningRecord] })
        $output | Where-Object { $_ -isnot [System.Management.Automation.WarningRecord] } | Out-Host
        if ($warnings) { $script:failed++; $warnings | ForEach-Object { Write-Host "FAILED: $($_.Message)" -ForegroundColor Red } }
    }
    catch { $script:failed++; Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red }
}

Step 'Connect-FosMeraki' {
    $connect = @{ ApiKey = $ApiKey; PassThru = $true }
    if ($BaseUrl) { $connect.BaseUrl = $BaseUrl }
    Connect-FosMeraki @connect | Format-List Engine, AuthScheme, BaseUrl
}

$script:organization = $OrganizationId
Step 'Organizations' {
    $organizations = @(Get-FosMerakiOrganization | Select-Object -First $Count)
    $organizations | Format-Table name, id, url -AutoSize
    if (-not $script:organization) { $script:organization = $organizations | Select-Object -First 1 -ExpandProperty id }
}

Step 'One organization by id' {
    if (-not $script:organization) { 'No organizations.'; return }
    Get-FosMerakiOrganization -OrganizationId $script:organization | Format-List name, id, @{ n = 'api'; e = { $_.api.enabled } }
}

Step "First $Count networks" {
    if (-not $script:organization) { 'No organization.'; return }
    Get-FosMerakiOrganizationNetwork -OrganizationId $script:organization -PerPage $Count | Select-Object -First $Count |
        Format-Table name, id, @{ n = 'products'; e = { $_.productTypes -join ', ' } } -AutoSize
}

Step "First $Count devices" {
    if (-not $script:organization) { 'No organization.'; return }
    Get-FosMerakiOrganizationDevice -OrganizationId $script:organization -PerPage $Count | Select-Object -First $Count |
        Format-Table name, serial, model, networkId -AutoSize
}

Step "First $Count admins" {
    if (-not $script:organization) { 'No organization.'; return }
    Get-FosMerakiOrganizationAdmin -OrganizationId $script:organization | Select-Object -First $Count | Format-Table name, email, orgAccess -AutoSize
}

if ($script:failed) { Write-Host "`n$($script:failed) step(s) failed." -ForegroundColor Red; exit 1 }
Write-Host "`nEvery step passed." -ForegroundColor Green
