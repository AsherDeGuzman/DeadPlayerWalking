# Overhauls all 10 Mini-Boss Skill VFX Sheets to crisp 12-frame dark-fantasy roguelike VFX strips
# matching Dead Player Walking's sharp tapered crescents, runic sigil pillars, and spark streaks.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$outDir = 'C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\VISUAL EFFECTS ASSETS\MiniBoss Skills'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function Col([int]$a, [int]$r, [int]$g, [int]$b) {
    return [System.Drawing.Color]::FromArgb(
        [Math]::Max(0,[Math]::Min(255,$a)),
        [Math]::Max(0,[Math]::Min(255,$r)),
        [Math]::Max(0,[Math]::Min(255,$g)),
        [Math]::Max(0,[Math]::Min(255,$b))
    )
}
function Hex([string]$h, [int]$a = 255) {
    $s = $h.TrimStart('#')
    return Col $a ([Convert]::ToInt32($s.Substring(0,2),16)) ([Convert]::ToInt32($s.Substring(2,2),16)) ([Convert]::ToInt32($s.Substring(4,2),16))
}
function Pt([double]$x, [double]$y) { return New-Object System.Drawing.PointF([float]$x, [float]$y) }
function SetupG([System.Drawing.Graphics]$g) {
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
}
function Glow([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rad, [System.Drawing.Color]$cIn, [System.Drawing.Color]$cOut) {
    if ($rad -lt 2.0) { return }
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddEllipse([float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
    $b = New-Object System.Drawing.Drawing2D.PathGradientBrush($p)
    $b.CenterColor = $cIn; $b.SurroundColors = [System.Drawing.Color[]]@($cOut)
    $g.FillEllipse($b, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
    $b.Dispose(); $p.Dispose()
}
function Draw-Glint([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rMain, [double]$rSub, [System.Drawing.Color]$glowCol, [int]$alpha = 255) {
    Glow $g $cx $cy ($rMain * 1.15) (Col ([int]($alpha * 0.65)) $glowCol.R $glowCol.G $glowCol.B) (Col 0 $glowCol.R $glowCol.G $glowCol.B)
    $pts = New-Object 'System.Drawing.PointF[]' 16
    for ($k = 0; $k -lt 16; $k++) {
        $ang = $k * [Math]::PI / 8.0
        $r = if ($k % 4 -eq 0) { $rMain } elseif ($k % 2 -eq 0) { $rSub } else { $rMain * 0.14 }
        $pts[$k] = Pt ($cx + [Math]::Cos($ang) * $r) ($cy + [Math]::Sin($ang) * $r)
    }
    $b = New-Object System.Drawing.SolidBrush((Col $alpha 255 248 242))
    $g.FillPolygon($b, $pts); $b.Dispose()
}
function Draw-RazorSlash([System.Drawing.Graphics]$g, [double]$x1, [double]$y1, [double]$x2, [double]$y2, [double]$w, [System.Drawing.Color]$edgeCol, [int]$alpha = 255) {
    $dx = $x2 - $x1; $dy = $y2 - $y1; $len = [Math]::Sqrt($dx*$dx + $dy*$dy)
    if ($len -lt 2.0) { return }
    $nx = -$dy / $len; $ny = $dx / $len; $mx = ($x1 + $x2) * 0.5; $my = ($y1 + $y2) * 0.5
    $outer = [System.Drawing.PointF[]]@( (Pt $x1 $y1), (Pt ($mx + $nx*$w) ($my + $ny*$w)), (Pt $x2 $y2), (Pt ($mx - $nx*$w) ($my - $ny*$w)) )
    $inner = [System.Drawing.PointF[]]@( (Pt ($x1+$dx*0.09) ($y1+$dy*0.09)), (Pt ($mx+$nx*$w*0.44) ($my+$ny*$w*0.44)), (Pt ($x2-$dx*0.09) ($y2-$dy*0.09)), (Pt ($mx-$nx*$w*0.44) ($my-$ny*$w*0.44)) )
    $bOut = New-Object System.Drawing.SolidBrush((Col $alpha $edgeCol.R $edgeCol.G $edgeCol.B))
    $bIn  = New-Object System.Drawing.SolidBrush((Col $alpha 255 248 242))
    $g.FillPolygon($bOut, $outer); $g.FillPolygon($bIn, $inner)
    $bOut.Dispose(); $bIn.Dispose()
}
function Draw-Crescent([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rad, [double]$thick, [double]$aStartDeg, [double]$aSweepDeg, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [int]$alpha = 255) {
    $steps = 22
    $outerPts = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    $innerPts = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    $corePts  = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    for ($i = 0; $i -le $steps; $i++) {
        $u = $i / [double]$steps
        $ang = ($aStartDeg + $u * $aSweepDeg) * [Math]::PI / 180.0
        $taper = [Math]::Sin($u * [Math]::PI)
        $outerPts[$i] = Pt ($cx + [Math]::Cos($ang) * ($rad + $thick * 0.48 * $taper)) ($cy + [Math]::Sin($ang) * ($rad + $thick * 0.48 * $taper))
        $innerPts[$steps - $i] = Pt ($cx + [Math]::Cos($ang) * ($rad - $thick * 0.86 * $taper)) ($cy + [Math]::Sin($ang) * ($rad - $thick * 0.86 * $taper))
        $corePts[$i] = Pt ($cx + [Math]::Cos($ang) * ($rad + $thick * 0.12 * $taper)) ($cy + [Math]::Sin($ang) * ($rad + $thick * 0.12 * $taper))
    }
    $poly = New-Object 'System.Drawing.PointF[]' (($steps + 1) * 2)
    [Array]::Copy($outerPts, 0, $poly, 0, $steps + 1); [Array]::Copy($innerPts, 0, $poly, $steps + 1, $steps + 1)
    $b1 = New-Object System.Drawing.SolidBrush((Col $alpha $c1.R $c1.G $c1.B))
    $g.FillPolygon($b1, $poly)
    $p2 = New-Object System.Drawing.Pen((Col $alpha $c2.R $c2.G $c2.B), [float]([Math]::Max(2.2, $thick * 0.25)))
    $p2.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $p2.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLines($p2, $corePts)
    $b1.Dispose(); $p2.Dispose()
}
function Draw-RunicSigil([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rx, [double]$ry, [double]$rot, [int]$points, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [int]$alpha = 255) {
    $p1 = New-Object System.Drawing.Pen((Col $alpha $c1.R $c1.G $c1.B), 4.0)
    $p2 = New-Object System.Drawing.Pen((Col ([int]($alpha * 0.88)) $c2.R $c2.G $c2.B), 2.0)
    $g.DrawEllipse($p1, [float]($cx - $rx), [float]($cy - $ry), [float]($rx * 2), [float]($ry * 2))
    $g.DrawEllipse($p2, [float]($cx - $rx * 0.85), [float]($cy - $ry * 0.85), [float]($rx * 1.7), [float]($ry * 1.7))
    for ($i = 0; $i -lt $points; $i++) {
        $a1 = $rot + ($i * 2.0 * [Math]::PI / $points)
        $a2 = $rot + ((($i + 2) % $points) * 2.0 * [Math]::PI / $points)
        $g.DrawLine($p2, [float]($cx + [Math]::Cos($a1) * $rx * 0.84), [float]($cy + [Math]::Sin($a1) * $ry * 0.84),
                         [float]($cx + [Math]::Cos($a2) * $rx * 0.84), [float]($cy + [Math]::Sin($a2) * $ry * 0.84))
    }
    for ($k = 0; $k -lt 12; $k++) {
        $a = $rot + $k * [Math]::PI / 6.0
        $g.DrawLine($p1, [float]($cx + [Math]::Cos($a) * $rx * 0.82), [float]($cy + [Math]::Sin($a) * $ry * 0.82),
                         [float]($cx + [Math]::Cos($a) * $rx * 1.09), [float]($cy + [Math]::Sin($a) * $ry * 1.09))
    }
    $p1.Dispose(); $p2.Dispose()
}

$N = 12

# 1. Summon Portal (12 x 256x256)
$bmp = New-Object System.Drawing.Bitmap((256*$N), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ffa838'; $c2 = Hex 'ffe6a4'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = [Math]::Sin($t * [Math]::PI); $a = [int]($env * 250)
    $cx = $f * 256.0 + 128.0; $cy = 138.0
    $r = 30 + $env * 82
    Glow $g $cx $cy ($r * 1.15) (Col ([int]($a*0.65)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-RunicSigil $g $cx ($cy + 34) $r ($r * 0.44) ($t * 3.8) 5 $c1 $c2 $a
    $pw = 24 + $env * 56
    $bP = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt $cx 12), (Pt $cx ($cy + 38)), (Col 0 $c1.R $c1.G $c1.B), (Col ([int]($a*0.85)) $c1.R $c1.G $c1.B))
    $g.FillRectangle($bP, [float]($cx - $pw*0.5), 14, [float]$pw, [float]($cy + 24)); $bP.Dispose()
    Draw-Glint $g $cx ($cy + 14) (28 * $env + 6) 11 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Summon Portal VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 2. Shockwave Slam (12 x 320x320)
$bmp = New-Object System.Drawing.Bitmap((320*$N), 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ff6c24'; $c2 = Hex 'ffe498'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.2) { $t/0.2 } else { 1.0 - ($t-0.2)/0.8 }; $a = [int]([Math]::Max(0,$env*252))
    $cx = $f * 320.0 + 160.0; $cy = 178.0; $r = 34 + $t * 118
    Glow $g $cx $cy ($r * 1.08) (Col ([int]($a*0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-RunicSigil $g $cx $cy $r ($r * 0.54) ($t * 1.6) 6 $c1 $c2 $a
    for ($k = 0; $k -lt 8; $k++) {
        $ang = $k * [Math]::PI / 4.0 + 0.2
        Draw-RazorSlash $g $cx $cy ($cx + [Math]::Cos($ang)*$r*1.12) ($cy + [Math]::Sin($ang)*$r*0.62) (10*$env+2) $c1 $a
    }
    $bEmb = New-Object System.Drawing.SolidBrush((Col $a $c2.R $c2.G $c2.B))
    for ($e = 0; $e -lt 10; $e++) {
        $ex = $cx + [Math]::Cos($e * 0.72) * ($r * 0.85)
        $ey = $cy - $t * (54 + ($e % 4) * 32)
        $g.FillEllipse($bEmb, [float]$ex, [float]$ey, 7, 7)
    }
    $bEmb.Dispose()
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Shockwave Slam VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 3. Heavy Cleave (12 x 384x320)
$bmp = New-Object System.Drawing.Bitmap((384*$N), 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ff4232'; $c2 = Hex 'ffe29c'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.2) { $t/0.2 } else { 1.0 - ($t-0.2)/0.8 }; $a = [int]([Math]::Max(0,$env*252))
    $cx = $f * 384.0 + 168.0; $cy = 160.0; $r = 88 + $t * 78
    Glow $g ($cx + 38) $cy ($r * 0.88) (Col ([int]($a*0.5)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-Crescent $g $cx $cy $r (42 * $env + 6) (-108 + $t * 36) 208 $c1 $c2 $a
    Draw-Crescent $g $cx $cy ($r * 0.74) (18 * $env + 3) (-92 + $t * 48) 172 $c2 $c1 ([int]($a*0.85))
    Draw-Glint $g ($cx + [Math]::Cos((-10+$t*36)*[Math]::PI/180)*$r) ($cy + [Math]::Sin((-10+$t*36)*[Math]::PI/180)*$r) (34*$env+6) 14 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Heavy Cleave VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 4. Armored Charge (12 x 320x224)
$bmp = New-Object System.Drawing.Bitmap((320*$N), 224, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ff5824'; $c2 = Hex 'ffe6a4'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.22) { $t/0.22 } else { 1.0 - ($t-0.22)/0.78 }; $a = [int]([Math]::Max(0,$env*252))
    $ox = $f * 320.0; $px = $ox + 92 + $t * 144; $cy = 112.0
    Glow $g ($px - 32) $cy (74*$env+18) (Col ([int]($a*0.58)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-Crescent $g ($px - 18) $cy (54 + $t * 32) (22*$env+4) -68 136 $c1 $c2 $a
    Draw-Crescent $g ($px - 44) $cy (38 + $t * 24) (12*$env+3) -62 124 $c2 $c1 ([int]($a*0.85))
    foreach ($dy in @(-44,-18,18,44)) {
        Draw-RazorSlash $g ($ox + 22) ($cy + $dy) ($px - 8) ($cy + $dy*0.42) (6*$env+1.5) $c1 $a
    }
    Draw-Glint $g $px $cy (30*$env+6) 12 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Armored Charge VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 5. Frost Nova (12 x 320x320)
$bmp = New-Object System.Drawing.Bitmap((320*$N), 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex '4cd4ff'; $c2 = Hex 'eefcff'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.22) { $t/0.22 } else { 1.0 - ($t-0.22)/0.78 }; $a = [int]([Math]::Max(0,$env*252))
    $cx = $f * 320.0 + 160.0; $cy = 160.0; $r = 30 + $t * 118
    Glow $g $cx $cy ($r * 1.1) (Col ([int]($a*0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-RunicSigil $g $cx $cy $r $r ($t * 2.1) 6 $c1 $c2 $a
    for ($k = 0; $k -lt 8; $k++) {
        $ang = $k * [Math]::PI / 4.0 + $t * 0.45
        Draw-RazorSlash $g ($cx + [Math]::Cos($ang)*$r*0.22) ($cy + [Math]::Sin($ang)*$r*0.22) ($cx + [Math]::Cos($ang)*$r*1.12) ($cy + [Math]::Sin($ang)*$r*1.12) (11*$env+2) $c1 $a
    }
    Draw-Glint $g $cx $cy (40*$env+8) 16 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Frost Nova VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 6. Necro Eruption (12 x 288x288)
$bmp = New-Object System.Drawing.Bitmap((288*$N), 288, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex '3ce88e'; $c2 = Hex 'e4fff0'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.25) { $t/0.25 } else { 1.0 - ($t-0.25)/0.75 }; $a = [int]([Math]::Max(0,$env*252))
    $cx = $f * 288.0 + 144.0; $cy = 198.0
    if ($t -lt 0.30) {
        $u = $t / 0.30; $sr = 28 + $u * 82
        Draw-RunicSigil $g $cx $cy $sr ($sr * 0.52) ($u * 1.8) 5 $c1 $c2 ([int](130 + $u * 120))
    } else {
        $u = ($t - 0.30) / 0.70; $pw = 66 * (1.0 - $u * 0.58) + 10
        $bP = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt $cx 12), (Pt $cx ($cy + 14)), (Col 0 $c1.R $c1.G $c1.B), (Col $a $c1.R $c1.G $c1.B))
        $g.FillRectangle($bP, [float]($cx - $pw*0.5), 10, [float]$pw, [float]($cy + 4)); $bP.Dispose()
        $bC = New-Object System.Drawing.SolidBrush((Col ([int]($a*0.92)) 242 255 248))
        $g.FillRectangle($bC, [float]($cx - $pw*0.2), 18, [float]($pw*0.4), [float]($cy - 4)); $bC.Dispose()
        $rr = 48 + $u * 78
        Draw-RunicSigil $g $cx $cy $rr ($rr * 0.46) ($u * 1.5) 5 $c1 $c2 $a
        Draw-Glint $g $cx ($cy - 12) (34*$env+6) 14 $c2 $a
    }
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Necro Eruption VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 7. Venom Pool (12 x 288x288)
$bmp = New-Object System.Drawing.Bitmap((288*$N), 288, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex '72ec38'; $c2 = Hex 'e4ff98'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.22) { $t/0.22 } else { 1.0 - ($t-0.22)/0.78 }; $a = [int]([Math]::Max(0,$env*250))
    $cx = $f * 288.0 + 144.0; $cy = 178.0; $r = 32 + $t * 94
    Glow $g $cx $cy ($r * 1.15) (Col ([int]($a*0.62)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-RunicSigil $g $cx $cy $r ($r * 0.56) (-$t * 2.0) 6 $c1 $c2 $a
    $pBub = New-Object System.Drawing.Pen((Col $a $c2.R $c2.G $c2.B), 3.0)
    $bBub = New-Object System.Drawing.SolidBrush((Col ([int]($a*0.5)) $c1.R $c1.G $c1.B))
    for ($b = 0; $b -lt 7; $b++) {
        $bx = $cx + [Math]::Sin($b * 2.1 + $t) * ($r * 0.72)
        $by = $cy - $t * (32 + ($b % 3) * 34) + [Math]::Cos($b) * 14
        $br = 6 + ($b % 3) * 5
        $g.FillEllipse($bBub, [float]($bx-$br), [float]($by-$br), [float]($br*2), [float]($br*2))
        $g.DrawEllipse($pBub, [float]($bx-$br), [float]($by-$br), [float]($br*2), [float]($br*2))
    }
    $pBub.Dispose(); $bBub.Dispose()
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Venom Pool VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 8. Crimson Meteor (12 x 288x320)
$bmp = New-Object System.Drawing.Bitmap((288*$N), 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ff2848'; $c2 = Hex 'ffd678'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.28) { $t/0.28 } else { 1.0 - ($t-0.28)/0.72 }; $a = [int]([Math]::Max(0,$env*252))
    $cx = $f * 288.0 + 144.0; $cy = 232.0
    if ($t -lt 0.34) {
        $u = $t / 0.34
        $mx = $cx + (1.0 - $u) * 66; $my = $cy - (1.0 - $u) * 188
        Draw-RunicSigil $g $cx $cy (34 + $u * 76) (18 + $u * 40) ($u * 2.0) 5 $c1 $c2 ([int](120 + $u * 130))
        Draw-RazorSlash $g ($mx + 38) ($my - 76) $mx $my 18 $c1 245
        Draw-Glint $g $mx $my 32 14 $c2 255
    } else {
        $u = ($t - 0.34) / 0.66; $pw = 72 * (1.0 - $u * 0.6) + 10
        $bP = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt $cx 12), (Pt $cx ($cy + 16)), (Col 0 $c1.R $c1.G $c1.B), (Col $a $c1.R $c1.G $c1.B))
        $g.FillRectangle($bP, [float]($cx - $pw*0.5), 10, [float]$pw, [float]($cy + 6)); $bP.Dispose()
        $bC = New-Object System.Drawing.SolidBrush((Col ([int]($a*0.92)) 255 244 224))
        $g.FillRectangle($bC, [float]($cx - $pw*0.22), 18, [float]($pw*0.44), [float]($cy - 4)); $bC.Dispose()
        $rr = 46 + $u * 86
        Draw-RunicSigil $g $cx $cy $rr ($rr * 0.48) ($u * 1.5) 5 $c1 $c2 $a
        Draw-Glint $g $cx ($cy - 10) (42*$env+6) 18 $c2 $a
    }
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Crimson Meteor VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 9. Phantom Blink (12 x 256x256)
$bmp = New-Object System.Drawing.Bitmap((256*$N), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'c84eff'; $c2 = Hex 'ffc4f0'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = [Math]::Sin($t * [Math]::PI); $a = [int]($env * 252)
    $cx = $f * 256.0 + 128.0; $cy = 128.0; $r = 32 + $t * 78
    Glow $g $cx $cy ($r * 1.15) (Col ([int]($a*0.62)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-RunicSigil $g $cx $cy $r $r ($t * 3.2) 5 $c1 $c2 $a
    Draw-RazorSlash $g ($cx - $r) ($cy - $r * 0.65) ($cx + $r) ($cy + $r * 0.65) (14*$env+2) $c1 $a
    Draw-RazorSlash $g ($cx - $r) ($cy + $r * 0.65) ($cx + $r) ($cy - $r * 0.65) (14*$env+2) $c1 $a
    Draw-Glint $g $cx $cy (38*$env+6) 16 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Phantom Blink VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 10. Sniper Rail (12 x 384x160)
$bmp = New-Object System.Drawing.Bitmap((384*$N), 160, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); SetupG $g; $g.Clear([System.Drawing.Color]::Transparent)
$c1 = Hex 'ff6e30'; $c2 = Hex 'a4dcff'
for ($f = 0; $f -lt $N; $f++) {
    $t = $f / [double]($N - 1); $env = if ($t -lt 0.18) { $t/0.18 } else { 1.0 - ($t-0.18)/0.82 }; $a = [int]([Math]::Max(0,$env*252))
    $ox = $f * 384.0; $x0 = $ox + 22.0; $cy = 80.0; $len = 120 + $t * 238
    Glow $g ($x0 + 34) $cy (52*$env+12) (Col ([int]($a*0.62)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    Draw-Crescent $g ($x0 + 36) $cy (24 + $t * 36) (14*$env+3) -70 140 $c2 $c1 $a
    Draw-Crescent $g ($x0 + 82) $cy (18 + $t * 30) (10*$env+2) -65 130 $c1 $c2 ([int]($a*0.85))
    Draw-RazorSlash $g $x0 $cy ($x0 + $len) $cy (20*$env+3) $c1 $a
    Draw-Glint $g ($x0 + 26) $cy (34*$env+6) 14 $c2 $a
}
$g.Dispose(); $bmp.Save((Join-Path $outDir 'Sniper Rail VFX Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

Write-Output 'BOSS_SKILL_VFX_12F_OK'
