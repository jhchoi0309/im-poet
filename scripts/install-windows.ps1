#requires -Version 5.1
<#
.SYNOPSIS
Install im-poet in a local agent's skill directory from this extracted checkout.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('codex', 'claude', 'gemini')]
    [string] $HostName,
    [ValidateSet('User', 'Project')]
    [string] $Scope = 'User',
    [string] $ProjectRoot
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Get-PlainAttributes([string] $Path) {
    try { $attributes = [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { return $null }
    catch [IO.DirectoryNotFoundException] { return $null }
    if ($attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Refusing a link or junction: $Path"
    }
    return $attributes
}

function Assert-PlainAncestors([string] $Path) {
    if ($Path) {
        Assert-PlainAncestors ([IO.Path]::GetDirectoryName($Path))
        $null = Get-PlainAttributes $Path
    }
}

function Add-FileHashes([hashtable] $Files, [string] $Root, [string] $Path) {
    $attrs = Get-PlainAttributes $Path
    if ($null -eq $attrs) { throw "Missing package entry: $Path" }
    if ($attrs -band [IO.FileAttributes]::Directory) {
        foreach ($child in [IO.Directory]::EnumerateFileSystemEntries($Path)) {
            Add-FileHashes $Files $Root $child
        }
    } else {
        $name = $Path.Substring($Root.Length + 1).Replace('\', '/')
        $Files.Add($name, (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash)
    }
}

function Test-SameFiles([hashtable] $Left, [hashtable] $Right) {
    if ($Left.Count -ne $Right.Count) { return $false }
    foreach ($name in $Left.Keys) {
        if ($Left[$name] -ne $Right[$name]) { return $false }
    }
    return $true
}

function Assert-SkillIdentity([string] $Path) {
    $lines = [IO.File]::ReadAllLines((Join-Path $Path 'SKILL.md'))
    if ($lines.Length -lt 2 -or $lines[0] -cne '---' -or $lines[1] -cne 'name: im-poet') {
        throw "Unexpected skill identity: $Path"
    }
}

$source = [IO.Path]::GetDirectoryName($PSScriptRoot)
Assert-PlainAncestors $PSScriptRoot
$package = @{}
foreach ($entry in 'SKILL.md', 'agents', 'references', 'scripts/count_text.py',
                  'scripts/check_output.py', 'scripts/review_rewrite.py') {
    Add-FileHashes $package $source ([IO.Path]::GetFullPath((Join-Path $source $entry)))
}
Assert-SkillIdentity $source
$manifestPath = Join-Path $source 'VERSION.json'
$null = Get-PlainAttributes $manifestPath
$manifest = [IO.File]::ReadAllText($manifestPath) | ConvertFrom-Json
if ($manifest.name -cne 'im-poet' -or $manifest.schema_version -ne 1 -or !$manifest.version) {
    throw 'Unexpected version manifest'
}
$expected = @{}
foreach ($property in $manifest.sha256.PSObject.Properties) {
    $expected.Add($property.Name, $property.Value)
}
if (!(Test-SameFiles $package $expected)) { throw 'Source files differ from VERSION.json' }
foreach ($entry in 'LICENSE', 'VERSION.json') {
    Add-FileHashes $package $source (Join-Path $source $entry)
}

if ($Scope -eq 'Project') {
    if (!$ProjectRoot) { $ProjectRoot = '.' }
    $base = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ProjectRoot)
    if (![IO.Directory]::Exists($base)) { throw "Project directory does not exist: $base" }
} else {
    if ($ProjectRoot) { throw '-ProjectRoot requires -Scope Project' }
    $base = $HOME
    if ($HostName -eq 'gemini' -and $env:GEMINI_CLI_HOME) {
        $base = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($env:GEMINI_CLI_HOME)
    }
}
$configName = @{ codex = '.agents'; claude = '.claude'; gemini = '.gemini' }[$HostName]
$config = Join-Path $base $configName
if ($Scope -eq 'User' -and $HostName -eq 'claude' -and $env:CLAUDE_CONFIG_DIR) {
    $config = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($env:CLAUDE_CONFIG_DIR)
}
if ($HostName -eq 'gemini') {
    $aliasConfig = Join-Path $base '.agents'
    $shared = Join-Path $aliasConfig 'skills/im-poet'
    Assert-PlainAncestors $shared
    if ($null -ne (Get-PlainAttributes $shared)) { $config = $aliasConfig }
}
$skills = Join-Path $config 'skills'
$target = Join-Path $skills 'im-poet'
Assert-PlainAncestors $target
if ($source -eq $target -or $source.StartsWith($target + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw "Extract the source outside the existing skill: $target"
}

# Serialize installers for this target. No lock file is left after process exit.
$algorithm = [Security.Cryptography.SHA256]::Create()
try { $key = [BitConverter]::ToString($algorithm.ComputeHash([Text.Encoding]::UTF8.GetBytes($target.ToUpperInvariant()))) }
finally { $algorithm.Dispose() }
$mutex = [Threading.Mutex]::new($false, "Local\im-poet-$key")
$locked = $false
$stage = $null
try {
    try { $locked = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $locked = $true }
    if (!$locked) { throw "Another installer is using $target" }
    $old = @{}
    $updating = $null -ne (Get-PlainAttributes $target)
    if ($updating) {
        if (![IO.Directory]::Exists($target)) { throw "Destination is not a directory: $target" }
        Add-FileHashes $old $target $target
        Assert-SkillIdentity $target
        if (Test-SameFiles $old $package) {
            Write-Output "Already current: im-poet $($manifest.version) ($HostName) at $target"
            return
        }
    }
    $null = [IO.Directory]::CreateDirectory($skills)
    $suffix = [IO.Path]::GetRandomFileName()
    # Keep staging outside discovery and shorter than "skills\im-poet" for PS 5.1.
    $candidate = Join-Path $config $suffix
    if ($null -ne (Get-PlainAttributes $candidate)) { throw "Staging path already exists: $candidate" }
    $null = [IO.Directory]::CreateDirectory($candidate)
    $stage = $candidate
    foreach ($relative in $package.Keys) {
        $from = Join-Path $source $relative
        $to = Join-Path $stage $relative
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
        [IO.File]::Copy($from, $to)
    }
    $staged = @{}
    Add-FileHashes $staged $stage $stage
    if (!(Test-SameFiles $staged $package)) { throw 'Staged files differ from the source' }
    if ($updating) {
        $current = @{}
        Add-FileHashes $current $target $target
        if (!(Test-SameFiles $current $old)) { throw "Destination changed during installation: $target" }
        $backup = Join-Path $config ".im-poet-backup-$suffix"
        [IO.Directory]::Move($target, $backup)
        try { [IO.Directory]::Move($stage, $target) }
        catch {
            try { [IO.Directory]::Move($backup, $target) }
            catch { throw "Could not restore the previous installation. Its files remain at $backup" }
            throw
        }
        Write-Output "Backup: $backup"
    } else {
        [IO.Directory]::Move($stage, $target)
    }
    Write-Output "Installed: im-poet $($manifest.version) ($HostName) at $target"
} finally {
    try {
        if ($stage -and [IO.Directory]::Exists($stage)) {
            Assert-PlainAncestors $stage
            if ([IO.Path]::GetDirectoryName($stage) -ne $config -or
                [IO.Path]::GetFileName($stage) -cne $suffix) {
                throw "Unexpected staging directory: $stage"
            }
            $null = Add-FileHashes @{} $stage $stage
            Remove-Item -LiteralPath $stage -Recurse -Force
        }
    } finally {
        if ($locked) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
}
