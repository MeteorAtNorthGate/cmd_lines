# Template rendered by install.ps1 in the repo root.
# This file is the tracked source; the copy at $PROFILE is generated - do not edit it.
#
# The path below points at the repo and is substituted at install time.

if (-not (Test-Path -LiteralPath '__REPO_ROOT__\commands.ps1')) {
    Copy-Item -LiteralPath '__REPO_ROOT__\commands.ps1.example' -Destination '__REPO_ROOT__\commands.ps1' -ErrorAction Stop
}

. '__REPO_ROOT__\commands.ps1'
