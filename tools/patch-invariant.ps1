<#
.SYNOPSIS
    Patches lastfm-scrobbler.exe to disable InvariantGlobalization.

.DESCRIPTION
    The official self-contained build of lastfm-scrobbler v1.0.1 is published
    with System.Globalization.Invariant=true. WinForms then crashes when the
    keyboard input language changes (CultureNotFoundException, LCID 1033).

    This script flips the embedded runtimeconfig value to false while keeping
    the file size identical, so the single-file bundle stays valid.

.PARAMETER ExePath
    Path to lastfm-scrobbler.exe. Defaults to the per-user install location.

.PARAMETER BackupDir
    Directory for the backup copy. Defaults to a "backup" folder next to the exe.

.EXAMPLE
    .\patch-invariant.ps1

.EXAMPLE
    .\patch-invariant.ps1 -ExePath "C:\Downloads\lastfm-scrobbler.exe"
#>
[CmdletBinding()]
param(
    [string]$ExePath = "$env:LOCALAPPDATA\Programs\LastfmScrobbler\lastfm-scrobbler.exe",
    [string]$BackupDir = ""
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($BackupDir)) {
    $BackupDir = Join-Path (Split-Path -Parent $ExePath) 'backup'
}

if (-not (Test-Path -LiteralPath $ExePath)) {
    Write-Host "ERROR: file not found: $ExePath" -ForegroundColor Red
    exit 1
}

try {
    $stream = [System.IO.File]::Open(
        $ExePath,
        [System.IO.FileMode]::Open,
        [System.IO.FileAccess]::ReadWrite,
        [System.IO.FileShare]::None
    )
    $stream.Close()
} catch {
    Write-Host "ERROR: cannot open the file for writing: $ExePath" -ForegroundColor Red
    Write-Host "Close lastfm-scrobbler.exe (including the tray icon) and try again."
    exit 1
}

if (-not ('InvariantPatcher' -as [type])) {
    Add-Type -TypeDefinition @"
using System;

public static class InvariantPatcher
{
    public static int CountOccurrences(byte[] data, byte[] pattern)
    {
        int count = 0;
        for (int i = 0; i <= data.Length - pattern.Length; i++)
        {
            bool match = true;
            for (int j = 0; j < pattern.Length; j++)
            {
                if (data[i + j] != pattern[j]) { match = false; break; }
            }
            if (match) { count++; i += pattern.Length - 1; }
        }
        return count;
    }

    public static byte[] ReplaceExactlyOnce(byte[] data, byte[] oldPattern, byte[] newPattern)
    {
        if (oldPattern.Length != newPattern.Length)
            throw new ArgumentException("Pattern lengths must match.");

        int count = CountOccurrences(data, oldPattern);
        if (count != 1)
            throw new InvalidOperationException("Expected exactly one occurrence, found " + count + ".");

        byte[] result = (byte[])data.Clone();
        for (int i = 0; i <= result.Length - oldPattern.Length; i++)
        {
            bool match = true;
            for (int j = 0; j < oldPattern.Length; j++)
            {
                if (result[i + j] != oldPattern[j]) { match = false; break; }
            }
            if (match)
            {
                Array.Copy(newPattern, 0, result, i, newPattern.Length);
                return result;
            }
        }
        throw new InvalidOperationException("Pattern not found.");
    }
}
"@
}

$oldPattern = [System.Text.Encoding]::ASCII.GetBytes('"System.Globalization.Invariant": true')
$newPattern = [System.Text.Encoding]::ASCII.GetBytes('"System.Globalization.Invariant":false')

$data = [System.IO.File]::ReadAllBytes($ExePath)
$oldCount = [InvariantPatcher]::CountOccurrences($data, $oldPattern)
$newCount = [InvariantPatcher]::CountOccurrences($data, $newPattern)

Write-Host "File: $ExePath"
Write-Host "Size: $($data.Length) bytes"

if ($oldCount -eq 0 -and $newCount -eq 1) {
    Write-Host "Already patched: InvariantGlobalization is false. Nothing to do." -ForegroundColor Green
    exit 0
}

if ($oldCount -ne 1) {
    Write-Host "ERROR: expected exactly one invariant=true occurrence, found $oldCount." -ForegroundColor Red
    Write-Host "The app version may have changed; do not patch blindly."
    exit 1
}

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $BackupDir "lastfm-scrobbler.exe.before-patch-$stamp"
Copy-Item -LiteralPath $ExePath -Destination $backup -Force
Write-Host "Backup: $backup"

$patched = [InvariantPatcher]::ReplaceExactlyOnce($data, $oldPattern, $newPattern)
if ($patched.Length -ne $data.Length) {
    Write-Host "ERROR: patched file length differs; aborting." -ForegroundColor Red
    exit 1
}

$tmp = "$ExePath.patched"
[System.IO.File]::WriteAllBytes($tmp, $patched)
Move-Item -LiteralPath $tmp -Destination $ExePath -Force

$verify = [System.IO.File]::ReadAllBytes($ExePath)
$verifyOld = [InvariantPatcher]::CountOccurrences($verify, $oldPattern)
$verifyNew = [InvariantPatcher]::CountOccurrences($verify, $newPattern)
$hash = (Get-FileHash -LiteralPath $ExePath -Algorithm SHA256).Hash

Write-Host "Patched successfully." -ForegroundColor Green
Write-Host "Size: $($verify.Length) bytes (unchanged: $($verify.Length -eq $data.Length))"
Write-Host "invariant=true occurrences: $verifyOld"
Write-Host "invariant=false occurrences: $verifyNew"
Write-Host "SHA256: $hash"

if ($verifyOld -ne 0 -or $verifyNew -ne 1 -or $verify.Length -ne $data.Length) {
    Write-Host "ERROR: verification failed. Restore from backup: $backup" -ForegroundColor Red
    exit 1
}

exit 0
