# Starts Bloodlines 2 and switches the "crowd" fix on while the game runs.
# The game refuses this setting in Engine.ini, so it is written into the running game instead: one number, stored twice.
# No file of the game is changed, and the change is gone when the game closes. Only the exact game version below is touched.
param([string]$Settings='',[string]$ProcessName='Bloodlines2-Win64-Shipping',[string]$KnownHash='5d9b85d6837767ed77211064a3770b1227b41cf0e1a52c0ba38205ccaec4aafc',[string]$Offset='9d46c98',[int]$WaitSeconds=900,[int]$WatchSeconds=180,[int]$NoWindowSeconds=30,[switch]$NoStart)
$ErrorActionPreference='Stop'
if(!$Settings){$Settings=Join-Path (Split-Path -Parent $PSScriptRoot) 'settings.txt'}
function Stop-Play($m){Write-Host "The crowd fix is NOT on: $m" -ForegroundColor Yellow; Write-Host 'The game itself is not affected. This window closes in 20 seconds.'; if(!$NoStart){Start-Sleep 20}; exit 1}
function Get-Game{Get-Process $ProcessName -ErrorAction SilentlyContinue|Select-Object -First 1}
$on=(Test-Path -LiteralPath $Settings) -and ([IO.File]::ReadAllText($Settings) -match '(?mi)^\s*crowd\s*=\s*on\s*$')
$g=Get-Game
if(!$g -and !$NoStart){Write-Host 'Starting Bloodlines 2 through Steam...'; Start-Process 'steam://rungameid/532790'}
if(!$on){Write-Host 'crowd is off in settings.txt, so there is nothing more to do.'; exit 0}
if([IntPtr]::Size -ne 8){Stop-Play 'this needs 64-bit PowerShell. Start it with Play.bat.'}
Add-Type -Namespace Bl2 -Name Mem -MemberDefinition @'
[DllImport("kernel32.dll",SetLastError=true)] public static extern IntPtr OpenProcess(uint access,bool inherit,int pid);
[DllImport("kernel32.dll",SetLastError=true)] public static extern bool ReadProcessMemory(IntPtr h,IntPtr at,byte[] buf,IntPtr size,out IntPtr done);
[DllImport("kernel32.dll",SetLastError=true)] public static extern bool WriteProcessMemory(IntPtr h,IntPtr at,byte[] buf,IntPtr size,out IntPtr done);
[DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr h);
'@
Write-Host 'Waiting for the game. Press Play in the launcher if it asks. You can leave this window alone, it closes by itself.'
$end=(Get-Date).AddSeconds($WaitSeconds)
while(!$g){if((Get-Date) -gt $end){Stop-Play 'the game did not start.'}; Start-Sleep -Milliseconds 500; $g=Get-Game}
# the exact version, checked on the program that is really running
$exe=''; for($i=0;$i -lt 20 -and !$exe;$i++){try{$exe=$g.MainModule.FileName; $base=$g.MainModule.BaseAddress.ToInt64()}catch{Start-Sleep -Milliseconds 500; $g.Refresh()}}
if(!$exe){Stop-Play 'Windows did not let me look at the game. If the game runs as administrator, start it normally.'}
$h=(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLower()
if($h -ne $KnownHash){Stop-Play "this game version is not the one the mod was made for (probably an update). Fingerprint: $h"}
$p=[Bl2.Mem]::OpenProcess(0x1038,$false,$g.Id) # read, write, ask for the state; nothing else
if($p -eq [IntPtr]::Zero){Stop-Play 'Windows did not let me open the game.'}
function Read-Mem([long]$at,[int]$n){$b=New-Object byte[] $n; $d=[IntPtr]::Zero; if([Bl2.Mem]::ReadProcessMemory($p,[IntPtr]$at,$b,[IntPtr]$n,[ref]$d) -and $d.ToInt64() -eq $n){,$b}}
function Get-Place{$b=Read-Mem ($base+[Convert]::ToInt64($Offset,16)) 8; if($b){[BitConverter]::ToInt64($b,0)}else{0}}
function Get-Pair([long]$at){if($at -gt 0x10000){$b=Read-Mem $at 8; if($b){,@([BitConverter]::ToInt32($b,0),[BitConverter]::ToInt32($b,4))}}}
function Test-Pair($v){$v -and $v[0] -in 0,1,2 -and $v[1] -in 0,1,2}
try{
  # wait until the game is far enough: its window is open and the setting exists
  $ready=(Get-Date).AddSeconds(120); $v=$null
  while($true){
    if($g.HasExited){Stop-Play 'the game was closed.'}
    $g.Refresh(); $at=Get-Place; $v=Get-Pair $at
    if((Test-Pair $v) -and ($g.MainWindowHandle -ne [IntPtr]::Zero -or ((Get-Date)-$g.StartTime).TotalSeconds -gt $NoWindowSeconds)){break}
    if((Get-Date) -gt $ready){Stop-Play 'the setting was not where it should be. Nothing was changed.'}
    Start-Sleep -Milliseconds 500
  }
  $two=[byte[]](2,0,0,0,2,0,0,0); $d=[IntPtr]::Zero; $said=$false; $stop=(Get-Date).AddSeconds($WatchSeconds)
  # write it, read it back, and look again for a few minutes in case the game resets it while loading
  while($true){
    if($g.HasExited){Write-Host 'The game was closed.'; break}
    $at=Get-Place; $v=Get-Pair $at
    if(Test-Pair $v){
      if($v[0] -ne 2 -or $v[1] -ne 2){[void][Bl2.Mem]::WriteProcessMemory($p,[IntPtr]$at,$two,[IntPtr]8,[ref]$d); $v=Get-Pair $at}
      if($v[0] -eq 2 -and $v[1] -eq 2){if(!$said){$said=$true; Write-Host 'The crowd fix is on. Have fun!' -ForegroundColor Green}}
      elseif(!$said){Stop-Play 'the game did not accept the change.'}
    }
    if((Get-Date) -gt $stop){break}
    Start-Sleep 5
  }
}finally{[void][Bl2.Mem]::CloseHandle($p)}
exit 0
