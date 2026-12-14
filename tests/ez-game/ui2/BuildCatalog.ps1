param([string]$Repository='D:\repos\EZ-GAME',[string]$Lazarus='E:\Lazarus',[string]$Output='D:\repos\EZ-GAME-build-logs\UI2\U1')
$ErrorActionPreference='Stop'
$d=Join-Path $Repository 'Cheat Engine\EZUI'
$t=Join-Path $Repository 'tests\ez-game\ui2'
$fpc=Join-Path $Lazarus 'fpc\3.2.2\bin\x86_64-win64\fpc.exe'
foreach($cfg in @(@{cpu='i386';os='win32';arch='x86';lib='i386-win32';machine=0x14c},@{cpu='x86_64';os='win64';arch='x64';lib='x86_64-win64';machine=0x8664})){
  $out=Join-Path $Output $cfg.arch
  New-Item -ItemType Directory -Force $out | Out-Null
  $a=@("-P$($cfg.cpu)","-T$($cfg.os)","-Fu$d","-FU$out","-FE$out",'-B')
  $lcl=Join-Path $Lazarus ('lcl\units\'+$cfg.lib)
  $utils=Join-Path $Lazarus ('components\lazutils\lib\'+$cfg.lib)
  $packager=Join-Path $Lazarus ('packager\units\'+$cfg.lib)
  $log=Join-Path $out 'theme.log'
  & $fpc @a (Join-Path $t 'EZUIThemeTest.pas') *> $log
  if($LASTEXITCODE -ne 0){Get-Content $log -Tail 20;throw 'Theme compile failed'}
  $log=Join-Path $out 'catalog-embedded.log'
  & $fpc @a "-Fu$lcl" "-Fu$lcl\win32" "-Fu$utils" "-Fu$packager" (Join-Path $t 'EZUICatalog.pas') *> $log
  if($LASTEXITCODE -ne 0){Get-Content $log -Tail 20;throw 'Catalog compile failed'}
  foreach($name in @('EZUIThemeTest.exe','EZUICatalog.exe')){
    $exe=Join-Path $out $name
    $b=[IO.File]::ReadAllBytes($exe)
    if([BitConverter]::ToUInt16($b,0) -ne 0x5a4d){throw 'Missing MZ'}
    $pe=[BitConverter]::ToInt32($b,0x3c)
    if([BitConverter]::ToUInt32($b,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($b,$pe+4) -ne $cfg.machine){throw 'Wrong PE target'}
    if($name -eq 'EZUICatalog.exe'){
      $latin=[Text.Encoding]::GetEncoding(28591)
      $image=$latin.GetString($b)
      foreach($size in @(24,48,72)){
        $png=[IO.File]::ReadAllBytes((Join-Path $d "assets\ez-icons-$size.png"))
        if($image.IndexOf($latin.GetString($png),[StringComparison]::Ordinal) -lt 0){throw "Missing embedded atlas $size"}
      }
    }
    "PASS $($cfg.arch) $name architecture and SHA256 $((Get-FileHash $exe).Hash)"
  }
}
'Build complete; no test program was launched.'
