# Builds the installer: publishes the app, then packages it with Inno Setup.
# Needs the .NET 10 SDK and Inno Setup 6 (https://jrsoftware.org/isinfo.php).
param([string]$Version = "0.1.2")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$publish = Join-Path $root "publish"

if (Test-Path $publish) { Remove-Item $publish -Recurse -Force }

# Self-contained single exe with the .NET Desktop Runtime bundled (no separate runtime install needed).
dotnet publish (Join-Path $root "src\RazerHelper\RazerHelper.csproj") `
    -c Release -r win-x64 --self-contained true `
    -p:Version=$Version `
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:DebugType=None -p:DebugSymbols=false `
    -o $publish
if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed" }

$iscc = @(
    "$env:ProgramFiles(x86)\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw "Inno Setup 6 was not found. Install it from https://jrsoftware.org/isinfo.php" }

& $iscc "/DAppVersion=$Version" (Join-Path $PSScriptRoot "RazerHelper.iss")
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed" }

Write-Host "Installer: $(Join-Path $root "dist\RazerHelper-Setup-$Version.exe")"
