#Requires -Version 7.0
<#
.SYNOPSIS
    Checks for VS Code and Git availability, installs them via winget if missing,
    and configures Git global user settings.

.DESCRIPTION
    This script performs the following:
    1. Checks whether VS Code and Git are available on the system.
    2. If either is missing, installs it in user context using winget.
    3. Prompts the user for their Git username and display name.
    4. Sets these as git global config (user.name and user.email).

.NOTES
    Requires PowerShell 7+ and winget (App Installer) to be available.
    Installs are scoped to the current user (no admin required).
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- Helper functions ---

function Test-CommandAvailable {
    param([string]$Command)
    $null -ne (Get-Command $Command -ErrorAction SilentlyContinue)
}

function Install-WithWinget {
    param(
        [string]$PackageId,
        [string]$DisplayName
    )

    if (-not (Test-CommandAvailable 'winget')) {
        Write-Error "winget is not available. Please install App Installer from the Microsoft Store."
        return $false
    }

    Write-Host "Installing $DisplayName ($PackageId) via winget..." -ForegroundColor Yellow
    winget install --id $PackageId --scope user --accept-source-agreements --accept-package-agreements

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "winget exited with code $LASTEXITCODE for $DisplayName. It may already be installed or require a restart."
    }
    else {
        Write-Host "$DisplayName installed successfully." -ForegroundColor Green
    }

    return $true
}

function Refresh-Path {
    # Reload PATH from the registry so newly installed tools are discoverable
    $machinePath = [System.Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath    = [System.Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path    = "$machinePath;$userPath"
}

# --- Main script ---

Write-Host "`n=== Developer Tools Setup ===" -ForegroundColor Cyan
Write-Host ""

# -- Check and install VS Code --
$codeCmd = 'code'
if (Test-CommandAvailable $codeCmd) {
    $codeVersion = & $codeCmd --version | Select-Object -First 1
    Write-Host "[OK] VS Code is already installed (v$codeVersion)" -ForegroundColor Green
}
else {
    Write-Host "[MISSING] VS Code not found in PATH." -ForegroundColor Red
    Install-WithWinget -PackageId 'Microsoft.VisualStudioCode' -DisplayName 'Visual Studio Code'
    Refresh-Path

    if (Test-CommandAvailable $codeCmd) {
        $codeVersion = & $codeCmd --version | Select-Object -First 1
        Write-Host "[OK] VS Code is now available (v$codeVersion)" -ForegroundColor Green
    }
    else {
        Write-Warning "VS Code was installed but 'code' is not yet in PATH. You may need to restart your terminal."
    }
}

Write-Host ""

# -- Check and install Git --
$gitCmd = 'git'
if (Test-CommandAvailable $gitCmd) {
    $gitVersion = & $gitCmd --version
    Write-Host "[OK] Git is already installed ($gitVersion)" -ForegroundColor Green
}
else {
    Write-Host "[MISSING] Git not found in PATH." -ForegroundColor Red
    Install-WithWinget -PackageId 'Git.Git' -DisplayName 'Git'
    Refresh-Path

    if (Test-CommandAvailable $gitCmd) {
        $gitVersion = & $gitCmd --version
        Write-Host "[OK] Git is now available ($gitVersion)" -ForegroundColor Green
    }
    else {
        Write-Warning "Git was installed but is not yet in PATH. You may need to restart your terminal."
    }
}

Write-Host ""

# -- Configure Git global settings --
if (-not (Test-CommandAvailable $gitCmd)) {
    Write-Error "Git is not available. Cannot configure global settings. Please restart your terminal and run this script again."
    exit 1
}

Write-Host "--- Git Global Configuration ---" -ForegroundColor Cyan
Write-Host ""

$currentName  = & $gitCmd config --global --default '' --get user.name
$currentEmail = & $gitCmd config --global --default '' --get user.email

# Only prompt for values that are not yet configured
if ([string]::IsNullOrWhiteSpace($currentName)) {
    do {
        $displayName = Read-Host "Enter your display name for Git commits (e.g. 'James Smith')"
        $displayName = $displayName.Trim()
    } while ([string]::IsNullOrWhiteSpace($displayName))

    & $gitCmd config --global user.name $displayName
    $currentName = $displayName
}

if ([string]::IsNullOrWhiteSpace($currentEmail)) {
    do {
        $userEmail = Read-Host "Enter your email address for Git commits (e.g. 'jsmith@example.com')"
        $userEmail = $userEmail.Trim()
    } while ([string]::IsNullOrWhiteSpace($userEmail))

    & $gitCmd config --global user.email $userEmail
    $currentEmail = $userEmail
}

Write-Host "  user.name  = $currentName" -ForegroundColor Green
Write-Host "  user.email = $currentEmail" -ForegroundColor Green

Write-Host ""
Write-Host "=== Setup complete ===" -ForegroundColor Cyan
Write-Host ""
