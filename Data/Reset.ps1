$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ModSetup.ps1')

function Reset-EdenData {
    param([string]$Root)
    $Root = [IO.Path]::GetFullPath($Root).TrimEnd('\')
    $user = Join-Path $Root 'Data/Eden/user'
    $originalIni=Join-Path $user 'config/qt-config.ini'
    $disabled=''
    if([IO.File]::Exists($originalIni)){
        $disabled=[regex]::Match([IO.File]::ReadAllText($originalIni),'(?ms)^\[DisabledAddOns\]\r?\n.*?(?=^\[|\z)').Value
    }
    # Keep the shipped modpack and load patches; reset every other Eden user entry.
    $relativePaths = @()
    if (Test-Path -LiteralPath $user) {
        $relativePaths += @(Get-ChildItem -Force -LiteralPath $user | Where-Object {$_.Name -notin @('sdmc','load')} | ForEach-Object {$_.Name})
    }
    # These SD-card paths are runtime caches/logs, not shipped modpack resources.
    $relativePaths += @('sdmc/Nintendo','sdmc/ultimate/arcropolis/cache','sdmc/ultimate/arcropolis/logs','sdmc/ultimate/arcropolis/conflicts.json')
    $paths = foreach ($relative in $relativePaths) {
        $path = [IO.Path]::GetFullPath((Join-Path $user $relative))
        if (!$path.StartsWith($user+'\',[StringComparison]::OrdinalIgnoreCase)) {throw 'Invalid reset path.'}
        # Never move redirected folders or follow a custom external NAND.
        for ($ancestor=$path; $ancestor -and $ancestor -ne $Root; $ancestor=[IO.Path]::GetDirectoryName($ancestor)) {
            if ((Test-Path -LiteralPath $ancestor) -and ((Get-Item -Force -LiteralPath $ancestor).Attributes -band [IO.FileAttributes]::ReparsePoint)) {throw "Reset path is redirected: $ancestor"}
        }
        if (Test-Path -LiteralPath $path) {[pscustomobject]@{Relative=$relative;Path=$path}}
    }
    if (!@($paths).Count) {return $null}
    $backup = Join-Path $Root ('.ultimate-plus-reset-backups/'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    [void][IO.Directory]::CreateDirectory($backup)
    $moved = @()
    foreach ($item in $paths) {
        $destination = [IO.Path]::GetFullPath((Join-Path $backup $item.Relative))
        if (!$destination.StartsWith($backup+'\',[StringComparison]::OrdinalIgnoreCase)) {throw 'Invalid backup path.'}
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination))
        Move-Item -LiteralPath $item.Path -Destination $destination
        $moved += $item.Relative
        [IO.File]::WriteAllText((Join-Path $backup 'reset-manifest.json'),(ConvertTo-Json -InputObject $moved))
    }
    Set-UltimateModPaths -UserDir $user -DisabledAddOns $disabled
    return $backup
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $answer=[Windows.Forms.MessageBox]::Show("Reset this Ultimate+ copy's Eden?`n`nThis clears ALL user data in its bundled Eden: saves, profiles, settings, shaders/caches, remembered paths, keys, firmware and installed updates/DLC. Files are moved to a dated backup.`n`nThe modpack, mod enable/disable settings, its load patches and external game files are kept. Required mod-folder paths are rebuilt. You will need to provide keys and reinstall or locate game content afterward. Other Eden installations are untouched. External save folders are untouched.`n`nContinue?",'Reset Ultimate+ Eden','YesNo','Warning','Button2')
        if ($answer -ne 'Yes') {exit 0}
        $root=Split-Path $PSScriptRoot
        $eden=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'Eden'))+'\'
        foreach ($instance in Get-Process -Name 'eden','eden-cli' -ErrorAction SilentlyContinue) {
            if ($instance.Path -and $instance.Path.StartsWith($eden,[StringComparison]::OrdinalIgnoreCase)) {
                $instance.Kill()
                if (!$instance.WaitForExit(10000)) {throw 'Eden is still running. Close it and try again.'}
            }
        }
        $backup=Reset-EdenData $root
        $message=if ($backup) {"Eden reset. Your previous files are backed up here:`n$backup`n`nRun Play Ultimate+ to set it up again."} else {'No local saves or settings were found to reset.'}
        [void][Windows.Forms.MessageBox]::Show($message,'Ultimate+')
    } catch {
        [void][Windows.Forms.MessageBox]::Show("Reset stopped: $($_.Exception.Message)`nAny files already moved remain in .ultimate-plus-reset-backups inside this Ultimate+ folder.",'Ultimate+')
        exit 1
    }
}