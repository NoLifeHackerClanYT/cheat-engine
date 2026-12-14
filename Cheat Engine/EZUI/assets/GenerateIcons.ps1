param([string]$AssetDir=$PSScriptRoot)
$ErrorActionPreference='Stop'
[Threading.Thread]::CurrentThread.CurrentCulture=[Globalization.CultureInfo]::InvariantCulture
Add-Type -AssemblyName System.Drawing
$m=Get-Content -LiteralPath (Join-Path $AssetDir 'icons.json') -Raw | ConvertFrom-Json
$src=Join-Path $AssetDir 'icons-source'
New-Item -ItemType Directory -Force $src | Out-Null
$utf=[Text.UTF8Encoding]::new($false)
foreach($e in $m.icons){
  $body=@()
  foreach($s in $e.shapes){
    if($s[0] -is [string]){
      $body+='<circle cx="'+$s[1]+'" cy="'+$s[2]+'" r="'+$s[3]+'"/>'
    }else{
      $pts=($s|ForEach-Object {([string]$_[0])+','+([string]$_[1])}) -join ' '
      $body+='<polyline points="'+$pts+'"/>'
    }
  }
  $svg='<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><g fill="none" stroke="#FFFFFF" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" transform="translate(2 2) scale(.8333333333)">'+($body -join '')+'</g></svg>'
  [IO.File]::WriteAllText((Join-Path $src ($e.id+'.svg')),$svg,$utf)
}
foreach($size in $m.scales){
  $b=[Drawing.Bitmap]::new($m.columns*$size,$m.rows*$size,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g=[Drawing.Graphics]::FromImage($b)
  $pen=[Drawing.Pen]::new([Drawing.Color]::White,1.7)
  try {
    $g.Clear([Drawing.Color]::Transparent)
    $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $pen.StartCap=[Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap=[Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin=[Drawing.Drawing2D.LineJoin]::Round
    foreach($e in $m.icons){
      $g.ResetTransform()
      $g.TranslateTransform([single]($e.col*$size+2*$size/24),[single]($e.row*$size+2*$size/24))
      $g.ScaleTransform([single]($size*20/576),[single]($size*20/576))
      foreach($s in $e.shapes){
        if($s[0] -is [string]){
          $x=[single]$s[1];$y=[single]$s[2];$r=[single]$s[3]
          $g.DrawEllipse($pen,($x-$r),($y-$r),2*$r,2*$r)
        }else{
          [Drawing.PointF[]]$points=@(foreach($pt in $s){[Drawing.PointF]::new([single]$pt[0],[single]$pt[1])})
          if($points.Count -gt 1){$g.DrawLines($pen,$points)}
        }
      }
    }
    $slots=@{}
    foreach($e in $m.icons){
      if($slots.ContainsKey($e.slot)){throw 'Duplicate slot'}
      $slots[$e.slot]=$true
      if(($e.col -lt 0) -or ($e.col -ge $m.columns) -or ($e.row -lt 0) -or ($e.row -ge $m.rows)){throw 'Slot outside atlas'}
      $count=0;$partial=0
      for($y=0;$y -lt $size;$y++){for($x=0;$x -lt $size;$x++){
        $a=$b.GetPixel($e.col*$size+$x,$e.row*$size+$y).A
        if($a -gt 0){$count++}
        if($a -gt 0 -and $a -lt 255){$partial++}
        if(($x -eq 0 -or $x -eq $size-1 -or $y -eq 0 -or $y -eq $size-1) -and $a -ne 0){throw ('Icon crosses tile edge: '+$e.id)}
      }}
      if(!$count -or !$partial){throw ('Missing/aliased icon: '+$e.id)}
    }
    $b.Save((Join-Path $AssetDir ('ez-icons-'+$size+'.png')),[Drawing.Imaging.ImageFormat]::Png)
    "PASS $size px: $($m.icons.Count) alpha-validated nonempty slots; $($b.Width)x$($b.Height)"
  }finally{$pen.Dispose();$g.Dispose();$b.Dispose()}
}
