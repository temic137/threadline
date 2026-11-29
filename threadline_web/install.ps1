# Installs Threadline and registers it with the coding agents on this computer.
#   powershell -ExecutionPolicy ByPass -c "irm <url of this file> | iex"
# Settings (optional environment variables):
#   THREADLINE_SOURCE      where to install from (a package name, git URL or folder)
#   THREADLINE_LITE=1      skip search by meaning (smaller install, words-only search)
#   THREADLINE_NO_SETUP=1  install only; do not register with agents
$ErrorActionPreference = "Stop"

$source = if ($env:THREADLINE_SOURCE) { $env:THREADLINE_SOURCE } else { "git+https://github.com/temic137/threadline" }
$extra = if ($env:THREADLINE_LITE -eq "1") { "" } else { "[meaning]" }
if ($source -match '^(git\+|http|[A-Za-z]:\\|\\\\|\.|/)') {
    $package = "threadline$extra @ $source"
} else {
    $package = "$source$extra"
}

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "Installing uv (a Python package installer from astral.sh)..."
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
    $env:Path = "$env:USERPROFILE\.local\bin;$env:Path"
}

Write-Host "Installing Threadline..."
uv tool install --force --python 3.13 $package
if ($LASTEXITCODE -ne 0) { throw "Threadline could not be installed (uv exited with $LASTEXITCODE)." }
# uv writes notes such as "already in PATH" to stderr, and Windows PowerShell turns redirected stderr
# into an error that would stop this script before setup.
$ErrorActionPreference = "Continue"
uv tool update-shell *> $null
$ErrorActionPreference = "Stop"
$bin = Join-Path (uv tool dir --bin) "threadline.exe"

if ($env:THREADLINE_NO_SETUP -ne "1") {
    Write-Host ""
    & $bin setup
}
Write-Host ""
Write-Host "Done. Open a project in any coding agent and ask: where did we stop?"
Write-Host "Open a new terminal to use the 'threadline' command."
