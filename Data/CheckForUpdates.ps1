$ErrorActionPreference = 'Stop'

function Confirm-LaunchUpdate {
    param([string]$Root)
    $base = $null
    foreach ($relative in @('.ultimate-plus-update/revision','installer/revision.txt')) {
        $path = Join-Path $Root $relative
        if ([IO.File]::Exists($path)) {
            $candidate = [IO.File]::ReadAllText($path).Trim()
            if ($candidate -match '^[0-9a-f]{40}$') {$base=$candidate; break}
        }
    }
    if (!$base) {$base='5be58f222e09e06f1b4999541f2fb0aeec7c81e6'}
    Write-Host 'Checking Ultimate+ for updates...'
    try {
        $head = ((& curl.exe -fsSL --connect-timeout 3 --max-time 8 "https://raw.githubusercontent.com/KingBobVideos/ultimate-plus/update-index/latest.txt?check=$([DateTime]::UtcNow.Ticks)" 2>$null) -join '').Trim()
    } catch {
        Write-Host 'Update check unavailable. Continuing with your installed version.'
        return 0
    }
    if ($LASTEXITCODE -ne 0 -or $head -notmatch '^[0-9a-f]{40}$') {
        Write-Host 'Update check unavailable. Continuing with your installed version.'
        return 0
    }
    if ($head -eq $base) {return 0}
    Add-Type -AssemblyName System.Windows.Forms
    $answer = [Windows.Forms.MessageBox]::Show("An Ultimate+ update is available. Update before playing?`n`nYes: update, then play.`nNo: play your installed version.`nCancel: close.",'Ultimate+ update','YesNoCancel','Question')
    if ($answer -eq 'Cancel') {return 1}
    if ($answer -ne 'Yes') {return 0}
    # Run in a separate process so updating the launcher itself is safe.
    $updater = Join-Path $Root 'Data/Update.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $updater | Out-Host
    if ($LASTEXITCODE -ne 0) {
        [void][Windows.Forms.MessageBox]::Show('The update did not finish. Run Update Ultimate+ again before playing.','Ultimate+ update')
        return 1
    }
    return 0
}

if ($MyInvocation.InvocationName -ne '.') {
    try {exit (Confirm-LaunchUpdate (Split-Path $PSScriptRoot))}
    catch {
        Write-Host "Could not complete the update check: $($_.Exception.Message)"
        exit 1
    }
}