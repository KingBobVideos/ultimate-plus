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
    foreach($name in @('Desktop','Start menu')){
        $box=New-Object Windows.Forms.CheckBox;$box.Text=$name;$box.SetBounds(24,$y,350,26);$form.Controls.Add($box);$boxes[$name]=$box;$y+=32
    }
    $hide=New-Object Windows.Forms.CheckBox;$hide.Text='Don''t show this message again';$hide.SetBounds(24,155,360,28);$form.Controls.Add($hide);$boxes['DontShowAgain']=$hide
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
        # Keep launcher paths with spaces correctly quoted.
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
    $marker=Join-Path $Root '.ultimate-plus-update/shortcuts-v3.json'
    $dontShowAgain=$false
    if([IO.File]::Exists($marker)){
        try{$settings=Get-Content -Raw -LiteralPath $marker | ConvertFrom-Json;$dontShowAgain=($settings.DontShowAgain -eq $true)}catch{}
    }
    if(!$Configure -and $dontShowAgain){return}
    $ui=New-ShortcutChoiceForm
    try{
        $ui.Boxes['DontShowAgain'].Checked=$dontShowAgain
        $ui.Boxes['Desktop'].Checked=[IO.File]::Exists($desktop)
        $ui.Boxes['Start menu'].Checked=[IO.File]::Exists($start)
        $result=$ui.Form.ShowDialog()
        if($result -notin @('OK','Ignore')){return}
        $selected=@()
        if($result -eq 'OK'){
            foreach($name in @('Desktop','Start menu')){
                if($ui.Boxes[$name].Checked){$path=if($name -eq 'Desktop'){$desktop}else{$start};Save-UltimateShortcut $path $Root;$selected+=$name}
            }

        }
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($marker))
        [IO.File]::WriteAllText($marker,(ConvertTo-Json -InputObject @{Selected=$selected;Version=3;DontShowAgain=$ui.Boxes['DontShowAgain'].Checked}))
    }finally{$ui.Form.Dispose()}
}
if($MyInvocation.InvocationName -ne '.'){
    try{Set-UltimateShortcuts -Root (Split-Path $PSScriptRoot) -Configure:$Configure}catch{[void][Windows.Forms.MessageBox]::Show("Could not configure shortcuts: $($_.Exception.Message)",'Ultimate+');exit 1}
}