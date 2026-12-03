$ErrorActionPreference='Stop'
function Set-UltimateModPaths {
    param([string]$UserDir,[string]$DisabledAddOns='')
    $ini=Join-Path $UserDir 'config/qt-config.ini'
    $text=if([IO.File]::Exists($ini)){[IO.File]::ReadAllText($ini)}else{''}
    $pattern='(?ms)^\[Data(?:%20| )Storage\]\r?\n.*?(?=^\[|\z)'
    $section=[regex]::Match($text,$pattern)
    $body=if($section.Success){$section.Value}else{"[Data%20Storage]`r`n"}
    $values=[ordered]@{'sdmc_directory\default'='false';'sdmc_directory'=(Join-Path $UserDir 'sdmc').Replace('\','/');'load_directory\default'='false';'load_directory'=(Join-Path $UserDir 'load').Replace('\','/');'use_virtual_sd\default'='false';'use_virtual_sd'='true'}
    foreach($key in $values.Keys){
        $line='(?m)^'+[regex]::Escape($key)+'=.*\r?\n?'
        $body=[regex]::Replace($body,$line,'').TrimEnd()+"`r`n$key=$($values[$key])`r`n"
    }
    if($section.Success){$text=$text.Remove($section.Index,$section.Length).Insert($section.Index,$body+"`r`n")}
    else{$text=$text.TrimEnd()+"`r`n"+$body}
    if($DisabledAddOns){
        $pattern='(?ms)^\[DisabledAddOns\]\r?\n.*?(?=^\[|\z)'
        $old=[regex]::Match($text,$pattern)
        if($old.Success){$text=$text.Remove($old.Index,$old.Length)}
        $text=$text.TrimEnd()+"`r`n`r`n"+$DisabledAddOns.TrimEnd()+"`r`n"
    }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($ini))
    $tmp=$ini+'.mod-paths.tmp'
    [IO.File]::WriteAllText($tmp,$text,(New-Object Text.UTF8Encoding($false)))
    if([IO.File]::Exists($ini)){[IO.File]::Replace($tmp,$ini,$ini+'.mod-paths.previous')}else{[IO.File]::Move($tmp,$ini)}
}