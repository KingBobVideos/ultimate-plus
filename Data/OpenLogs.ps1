$ErrorActionPreference='Stop'
function Get-UltimateLogLocation {
    param([string]$Root)
    $folder=Join-Path $Root 'Data/Eden/user/log'
    if(![IO.Directory]::Exists($folder)){return $null}
    $log=Join-Path $folder 'eden_log.txt'
    if([IO.File]::Exists($log)){return [pscustomobject]@{Folder=$folder;File=$log}}
    return [pscustomobject]@{Folder=$folder;File=$null}
}
if($MyInvocation.InvocationName -ne '.'){
    try{
        $location=Get-UltimateLogLocation (Split-Path $PSScriptRoot)
        if(!$location){
            Add-Type -AssemblyName System.Windows.Forms
            [void][Windows.Forms.MessageBox]::Show('No Eden logs were found yet. Start Smash through Play Ultimate+, then try Open Logs again.','Ultimate+ logs')
            exit 0
        }
        if($location.File){Start-Process -FilePath explorer.exe -ArgumentList ('/select,"'+$location.File+'"')}
        else{Start-Process -FilePath explorer.exe -ArgumentList ('"'+$location.Folder+'"')}
    }catch{
        Write-Host "Could not open Eden logs: $($_.Exception.Message)"
        exit 1
    }
}