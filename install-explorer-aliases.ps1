<#
.SYNOPSIS
    Installs this repo's File Explorer address bar aliases for the current user.

.DESCRIPTION
    On first install, explorer-aliases.json.example is copied to the ignored
    explorer-aliases.json for local customization. Existing config is preserved.

    explorer-aliases.json maps short names to executable paths. The file is read
    on each install or check; it is not needed when launching an installed alias.
    Environment variables are expanded, and relative paths use the config folder.

    Entries are registered under HKCU's App Paths, without changing PATH or
    requiring administrator privileges. Existing entries owned by other tools
    are never overwritten. Re-running the script updates changed aliases and
    removes previously managed aliases that are no longer in the config.

    With -Check, nothing is written and the exit code is 1 if aliases are stale.
    With -Remove, all entries managed by this script are deleted, including
    aliases removed from the config. Removal does not require the config file.

.EXAMPLE
    powershell.exe -ExecutionPolicy RemoteSigned -File .\install-explorer-aliases.ps1

.EXAMPLE
    .\install-explorer-aliases.ps1 -Check

.EXAMPLE
    .\install-explorer-aliases.ps1 -Remove

.EXAMPLE
    .\install-explorer-aliases.ps1 -ConfigPath .\my-aliases.json
#>
[CmdletBinding(DefaultParameterSetName = 'Install')]
param(
    [Parameter(ParameterSetName = 'Check')]
    [switch]$Check,

    [Parameter(ParameterSetName = 'Remove')]
    [switch]$Remove,

    [string]$ConfigPath
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($ConfigPath)) {
    $ConfigPath = Join-Path $PSScriptRoot 'explorer-aliases.json'
}

$appPathsRoot = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths'
$ownerName    = 'CmdLinesOwner'
$ownerValue   = 'cmd_lines/explorer-aliases'
$managed     = @{}

if (Test-Path -LiteralPath $appPathsRoot) {
    foreach ($key in Get-ChildItem -LiteralPath $appPathsRoot) {
        $values = Get-ItemProperty -LiteralPath $key.PSPath
        if ($values.$ownerName -eq $ownerValue) {
            $managed[$key.PSChildName] = [pscustomobject]@{
                Path   = $key.PSPath
                Target = $values.'(default)'
            }
        }
    }
}

if ($Remove) {
    foreach ($name in ($managed.Keys | Sort-Object)) {
        Remove-Item -LiteralPath $managed[$name].Path -Recurse -Force
        Write-Host "Removed Explorer alias: $name"
    }
    Write-Host 'All managed Explorer aliases have been removed.'
    return
}

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    if ($Check) {
        Write-Warning "Local alias config is missing: $ConfigPath"
        Write-Host 'Run install-explorer-aliases.ps1 to initialize it from the .example file.'
        exit 1
    }
    $examplePath = "$ConfigPath.example"
    if (-not (Test-Path -LiteralPath $examplePath)) {
        throw "Alias config example not found: $examplePath"
    }
    Copy-Item -LiteralPath $examplePath -Destination $ConfigPath
    Write-Host "Initialized local alias config: $ConfigPath"
}

$configFile = (Resolve-Path -LiteralPath $ConfigPath).ProviderPath
$configDir  = Split-Path -Parent $configFile
$config     = Get-Content -LiteralPath $configFile -Raw -Encoding UTF8 | ConvertFrom-Json

if ($config -isnot [pscustomobject]) {
    throw 'Alias config must be a JSON object mapping short names to executable paths.'
}

$desired = @{}
foreach ($entry in $config.PSObject.Properties) {
    if ($entry.Name -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]*$') {
        throw "Invalid alias '$($entry.Name)': use letters, digits, underscores or hyphens, without .exe."
    }
    if ($entry.Value -isnot [string] -or [string]::IsNullOrWhiteSpace($entry.Value)) {
        throw "Alias '$($entry.Name)' must contain an executable path."
    }

    $target = [Environment]::ExpandEnvironmentVariables($entry.Value)
    if (-not [IO.Path]::IsPathRooted($target)) {
        $target = Join-Path $configDir $target
    }
    if ([IO.Path]::GetExtension($target) -ine '.exe') {
        throw "Alias '$($entry.Name)' must point to an .exe file, without command-line arguments."
    }
    $targetFile = Get-Item -LiteralPath $target
    if ($targetFile.PSIsContainer) {
        throw "Alias '$($entry.Name)' points to a directory: $target"
    }
    $desired["$($entry.Name).exe"] = $targetFile.FullName
}

$conflicts = @()
$changed   = @()
foreach ($name in ($desired.Keys | Sort-Object)) {
    if ($managed.ContainsKey($name)) {
        if ($managed[$name].Target -ne $desired[$name]) {
            $changed += $name
        }
    } elseif (Test-Path -LiteralPath (Join-Path $appPathsRoot $name)) {
        $conflicts += $name
    } else {
        $changed += $name
    }
}
$stale = @($managed.Keys | Where-Object { -not $desired.ContainsKey($_) } | Sort-Object)

if ($Check) {
    foreach ($name in $conflicts) {
        Write-Warning "Explorer alias belongs to another tool or was created manually: $name"
    }
    foreach ($name in $changed) {
        Write-Warning "Explorer alias is missing or out of date: $name"
    }
    foreach ($name in $stale) {
        Write-Warning "Explorer alias is no longer configured: $name"
    }
    if ($conflicts.Count -gt 0 -or $changed.Count -gt 0 -or $stale.Count -gt 0) {
        Write-Host 'Run install-explorer-aliases.ps1 to update the installed aliases.'
        exit 1
    }
    Write-Host "Explorer aliases are up to date: $configFile"
    return
}

if ($conflicts.Count -gt 0) {
    throw "Existing App Paths entries are not managed by this script: $($conflicts -join ', '). Choose different aliases."
}

foreach ($name in $changed) {
    $aliasPath = Join-Path $appPathsRoot $name
    if (-not (Test-Path -LiteralPath $aliasPath)) {
        New-Item -Path $aliasPath -Force | Out-Null
    }
    Set-Item -LiteralPath $aliasPath -Value $desired[$name]
    New-ItemProperty -LiteralPath $aliasPath -Name $ownerName -Value $ownerValue -PropertyType String -Force | Out-Null
    Write-Host "Installed Explorer alias: $name -> $($desired[$name])"
}

foreach ($name in $stale) {
    Remove-Item -LiteralPath $managed[$name].Path -Recurse -Force
    Write-Host "Removed stale Explorer alias: $name"
}

Write-Host "Explorer aliases are up to date: $configFile"
