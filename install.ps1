<#
.SYNOPSIS
    Installs this repo's PowerShell profile to the Windows PowerShell profile path.

.DESCRIPTION
    The repo is the single source of truth:
        commands.ps1                                custom functions
        profile\Microsoft.PowerShell_profile.ps1    profile template

    This script renders the template (replacing __REPO_ROOT__ with the real repo
    path) and writes the result to the Windows PowerShell profile:
        <Documents>\WindowsPowerShell\Microsoft.PowerShell_profile.ps1

    Re-run after editing files in the repo. With -Check, nothing is written and
    the exit code is 1 if the installed profile is stale.

.EXAMPLE
    powershell -ExecutionPolicy RemoteSigned -File .\install.ps1

.EXAMPLE
    .\install.ps1 -Check
#>
[CmdletBinding()]
param(
    [switch]$Check
)

$ErrorActionPreference = 'Stop'

$repoRoot     = $PSScriptRoot
$templatePath = Join-Path $repoRoot 'profile\Microsoft.PowerShell_profile.ps1'
$commandsPath = Join-Path $repoRoot 'commands.ps1'

if (-not (Test-Path -LiteralPath $templatePath)) {
    throw "Profile template not found: $templatePath"
}
if (-not (Test-Path -LiteralPath $commandsPath)) {
    throw "commands.ps1 not found: $commandsPath"
}

$documents  = [Environment]::GetFolderPath('MyDocuments')
$profileDir = Join-Path $documents 'WindowsPowerShell'
$destPath   = Join-Path $profileDir 'Microsoft.PowerShell_profile.ps1'

$rendered = (Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8).
    Replace('__REPO_ROOT__', $repoRoot.Replace("'", "''"))

$current = if (Test-Path -LiteralPath $destPath) {
    Get-Content -LiteralPath $destPath -Raw
} else {
    $null
}

if ($null -ne $current -and $current.TrimEnd() -eq $rendered.TrimEnd()) {
    Write-Host "Profile is up to date: $destPath"
    exit 0
}

if ($Check) {
    Write-Warning "Installed profile is out of date: $destPath"
    Write-Host 'Run install.ps1 to update it (or delete the installed profile if it is intentional).'
    exit 1
}

if (-not (Test-Path -LiteralPath $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir | Out-Null
}

Set-Content -LiteralPath $destPath -Value $rendered -Encoding UTF8
Write-Host "Installed profile: $destPath"
