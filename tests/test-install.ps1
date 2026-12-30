# Runs install/uninstall on copies only. Each case gets its own folder; cases run at the same time.
param([string]$RealExe)
$ErrorActionPreference='Stop'; $root=Split-Path -Parent $PSScriptRoot; $w=Join-Path $root 'build\itest'; if(Test-Path $w){Get-ChildItem $w -Recurse -File -Force|ForEach-Object{$_.IsReadOnly=$false}; Remove-Item $w -Recurse -Force}
$g="$w\game\Bloodlines2\Binaries\Win64"; $b="$w\badgame\Bloodlines2\Binaries\Win64"; [void](mkdir $g,$b); Copy-Item $RealExe $g; Set-Content "$b\Bloodlines2-Win64-Shipping.exe" 'other version'
$case={ param($n,$w,$root)
  $ErrorActionPreference='Stop'; $d="$w\$n"; $c="$d\cfg"; $bk="$d\backup"; [void](mkdir $c,"$d\saves"); Set-Content "$d\saves\a.sav" 'save'; $ini="$c\Engine.ini"; $set="$d\base.txt"; Set-Content $set "freeze = on`r`nlighting = on`r`noverhead = on"
  function Mod($a,$game='game',$s=$set){ $o=& powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$root\tools\mod.ps1" -Action $a -GameDir "$w\$game" -ConfigDir $c -SaveDir "$d\saves" -BackupDir $bk -Settings $s; [pscustomobject]@{rc=$LASTEXITCODE;out=($o -join "`n")} }
  function State{ if(Test-Path $ini){$i=Get-Item $ini -Force; "$((Get-FileHash $ini).Hash) $($i.IsReadOnly) $($i.LastWriteTimeUtc.Ticks)"}else{'none'} }
  function Must($x,$t){ if(!$x){throw "$n : $t"} }
  $src="$root\tests\sample-Engine.ini"
  if($n -ne 'nofile'){ if($n -eq 'sections'){[IO.File]::WriteAllText($ini,"[Core.Log]`r`nLogTemp=off`r`n`r`n[SystemSettings]`r`nr.Foo=1`r`nR.pso.EvictionTime = 5`r`n[Other]`r`nr.pso.evictiontime=9`r`n")}else{Copy-Item $src $ini}; (Get-Item $ini).IsReadOnly=($n -ne 'sections') }
  $s0=State
  switch($n){
   'badversion'{ $r=Mod Install 'badgame'; Must ($r.rc -eq 1) 'must refuse'; Must ((State) -eq $s0) 'must not change'; Must (!(Test-Path $bk)) 'must not create backup' }
   'badswitch'{ Set-Content "$d\s.txt" 'streaming = maybe'; $r=Mod Install 'game' "$d\s.txt"; Must ($r.rc -eq 1) 'must refuse'; Must ((State) -eq $s0) 'must not change' }
   default{
    $r=Mod Install; Must ($r.rc -eq 0) "install: $($r.out)"; $t=[IO.File]::ReadAllText($ini); Must ((Get-Item $ini).IsReadOnly) 'locked'; Must ($t -match '(?m)^r\.pso\.evictiontime=0' -and $t -match '(?m)^r\.VolumetricFog\.GridPixelSize=16' -and $t -match '(?m)^r\.Shadow\.Virtual\.ResolutionLodBiasLocal=1') 'fixes written'; Must ($t -notmatch 'IterationsPerTimeSlice=40000' -and $t -notmatch 'LightMaxDraw') 'off fix absent'; Must ($t -notmatch 'Reflections\.AsyncCompute' -and $t -notmatch 'VRS\.Enable') 'overlap and vrs absent when not named'
    Must (([regex]::Matches($t,'(?mi)^r\.pso\.evictiontime')).Count -eq $(if($n -eq 'sections'){2}else{1})) 'one line per setting'; Must (Test-Path "$bk\SaveGames-*\a.sav") 'saves copied'
    if($n -eq 'sections'){Must ($t -match 'LogTemp=off' -and $t -match 'r\.Foo=1' -and $t -match 'r\.pso\.evictiontime=9' -and $t -notmatch '= 5') 'other lines kept'}
    if($n -eq 'twice'){ Set-Content "$d\s.txt" "physics = on`r`nstreaming = off"; $r=Mod Install 'game' "$d\s.txt"; Must ($r.rc -eq 0) 'second install'; $t=[IO.File]::ReadAllText($ini); Must ($t -match 'AsyncLoadingTimeLimit=3\.0' -and $t -notmatch 'evictiontime') 'switched-off fix gives back the original lines' }
    if($n -eq 'extra'){ Set-Content "$d\s.txt" "lighting = on`r`nextrafps = on"; $r=Mod Install 'game' "$d\s.txt"; Must ($r.rc -eq 0) 'extra install'; $t=[IO.File]::ReadAllText($ini); $x=[regex]::Matches($t,'(?m)^r\.Shadow\.Virtual\.ResolutionLodBiasLocal=(\d)'); Must ($x.Count -eq 1 -and $x[0].Groups[1].Value -eq '2') 'extrafps wins once' }
    if($n -eq 'dlaa'){ Set-Content "$d\s.txt" "freeze = on`r`nlighting = on`r`ndlaa4k = on`r`noverhead = on"; $r=Mod Install 'game' "$d\s.txt"; Must ($r.rc -eq 0) 'dlaa install'; $t=[IO.File]::ReadAllText($ini); foreach($e in 'r.Lumen.ScreenProbeGather.DownsampleFactor=24','r.Lumen.TranslucencyVolume.GridPixelSize=96','r.VolumetricFog.GridPixelSize=24','r.Shadow.Virtual.ResolutionLodBiasLocal=1.585','r.Shadow.Virtual.ResolutionLodBiasLocalMoving=1.585'){ $k=$e.Split('=')[0]; $x=[regex]::Matches($t,'(?m)^'+[regex]::Escape($k)+'=.*?(?=\r?$)'); Must ($x.Count -eq 1 -and $x[0].Value -eq $e) "dlaa value $k" }; Must ($t -match 'evictiontime=0') 'freeze fix kept' }
    if($n -eq 'shipped'){ $r=Mod Install 'game' "$root\settings.txt"; Must ($r.rc -eq 0) 'shipped settings.txt is readable'; $t=[IO.File]::ReadAllText($ini); Must ($t -match '(?m)^r\.Lumen\.Reflections\.AsyncCompute=0' -and $t -match '(?m)^r\.VRS\.Enable=1') 'overlap and vrs on by default'; Must ($r.out -match 'crowd' -and $r.out -match 'Play\.bat' -and $t -notmatch 'performance mod: crowd') 'crowd is on by default and stays out of the file' }
    if($n -eq 'edited'){ (Get-Item $ini).IsReadOnly=$false; Add-Content $ini 'x=1'; Must ((Mod Status).out -match 'WARNING') 'status warns' }
    if($n -eq 'badbackup'){ Set-Content "$bk\Engine.ini.original" 'broken'; $s=State; $r=Mod Uninstall; Must ($r.rc -eq 1 -and (State) -eq $s) 'must refuse with damaged backup'; break }
    $r=Mod Uninstall; Must ($r.rc -eq 0) "uninstall: $($r.out)"; Must ((State) -eq $s0) 'original bytes, date and lock restored'; Must ((Mod Status).out -match 'not installed') 'status clean'
    if($n -eq 'edited'){Must (Test-Path "$bk\Engine.ini.changed-*") 'changed copy kept'}
   } }
  "ok   $n" }
$j='normal','nofile','sections','twice','edited','badversion','badswitch','badbackup','extra','dlaa','shipped'|ForEach-Object{Start-Job $case -ArgumentList $_,$w,$root -Name $_}
$fail=0; foreach($x in $j){ Wait-Job $x -Timeout 100|Out-Null; try{Receive-Job $x -ErrorAction Stop}catch{$fail++; "FAIL $($x.Name): $_"} }; Remove-Job $j -Force; "failures: $fail"; exit $fail
