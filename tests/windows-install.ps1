#requires -Version 5.1
# Run on Windows with either Windows PowerShell 5.1 or PowerShell 7.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = Split-Path $PSScriptRoot
$installer = Join-Path $repo 'scripts/install-windows.ps1'
$manifest = Get-Content -LiteralPath (Join-Path $repo 'VERSION.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$temporary = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
$root = Join-Path $temporary ('imw-' + [guid]::NewGuid().ToString('N').Substring(0, 10))
$null = [IO.Directory]::CreateDirectory($root)

function Assert-Installed([string] $Path) {
    $hashes = @{}
    foreach ($entry in $manifest.sha256.PSObject.Properties) { $hashes[$entry.Name] = $entry.Value }
    foreach ($name in 'VERSION.json', 'LICENSE') {
        $hashes[$name] = (Get-FileHash -LiteralPath (Join-Path $repo $name)).Hash
    }
    if (@(Get-ChildItem -LiteralPath $Path -File -Force -Recurse).Count -ne $hashes.Count) {
        throw "Unexpected installed file count at $Path"
    }
    foreach ($name in $hashes.Keys) {
        if ((Get-FileHash -LiteralPath (Join-Path $Path $name)).Hash -ne $hashes[$name]) {
            throw "Different bytes in $Path/$name"
        }
    }
}

function Assert-Rejected([string] $Expected, [scriptblock] $Action) {
    try { & $Action } catch {
        if ($_.Exception.Message -notlike "*$Expected*") { throw }
        return
    }
    throw 'Installation succeeded when it should have stopped'
}

$savedPath = $env:PATH
$savedProfile = $env:USERPROFILE
try {
    # Keep the installer independent of developer tools available on the runner.
    $env:PATH = "$PSHOME;$env:SystemRoot\System32"
    $folders = @{ codex = '.agents'; claude = '.claude'; gemini = '.gemini' }
    foreach ($agent in $folders.Keys) {
        # Construct a Unicode path without requiring a BOM in a PS 5.1 source file.
        $project = Join-Path $root ("$agent " + [char]0xD55C + [char]0xAE00)
        $null = [IO.Directory]::CreateDirectory($project)
        $config = Join-Path $project $folders[$agent]
        $target = Join-Path $config 'skills/im-poet'
        $options = @{ HostName = $agent; Scope = 'Project'; ProjectRoot = $project }
        & $installer @options
        Assert-Installed $target
        & $installer @options
        if (@(Get-ChildItem -LiteralPath $config -Force -Filter '.im-poet-backup-*').Count) {
            throw "Identical $agent installation created a backup"
        }
        if ($agent -eq 'codex') {
            [IO.File]::WriteAllText((Join-Path $target 'user-note.txt'), 'keep')
            # Gemini gives an existing shared installation priority in this project.
            & $installer -HostName gemini -Scope Project -ProjectRoot $project
            Assert-Installed $target
            $backups = @(Get-ChildItem -LiteralPath $config -Force -Directory -Filter '.im-poet-backup-*')
            if ($backups.Count -ne 1 -or [IO.File]::ReadAllText((Join-Path $backups[0].FullName 'user-note.txt')) -ne 'keep') {
                throw 'Existing user content was not preserved in a single backup'
            }
            if (Test-Path -LiteralPath (Join-Path $project '.gemini/skills/im-poet')) { throw 'Duplicate Gemini installation' }
        }
    }

    # The user's real profile must never be a test destination. Verify the child
    # host's effective home before running the same documented user-scope command.
    $env:USERPROFILE = Join-Path $root 'user profile'
    $null = [IO.Directory]::CreateDirectory($env:USERPROFILE)
    $shell = (Get-Process -Id $PID).Path
    $effective = & $shell -NoProfile -NonInteractive -Command '$HOME'
    if ($LASTEXITCODE -ne 0 -or $effective -ne $env:USERPROFILE) { throw 'Could not isolate the child profile' }
    & $shell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer -HostName codex
    if ($LASTEXITCODE -ne 0) { throw 'User-scope installation failed' }
    Assert-Installed (Join-Path $env:USERPROFILE '.agents/skills/im-poet')

    $foreign = Join-Path $root '.agents/skills/im-poet'
    $null = [IO.Directory]::CreateDirectory($foreign)
    $foreignSkill = Join-Path $foreign 'SKILL.md'
    [IO.File]::WriteAllText($foreignSkill, "---`nname: unrelated`n---`n")
    $before = (Get-FileHash -LiteralPath $foreignSkill).Hash
    Assert-Rejected 'skill identity' { & $installer -HostName codex -Scope Project -ProjectRoot $root }
    if ((Get-FileHash -LiteralPath $foreignSkill).Hash -ne $before) { throw 'Unrelated skill was changed' }

    # Copy only the files that would be read by this entry point.
    $copy = Join-Path $root 'source'
    $null = [IO.Directory]::CreateDirectory($copy)
    foreach ($name in 'SKILL.md', 'LICENSE', 'VERSION.json', 'agents', 'references', 'scripts') {
        Copy-Item -LiteralPath (Join-Path $repo $name) -Destination $copy -Recurse
    }
    [IO.File]::AppendAllText((Join-Path $copy 'references/craft.md'), 'changed')
    Assert-Rejected 'VERSION.json' { & (Join-Path $copy 'scripts/install-windows.ps1') -HostName claude -Scope Project -ProjectRoot $root }
    if (Test-Path -LiteralPath (Join-Path $root '.claude')) { throw 'Invalid source created a destination' }
    Write-Output "Windows PowerShell installer checks passed on $($PSVersionTable.PSVersion)"
} finally {
    $env:PATH = $savedPath
    $env:USERPROFILE = $savedProfile
    $resolved = (Resolve-Path -LiteralPath $root).ProviderPath
    if ([IO.Path]::GetDirectoryName($resolved) -ne $temporary -or [IO.Path]::GetFileName($resolved) -notmatch '^imw-[0-9a-f]{10}$') {
        throw "Unexpected temporary test directory: $resolved"
    }
    Remove-Item -LiteralPath $resolved -Force -Recurse
}
