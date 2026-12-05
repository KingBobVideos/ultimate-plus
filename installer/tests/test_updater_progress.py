from pathlib import Path
import hashlib, json, gzip, subprocess, os, shutil, base64, tempfile

SOURCE=Path(__file__).resolve().parents[2]/'Data/Update.ps1'
ROOT=Path(tempfile.mkdtemp(prefix='ultimate-plus-updater-tests-'))
BASE='a'*40;HEAD='b'*40
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def fixture(name):
    root=ROOT/name;data=root/'Data';state=root/'.ultimate-plus-update';data.mkdir(parents=True);state.mkdir()
    shutil.copy2(SOURCE,data/'Update.ps1')
    old={'Data/keep.bin':b'keep','Data/replace.bin':b'old','Data/remove.bin':b'remove','Data/edited.bin':b'original'}
    new={'Data/keep.bin':b'keep','Data/replace.bin':b'new payload','Data/new.bin':b'new payload'}
    for p,b in old.items():(root/p).write_bytes(b)
    (data/'edited.bin').write_bytes(b'user edited');(root/'personal-save.txt').write_bytes(b'personal save')
    (state/'revision').write_text(BASE)
    for rev,files in [(BASE,old),(HEAD,new)]:
        (state/(rev+'.json.gz')).write_bytes(gzip.compress(json.dumps({p:blob(b) for p,b in files.items()}).encode()))
    harness=root/'harness.ps1';harness.write_text('''$ErrorActionPreference='Stop'
function global:Get-Process {param($Name,$ErrorAction) @()}
function global:curl.exe {
    $global:LASTEXITCODE=0
    $url=[string]$args[-1]
    if($url -like '*latest.txt*') {
        if($env:FIXTURE_FAIL -eq '1') {$global:LASTEXITCODE=22;return}
        'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'
        return
    }
    $target=$null
    for($i=0;$i -lt $args.Count;$i++){if($args[$i] -eq '-o'){$target=$args[$i+1]}}
    if(!$target){throw 'Unexpected fixture download'}
    [IO.File]::WriteAllBytes($target,[Convert]::FromBase64String($env:FIXTURE_PAYLOAD))
}
if($env:FIXTURE_LOCK -eq '1'){$held=[IO.File]::Open((Join-Path $PSScriptRoot '.ultimate-plus-update/lock'),'OpenOrCreate','ReadWrite','None')}
& (Join-Path $PSScriptRoot 'Data/Update.ps1')
exit $LASTEXITCODE
''')
    return root
def run(root,fail=False,locked=False):
    env=os.environ.copy();env.update(FIXTURE_PAYLOAD=base64.b64encode(b'new payload').decode(),FIXTURE_FAIL='1' if fail else '0',FIXTURE_LOCK='1' if locked else '0')
    p=subprocess.run(['powershell.exe','-NoProfile','-ExecutionPolicy','Bypass','-File',str(root/'harness.ps1')],env=env,capture_output=True,text=True)
    (root/'last-console.txt').write_text(p.stdout+p.stderr)
    return p

results=[]
r=fixture('normal + progress');p=run(r);assert p.returncode==0,(p.stdout,p.stderr)
assert (r/'Data/replace.bin').read_bytes()==b'new payload' and (r/'Data/new.bin').read_bytes()==b'new payload'
assert not (r/'Data/remove.bin').exists() and not (r/'Data/edited.bin').exists()
assert (r/'personal-save.txt').read_bytes()==b'personal save'
backups=list((r/'.ultimate-plus-update').glob('backup-*/Data/edited.bin'));assert len(backups)==1 and backups[0].read_bytes()==b'user edited'
log=(r/'.ultimate-plus-update/update.log').read_text();assert 'Checking files:' in log and 'Applying changes:' in log and 'Downloading Data/' in log and 'up to date' in log
assert (r/'.ultimate-plus-update/revision').read_text().strip()==HEAD
results.append('Full actual updater: copy/download/delete, edited-file backup, personal-file preservation, progress and log pass')
p=run(r);assert p.returncode==0 and 'up to date' in p.stdout;assert (r/'.ultimate-plus-update/update.previous.log').exists();results.append('Already-current run and previous-log retention pass')
(r/'.ultimate-plus-update/revision').write_text(BASE);p=run(r);assert p.returncode==0 and 'Applied 0 file changes' in p.stdout;results.append('Interrupted-run retry skips already-applied files and missing deletions')
r=fixture('network failure');p=run(r,fail=True);assert p.returncode!=0 and 'Update stopped:' in p.stdout;assert (r/'Data/remove.bin').exists();assert (r/'.ultimate-plus-update/revision').read_text()==BASE;results.append('Network failure leaves installed files/revision intact and reports error')
r=fixture('unsafe path');index={'../outside.bin':blob(b'new payload')};(r/'.ultimate-plus-update'/ (HEAD+'.json.gz')).write_bytes(gzip.compress(json.dumps(index).encode()));p=run(r);assert p.returncode!=0 and 'Invalid package path' in p.stdout;assert (r/'Data/remove.bin').exists();results.append('Path traversal rejected before applying installed changes')
r=fixture('busy updater');p=run(r,locked=True);assert p.returncode!=0 and (r/'Data/remove.bin').exists();results.append('Concurrent updater lock prevents modifications')
r=fixture('corrupt index');(r/'.ultimate-plus-update'/(HEAD+'.json.gz')).write_bytes(b'not gzip');p=run(r);assert p.returncode!=0 and (r/'Data/remove.bin').exists();assert not (r/'.ultimate-plus-update'/(HEAD+'.json.gz')).exists();results.append('Corrupt cached index removed for retry;installed files preserved')
report=dict(results=results,fixture_root=str(ROOT),production_script=str(SOURCE),all_passed=True)
(ROOT/'results.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
