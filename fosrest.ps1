<#
.SYNOPSIS
    Runs the fosrest tool: a FosRest checkout's while the generator is being worked on, else the version
    .config/dotnet-tools.json pins.
.DESCRIPTION
    The checkout is $env:FOSREST_ROOT, else a FosRest folder beside this repository or beside a folder above it
    (C:\Dev\FosRest for C:\Dev\Fos.Meraki). It runs with dotnet run, so a change to the generator is in the next build.

    Without one - in CI, or with $env:FOSREST_ROOT = 'tool' - the pinned version: dotnet tool restore, then dotnet tool run
    fosrest. That needs the version on a NuGet feed this machine knows.

    build.ps1 runs the tool through this; so can you, with any of its commands (./fosrest.ps1 help).
.EXAMPLE
    ./fosrest.ps1 test ./out
.EXAMPLE
    ./fosrest.ps1 specs ./product.json --update
#>

$ErrorActionPreference = 'Stop'
$root = $env:FOSREST_ROOT
if (-not $root) {
    for ($dir = Split-Path $PSScriptRoot; $dir; $dir = Split-Path $dir) {
        if (Test-Path (Join-Path $dir 'FosRest' 'src' 'FosRest.Generator.Cli')) { $root = Join-Path $dir 'FosRest'; break }
    }
}

if ($root -and $root -ne 'tool') {
    $cli = Join-Path $root 'src' 'FosRest.Generator.Cli' 'FosRest.Generator.Cli.csproj'
    if (-not (Test-Path $cli)) { throw "No fosrest tool at '$cli': FOSREST_ROOT names a FosRest checkout, or 'tool' for the pinned version." }
    & dotnet run --project $cli -c Release -- @args
}
else {
    Push-Location $PSScriptRoot
    try {
        $restore = & dotnet tool restore 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "dotnet tool restore failed - is the fosrest version .config/dotnet-tools.json pins on a NuGet feed this machine knows?`n$($restore -join "`n")"
        }
        & dotnet tool run fosrest @args
    }
    finally { Pop-Location }
}
exit $LASTEXITCODE
