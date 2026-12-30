# Installs / removes the mod. The only game file it changes is Engine.ini in the game's own config folder.
param([ValidateSet('Install','Uninstall','Status')][string]$Action='Status',[string]$GameDir='',[string]$ConfigDir='',[string]$SaveDir='',[string]$Settings='',[string]$BackupDir='')
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if(!$Settings){$Settings=Join-Path $root 'settings.txt'}
if(!$BackupDir){$BackupDir=Join-Path $root 'backup'}
$KnownExe=@{'5d9b85d6837767ed77211064a3770b1227b41cf0e1a52c0ba38205ccaec4aafc'='Steam build 24946020'}
$Fixes=[ordered]@{
 freeze=[ordered]@{'r.pso.evictiontime'='0'}
 lighting=[ordered]@{'r.VolumetricFog.GridPixelSize'='16';'r.VolumetricFog.GridSizeZ'='64';'r.Lumen.ScreenProbeGather.StochasticInterpolation'='1';'r.Lumen.ScreenProbeGather.IrradianceFormat'='1';'r.Lumen.ScreenProbeGather.ScreenTraces.HZBTraversal.FullResDepth'='0';'r.LumenScene.Radiosity.ProbeSpacing'='8';'r.LumenScene.Radiosity.HemisphereProbeResolution'='3';'r.LumenScene.DirectLighting.MaxLightsPerTile'='4';'r.Lumen.TranslucencyVolume.GridPixelSize'='64';'r.Shadow.Virtual.ResolutionLodBiasLocal'='1'}
 overlap=[ordered]@{'r.Lumen.Reflections.AsyncCompute'='0'}
 vrs=[ordered]@{'r.VRS.Enable'='1'}
 crowd=[ordered]@{} # the game refuses this one in Engine.ini; tools\play.ps1 sets it while the game runs
 dlaa4k=[ordered]@{'r.Lumen.ScreenProbeGather.DownsampleFactor'='24';'r.Lumen.TranslucencyVolume.GridPixelSize'='96';'r.VolumetricFog.GridPixelSize'='24';'r.Shadow.Virtual.ResolutionLodBiasLocal'='1.585';'r.Shadow.Virtual.ResolutionLodBiasLocalMoving'='1.585'}
 overhead=[ordered]@{'r.GPUCrashDebugging.Aftermath'='0';'r.GPUCrashDebugging.Breadcrumbs'='0';'r.pso.PrecompileThreadPoolPercentOfHardwareThreads'='25';'r.PSOPrecache.KeepInMemoryUntilUsed'='1';'d3d12.UploadHeap.BigBlock.PoolSize'='67108864'}
 streaming=[ordered]@{'s.AsyncLoadingTimeLimit'='3';'s.LevelStreamingActorsUpdateTimeLimit'='2';'s.PriorityAsyncLoadingExtraTime'='10';'s.LevelStreamingComponentsRegistrationGranularity'='1'}
 cleanup=[ordered]@{'gc.TimeBetweenPurgingPendingKillObjects'='300';'wp.Runtime.LevelStreamingContinuouslyIncrementalGCWhileLevelsPendingPurgeForWP'='256'}
 physics=[ordered]@{'p.IterationsPerTimeSlice'='40000';'p.Chaos.AccelerationStructureTimeSlicingMaxQueueSizeBeforeForce'='100000';'p.Chaos.AccelerationStructureTimeSlicingMaxBytesCopy'='1000000'}
 extrafps=[ordered]@{'r.Lumen.ScreenProbeGather.DownsampleFactor'='32';'r.LightMaxDrawDistanceScale'='0.5';'r.Shadow.Virtual.ResolutionLodBiasLocal'='2'}
}
function Stop-Mod($m){Write-Host "STOPPED: $m" -ForegroundColor Red; exit 1}
function Get-Hash($f){(Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()}
function Find-Game{
  $steam=(Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
  if(!$steam){return ''}
  $libs=@($steam); $vdf=Join-Path $steam 'steamapps\libraryfolders.vdf'
  if(Test-Path -LiteralPath $vdf){[regex]::Matches([IO.File]::ReadAllText($vdf),'"path"\s+"([^"]+)"')|ForEach-Object{$libs+=$_.Groups[1].Value.Replace('\\','\')}}
  foreach($l in $libs){$d=Join-Path $l 'steamapps\common\Bloodlines 2'; if((Test-Path -LiteralPath (Join-Path $l 'steamapps\appmanifest_532790.acf')) -and (Test-Path -LiteralPath $d)){return $d}}
  return ''
}
function Read-Switches{
  if(!(Test-Path -LiteralPath $Settings)){Stop-Mod "settings.txt is missing."}
  $s=@{}; foreach($l in [IO.File]::ReadAllLines($Settings)){ $l=$l.Trim(); if(!$l -or $l[0] -eq '#'){continue}
    if($l -notmatch '^(\w+)\s*=\s*(on|off)$'){Stop-Mod "settings.txt has a line I do not understand: $l"}
    $k=$Matches[1].ToLower(); $v=$Matches[2].ToLower(); if(!$Fixes.Contains($k)){Stop-Mod "settings.txt names an unknown fix: $k"}; $s[$k]=($v -eq 'on')}
  return $s
}
function Set-Ini($path,[byte[]]$bytes,$readonly){
  if(Test-Path -LiteralPath $path){(Get-Item -LiteralPath $path -Force).IsReadOnly=$false}
  $tmp="$path.bl2mod-new"; [IO.File]::WriteAllBytes($tmp,$bytes)
  if(Test-Path -LiteralPath $path){Remove-Item -LiteralPath $path -Force}
  Move-Item -LiteralPath $tmp -Destination $path
  if($readonly){(Get-Item -LiteralPath $path).IsReadOnly=$true}
}
function New-Ini($old,$on){ # keep everything the player had, except lines for settings that a switched-on fix now controls
  $mine=@{}; foreach($f in $on){foreach($k in $Fixes[$f].Keys){$mine[$k.ToLower()]=1}}
  $out=New-Object Collections.Generic.List[string]; $sec=''
  foreach($l in ($old -split "`r?`n")){ if($l -match '^\s*\[(.+)\]\s*$'){$sec=$Matches[1].Trim()}
    if($sec -in 'SystemSettings','ConsoleVariables' -and $l -match '^\s*[+]?([^;=\s]+)\s*=' -and $mine[$Matches[1].ToLower()]){continue}; $out.Add($l)}
  while($out.Count -and !$out[$out.Count-1].Trim()){$out.RemoveAt($out.Count-1)}
  if($out.Count){$out.Add('')}
  $out.Add('[SystemSettings]')
  foreach($f in $on){if(!$Fixes[$f].Count){continue}; $out.Add("; Bloodlines 2 performance mod: $f"); foreach($k in $Fixes[$f].Keys){$later=@($on|Where-Object{$on.IndexOf($_) -gt $on.IndexOf($f) -and $Fixes[$_].Contains($k)}); if(!$later.Count){$out.Add("$k=$($Fixes[$f][$k])")}}}
  return ($out -join "`r`n")+"`r`n"
}
if(!$ConfigDir){$ConfigDir=Join-Path $env:LOCALAPPDATA 'Bloodlines2\Steam\Saved\Config\Windows'}
if(!$SaveDir){$SaveDir=Join-Path $env:LOCALAPPDATA 'Bloodlines2\Steam\Saved\SaveGames'}
$ini=Join-Path $ConfigDir 'Engine.ini'; $man=Join-Path $BackupDir 'install.json'; $orig=Join-Path $BackupDir 'Engine.ini.original'
$m=$null; if(Test-Path -LiteralPath $man){$m=[IO.File]::ReadAllText($man)|ConvertFrom-Json}
if($m -and $m.config -ne $ConfigDir){Stop-Mod "the backup belongs to another config folder: $($m.config)"}
if($Action -ne 'Status' -and !$GameDir -and (Get-Process 'Bloodlines2-Win64-Shipping' -ErrorAction SilentlyContinue)){Stop-Mod 'the game is running. Close it first.'}

if($Action -eq 'Status'){
  if(!$m){Write-Host 'The mod is not installed.'; exit 0}
  $same=(Test-Path -LiteralPath $ini) -and ((Get-Hash $ini) -eq $m.written)
  Write-Host "Installed $($m.when). Fixes on: $($m.fixes -join ', ')"
  if($same){Write-Host 'The config file is exactly as the mod left it.'}else{Write-Host 'WARNING: something changed the config file after the mod was installed. Run Install.bat again.' -ForegroundColor Yellow}
  exit 0
}
if($Action -eq 'Uninstall'){
  if(!$m){Write-Host 'The mod is not installed. Nothing to do.'; exit 0}
  if($m.existed -and (!(Test-Path -LiteralPath $orig) -or (Get-Hash $orig) -ne $m.original)){Stop-Mod 'the backup of your original file is missing or damaged. Nothing was changed.'}
  if((Test-Path -LiteralPath $ini) -and (Get-Hash $ini) -ne $m.written){$c=Join-Path $BackupDir ("Engine.ini.changed-{0:yyyyMMdd-HHmmss}" -f (Get-Date)); Copy-Item -LiteralPath $ini -Destination $c; Write-Host "The config file had been changed since the install. A copy of that version is in $c" -ForegroundColor Yellow}
  if($m.existed){
    Set-Ini $ini ([IO.File]::ReadAllBytes($orig)) $false
    if((Get-Hash $ini) -ne $m.original){Stop-Mod 'the restored file does not match the original.'}
    $i=Get-Item -LiteralPath $ini; $i.LastWriteTimeUtc=[DateTime]::new([long]$m.ticks,'Utc'); $i.IsReadOnly=[bool]$m.readonly
  }elseif(Test-Path -LiteralPath $ini){(Get-Item -LiteralPath $ini -Force).IsReadOnly=$false; Remove-Item -LiteralPath $ini}
  Remove-Item -LiteralPath $man; if(Test-Path -LiteralPath $orig){Remove-Item -LiteralPath $orig}
  Write-Host 'Uninstalled. Your original config file is back, checked and identical.' -ForegroundColor Green; exit 0
}
# --- install
if(!$GameDir){$GameDir=Find-Game}
$exe=if($GameDir){Join-Path $GameDir 'Bloodlines2\Binaries\Win64\Bloodlines2-Win64-Shipping.exe'}else{''}
if(!$exe -or !(Test-Path -LiteralPath $exe)){Stop-Mod 'I could not find Bloodlines 2 in your Steam libraries.'}
$h=Get-Hash $exe; if(!$KnownExe.ContainsKey($h)){Stop-Mod "this is a game version the mod was not made for (probably an update). Nothing was changed. Fingerprint: $h"}
if(!(Test-Path -LiteralPath $ConfigDir)){Stop-Mod 'the game has no config folder yet. Start the game once, close it, then try again.'}
$sw=Read-Switches; $on=@($Fixes.Keys|Where-Object{$sw[$_]}); if(!$on.Count){Stop-Mod 'every fix in settings.txt is off. Use Uninstall.bat to remove the mod.'}
[void](New-Item -ItemType Directory -Force $BackupDir)
if(!$m){
  $e=Test-Path -LiteralPath $ini; $r=$false; $t=0; $oh=''
  if($e){$i=Get-Item -LiteralPath $ini -Force; $r=$i.IsReadOnly; $t=$i.LastWriteTimeUtc.Ticks; [IO.File]::WriteAllBytes($orig,[IO.File]::ReadAllBytes($ini)); $oh=Get-Hash $orig; if($oh -ne (Get-Hash $ini)){Stop-Mod 'the backup copy did not match. Nothing was changed.'}}
  $m=[pscustomobject]@{when='';config=$ConfigDir;existed=$e;readonly=$r;ticks=[string]$t;original=$oh;written='';fixes=@();build=''}
  if(Test-Path -LiteralPath $SaveDir){$sb=Join-Path $BackupDir ("SaveGames-{0:yyyyMMdd-HHmmss}" -f (Get-Date)); Copy-Item -LiteralPath $SaveDir -Destination $sb -Recurse; Write-Host "Your save games were copied to $sb"}
}elseif($m.existed -and (!(Test-Path -LiteralPath $orig) -or (Get-Hash $orig) -ne $m.original)){Stop-Mod 'the backup of your original file is missing or damaged. Nothing was changed.'}
elseif((Test-Path -LiteralPath $ini) -and (Get-Hash $ini) -ne $m.written){Copy-Item -LiteralPath $ini -Destination (Join-Path $BackupDir ("Engine.ini.changed-{0:yyyyMMdd-HHmmss}" -f (Get-Date))); Write-Host 'The config file had been changed since the last install. That version was kept in the backup folder.' -ForegroundColor Yellow}
$old=if($m.existed){[IO.File]::ReadAllText($orig)}else{''}
$new=(New-Object Text.UTF8Encoding($false)).GetBytes((New-Ini $old $on))
$sha=[Security.Cryptography.SHA256]::Create(); $m.written=([BitConverter]::ToString($sha.ComputeHash($new)) -replace '-','').ToLower()
$m.when=(Get-Date).ToString('yyyy-MM-dd HH:mm'); $m.fixes=$on; $m.build=$KnownExe[$h]
[IO.File]::WriteAllText($man,($m|ConvertTo-Json))   # written first, so an interrupted install can still be undone
Set-Ini $ini $new $true
if((Get-Hash $ini) -ne $m.written){Stop-Mod 'the new config file was not written correctly. Run Uninstall.bat.'}
Write-Host "Installed for $($m.build). Fixes on: $($on -join ', ')" -ForegroundColor Green
if('crowd' -in $on){Write-Host 'IMPORTANT: start the game with Play.bat from now on. The crowd fix only works that way.' -ForegroundColor Cyan}
exit 0
