param([switch]$Configure)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
function New-ShortcutChoiceForm {
    $form=New-Object Windows.Forms.Form
    $form.Text='Ultimate+ shortcuts';$form.ClientSize=New-Object Drawing.Size(410,275)
    $form.StartPosition='CenterScreen';$form.FormBorderStyle='FixedDialog';$form.MaximizeBox=$false;$form.MinimizeBox=$false
    $form.AutoScaleMode='Dpi'
    $label=New-Object Windows.Forms.Label;$label.Text='Where would you like an Ultimate+ shortcut?';$label.SetBounds(20,18,370,32);$form.Controls.Add($label)
    $boxes=@{}
    $y=60
    foreach($name in @('Taskbar','Desktop','Start menu')){
        $box=New-Object Windows.Forms.CheckBox;$box.Text=$name;$box.SetBounds(24,$y,350,26);$form.Controls.Add($box);$boxes[$name]=$box;$y+=32
    }
    $hint=New-Object Windows.Forms.Label;$hint.Text='Taskbar opens the shortcut so you can choose Pin to taskbar in Windows.';$hint.SetBounds(24,160,360,40);$form.Controls.Add($hint)
    $apply=New-Object Windows.Forms.Button;$apply.Text='Apply';$apply.SetBounds(205,220,85,30);$apply.DialogResult='OK';$form.Controls.Add($apply);$form.AcceptButton=$apply
    $skip=New-Object Windows.Forms.Button;$skip.Text='Skip';$skip.SetBounds(300,220,85,30);$skip.DialogResult='Ignore';$form.Controls.Add($skip);$form.CancelButton=$skip
    return @{Form=$form;Boxes=$boxes}
}
function Save-UltimateShortcut {
    param([string]$Path,[string]$Root)
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
    $shell=New-Object -ComObject WScript.Shell
    try{
        $link=$shell.CreateShortcut($Path)
        # Executable target lets Windows offer taskbar pinning for the shortcut.
        $link.TargetPath=Join-Path $env:SystemRoot 'System32/cmd.exe'
        $link.Arguments='/d /c ""'+(Join-Path $Root 'Play Ultimate+.cmd')+'""'
        $link.WorkingDirectory=$Root;$link.IconLocation=(Join-Path $Root 'Data/UltimatePlusMetal.ico')+',0';$link.Description='Play Ultimate+';$link.Save()
    }finally{if($link){[void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($link)};[void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell)}
}
function Set-UltimateShortcuts {
    param([string]$Root,[switch]$Configure)
    $rootLink=Join-Path $Root 'Ultimate +.lnk'
    $desktop=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Ultimate +.lnk'
    $start=Join-Path ([Environment]::GetFolderPath('Programs')) 'Ultimate +.lnk'
    Save-UltimateShortcut $rootLink $Root
    foreach($path in @($desktop,$start)){if([IO.File]::Exists($path)){Save-UltimateShortcut $path $Root}}
    $marker=Join-Path $Root '.ultimate-plus-update/shortcuts-v2.json'
    if(!$Configure -and [IO.File]::Exists($marker)){return}
    $ui=New-ShortcutChoiceForm
    try{
        $ui.Boxes['Desktop'].Checked=[IO.File]::Exists($desktop)
        $ui.Boxes['Start menu'].Checked=[IO.File]::Exists($start)
        $result=$ui.Form.ShowDialog()
        if($result -notin @('OK','Ignore')){return}
        $selected=@()
        if($result -eq 'OK'){
            foreach($name in @('Desktop','Start menu')){
                if($ui.Boxes[$name].Checked){$path=if($name -eq 'Desktop'){$desktop}else{$start};Save-UltimateShortcut $path $Root;$selected+=$name}
            }
            if($ui.Boxes['Taskbar'].Checked){
                $selected+='Taskbar instructions'
                [void][Windows.Forms.MessageBox]::Show('In the folder that opens, right-click Ultimate + and choose Pin to taskbar. On Windows 11 you may need Show more options.','Pin Ultimate+ to taskbar')
                Start-Process -FilePath explorer.exe -ArgumentList ('/select,"'+$rootLink+'"')
            }
        }
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($marker))
        [IO.File]::WriteAllText($marker,(ConvertTo-Json -InputObject @{Selected=$selected;Version=2}))
    }finally{$ui.Form.Dispose()}
}
if($MyInvocation.InvocationName -ne '.'){
    try{Set-UltimateShortcuts -Root (Split-Path $PSScriptRoot) -Configure:$Configure}catch{[void][Windows.Forms.MessageBox]::Show("Could not configure shortcuts: $($_.Exception.Message)",'Ultimate+');exit 1}
}