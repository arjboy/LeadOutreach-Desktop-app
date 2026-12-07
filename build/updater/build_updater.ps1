<#
Builds build\updater\LeadOutreach-Engine-Update.exe on Windows with MinGW-w64.
  winget install BrechtSanders.WinLibs.POSIX.UCRT     (one time; opens no UI with --silent)
  powershell -File build\updater\build_updater.ps1
The payload (bridge.js, helpers.js, wa_version.json) is embedded from leadgen\wa_engine as checked out, so keep the
working tree at LF (see .gitattributes) or the exe will carry different bytes than patch_installed_engine.ps1.
#>
$ErrorActionPreference = "Stop"
$here = $PSScriptRoot
$py = Join-Path $here "..\..\venv\Scripts\python.exe"
$gcc = Get-Command x86_64-w64-mingw32-gcc -ErrorAction SilentlyContinue
if (-not $gcc) {
  $pk = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -ErrorAction SilentlyContinue | Where-Object Name -match "WinLibs" | Select-Object -First 1
  if ($pk) { $env:Path = "$($pk.FullName)\mingw64\bin;$env:Path"; $gcc = Get-Command x86_64-w64-mingw32-gcc -ErrorAction SilentlyContinue }
}
if (-not $gcc) { throw "MinGW-w64 not found. Install it: winget install BrechtSanders.WinLibs.POSIX.UCRT" }
Set-Location $here
& $py gen_payload.py
windres version.rc -O coff -o version.o
if ($LASTEXITCODE) { throw "windres failed" }
x86_64-w64-mingw32-gcc -O2 -Wall -Wextra -municode -static -s updater.c version.o -o LeadOutreach-Engine-Update.exe -lshell32 -lole32 -luuid
if ($LASTEXITCODE) { throw "gcc failed" }
"{0}  {1} bytes" -f (Get-FileHash LeadOutreach-Engine-Update.exe).Hash, (Get-Item LeadOutreach-Engine-Update.exe).Length
