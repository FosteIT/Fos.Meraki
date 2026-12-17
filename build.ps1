<#
.SYNOPSIS
    Builds the Fos.Meraki PowerShell module and .NET client from Cisco's Meraki Dashboard API (github.com/meraki/openapi), with FosRest's fosrest tool.
.DESCRIPTION
    Downloads the newest spec into api-docs/ when there is none yet, or with -Update, then generates and builds from
    product.json with the fosrest tool (fosrest.ps1). The module lands in out/modules/ (with
    FosRest.Engine beside it); with -Pack, the client package in out/packages/. Every cmdlet the spec describes, writes
    included: try writes on a test organization first.

    Close PowerShell sessions that have out/modules/Fos.Meraki imported first: a loaded binary module can't be
    overwritten.
.PARAMETER Update
    Download the newest spec again.
.PARAMETER Pack
    Also write the Fos.Meraki NuGet package.
.PARAMETER Install
    Then install the built modules, FosRest.Engine included, into your PowerShell module folder
    (fosrest install), so Import-Module and auto-loading find them from anywhere.
#>
[CmdletBinding()]
param(
    [switch]$Update,
    [switch]$Pack,
    [switch]$Install
)

$ErrorActionPreference = 'Stop'
# The fosrest tool: your FosRest checkout's, or the version .config/dotnet-tools.json pins (see fosrest.ps1).
$fosrest = Join-Path $PSScriptRoot 'fosrest.ps1'

$arguments = @('build', (Join-Path $PSScriptRoot 'product.json'), '--clean')
if ($Update) { $arguments += '--update' }
if ($Pack) { $arguments += '--pack' }
& $fosrest @arguments
if ($LASTEXITCODE -ne 0) { throw "fosrest failed with exit code $LASTEXITCODE." }
if ($Install) {
    & $fosrest install (Join-Path $PSScriptRoot 'out' 'modules')
    if ($LASTEXITCODE -ne 0) { throw "fosrest install failed with exit code $LASTEXITCODE." }
}
