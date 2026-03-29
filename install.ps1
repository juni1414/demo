# Claude Code Installer for Windows
# Usage: irm https://claude.ai/install.ps1 | iex

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- Helpers -----------------------------------------------------------------

function Write-Status  { param([string]$Msg) Write-Host "  $Msg" -ForegroundColor Cyan }
function Write-Success { param([string]$Msg) Write-Host "  $Msg" -ForegroundColor Green }
function Write-Warn    { param([string]$Msg) Write-Host "  $Msg" -ForegroundColor Yellow }
function Write-Fail    { param([string]$Msg) Write-Host "  $Msg" -ForegroundColor Red }

function Exit-WithError {
    param([string]$Msg)
    Write-Fail $Msg
    exit 1
}

# --- Banner ------------------------------------------------------------------

Write-Host ""
Write-Host "  Claude Code Installer" -ForegroundColor White
Write-Host "  ─────────────────────────────────────────" -ForegroundColor DarkGray
Write-Host ""

# --- OS check ----------------------------------------------------------------

if (-not $IsWindows -and $env:OS -ne 'Windows_NT') {
    Exit-WithError "This script is for Windows only. For macOS/Linux use: npm install -g @anthropic-ai/claude-code"
}

# --- Node.js -----------------------------------------------------------------

Write-Status "Checking for Node.js..."

$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if (-not $nodeCmd) {
    Write-Warn "Node.js not found."
    Write-Host ""
    Write-Host "  Node.js 18 or later is required. Install it from:" -ForegroundColor White
    Write-Host "    https://nodejs.org/en/download" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Or install via winget:" -ForegroundColor White
    Write-Host "    winget install OpenJS.NodeJS.LTS" -ForegroundColor Cyan
    Write-Host ""
    Exit-WithError "Please install Node.js and re-run this script."
}

$nodeVersionStr = (& node --version 2>&1).ToString().TrimStart('v')
$nodeMajor = [int]($nodeVersionStr.Split('.')[0])
if ($nodeMajor -lt 18) {
    Exit-WithError "Node.js 18 or later is required (found v$nodeVersionStr). Please upgrade: https://nodejs.org"
}
Write-Success "Node.js v$nodeVersionStr found."

# --- npm ---------------------------------------------------------------------

Write-Status "Checking for npm..."

$npmCmd = Get-Command npm -ErrorAction SilentlyContinue
if (-not $npmCmd) {
    Exit-WithError "npm not found. It should ship with Node.js. Please reinstall Node.js from https://nodejs.org"
}

$npmVersion = (& npm --version 2>&1).ToString().Trim()
Write-Success "npm v$npmVersion found."

# --- Install -----------------------------------------------------------------

Write-Host ""
Write-Status "Installing @anthropic-ai/claude-code..."
Write-Host ""

try {
    & npm install -g "@anthropic-ai/claude-code" 2>&1 | ForEach-Object { Write-Host "    $_" }
    if ($LASTEXITCODE -ne 0) {
        throw "npm exited with code $LASTEXITCODE"
    }
} catch {
    Write-Host ""
    Exit-WithError "Installation failed: $_"
}

# --- Verify ------------------------------------------------------------------

Write-Host ""
Write-Status "Verifying installation..."

$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
    Write-Warn "The 'claude' command was not found on PATH immediately after install."
    Write-Warn "You may need to restart your terminal or add npm's global bin to PATH."
    Write-Host ""
    Write-Host "  To find the npm global bin directory, run:" -ForegroundColor White
    Write-Host "    npm config get prefix" -ForegroundColor Cyan
    Write-Host "  Then add '<prefix>\bin' (or just '<prefix>') to your PATH." -ForegroundColor White
    Write-Host ""
} else {
    $claudeVersion = (& claude --version 2>&1).ToString().Trim()
    Write-Success "claude $claudeVersion installed at $($claudeCmd.Source)"
}

# --- Done --------------------------------------------------------------------

Write-Host ""
Write-Host "  ─────────────────────────────────────────" -ForegroundColor DarkGray
Write-Success "Installation complete!"
Write-Host ""
Write-Host "  Get started:" -ForegroundColor White
Write-Host "    claude          # start interactive session" -ForegroundColor Cyan
Write-Host "    claude --help   # see all commands" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Docs: https://docs.anthropic.com/claude-code" -ForegroundColor DarkGray
Write-Host ""
