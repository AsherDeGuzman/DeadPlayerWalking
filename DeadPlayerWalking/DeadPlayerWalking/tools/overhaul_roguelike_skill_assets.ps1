# Overhauls all 48 Class Skill Icons (256x256), 48 10-frame Skill VFX Sheets (2560x256),
# 4 Class Emblems, and Gacha Frames/Banner/Portal to match Dead Player Walking's
# authentic dark gothic roguelike aesthetic (like Rending Dash & Phantom Vault).

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = 'C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking'
$iconsDir = Join-Path $projectRoot 'ASSETS\SKILL ASSETS\ClassSkills\Icons'
$vfxDir = Join-Path $projectRoot 'ASSETS\SKILL ASSETS\ClassSkills\VFX'
$gachaDir = Join-Path $projectRoot 'ASSETS\UI ASSETS\Gacha'
$classesDir = Join-Path $projectRoot 'ASSETS\UI ASSETS\Classes'

foreach ($d in @($iconsDir, $vfxDir, $gachaDir, $classesDir)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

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
    $b.CenterColor = $cIn
    $b.SurroundColors = [System.Drawing.Color[]]@($cOut)
    $g.FillEllipse($b, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
    $b.Dispose(); $p.Dispose()
}

# Sharp roguelike 4/8-point starburst glint (just like Rending Dash & Phantom Vault!)
function Draw-Glint([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rMain, [double]$rSub, [System.Drawing.Color]$glowCol, [int]$alpha = 255) {
    Glow $g $cx $cy ($rMain * 1.15) (Col ([int]($alpha * 0.65)) $glowCol.R $glowCol.G $glowCol.B) (Col 0 $glowCol.R $glowCol.G $glowCol.B)
    $pts = New-Object 'System.Drawing.PointF[]' 16
    for ($k = 0; $k -lt 16; $k++) {
        $ang = $k * [Math]::PI / 8.0
        $r = if ($k % 4 -eq 0) { $rMain } elseif ($k % 2 -eq 0) { $rSub } else { $rMain * 0.14 }
        $pts[$k] = Pt ($cx + [Math]::Cos($ang) * $r) ($cy + [Math]::Sin($ang) * $r)
    }
    $b = New-Object System.Drawing.SolidBrush((Col $alpha 255 248 242))
    $g.FillPolygon($b, $pts)
    $b.Dispose()
}

# Tapered razor slash diamond (from (x1,y1) to (x2,y2) with width w)
function Draw-RazorSlash([System.Drawing.Graphics]$g, [double]$x1, [double]$y1, [double]$x2, [double]$y2, [double]$w, [System.Drawing.Color]$edgeCol, [int]$alpha = 255) {
    $dx = $x2 - $x1; $dy = $y2 - $y1
    $len = [Math]::Sqrt($dx*$dx + $dy*$dy)
    if ($len -lt 2.0) { return }
    $nx = -$dy / $len; $ny = $dx / $len
    $mx = ($x1 + $x2) * 0.5; $my = ($y1 + $y2) * 0.5
    $outer = [System.Drawing.PointF[]]@(
        (Pt $x1 $y1),
        (Pt ($mx + $nx * $w) ($my + $ny * $w)),
        (Pt $x2 $y2),
        (Pt ($mx - $nx * $w) ($my - $ny * $w))
    )
    $inner = [System.Drawing.PointF[]]@(
        (Pt ($x1 + $dx*0.10) ($y1 + $dy*0.10)),
        (Pt ($mx + $nx * $w * 0.42) ($my + $ny * $w * 0.42)),
        (Pt ($x2 - $dx*0.10) ($y2 - $dy*0.10)),
        (Pt ($mx - $nx * $w * 0.42) ($my - $ny * $w * 0.42))
    )
    $bOut = New-Object System.Drawing.SolidBrush((Col $alpha $edgeCol.R $edgeCol.G $edgeCol.B))
    $bIn  = New-Object System.Drawing.SolidBrush((Col $alpha 255 246 244))
    $g.FillPolygon($bOut, $outer)
    $g.FillPolygon($bIn, $inner)
    $bOut.Dispose(); $bIn.Dispose()
}

# Razor crescent arc (filled tapering crescent with bright inner ridge!)
function Draw-Crescent([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rad, [double]$thick, [double]$aStartDeg, [double]$aSweepDeg, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [int]$alpha = 255) {
    $steps = 20
    $outerPts = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    $innerPts = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    $corePts  = New-Object 'System.Drawing.PointF[]' ($steps + 1)
    for ($i = 0; $i -le $steps; $i++) {
        $u = $i / [double]$steps
        $ang = ($aStartDeg + $u * $aSweepDeg) * [Math]::PI / 180.0
        $taper = [Math]::Sin($u * [Math]::PI)
        $rOut = $rad + $thick * 0.45 * $taper
        $rIn  = $rad - $thick * 0.85 * $taper
        $rMid = $rad + $thick * 0.12 * $taper
        $outerPts[$i] = Pt ($cx + [Math]::Cos($ang) * $rOut) ($cy + [Math]::Sin($ang) * $rOut)
        $innerPts[$steps - $i] = Pt ($cx + [Math]::Cos($ang) * $rIn) ($cy + [Math]::Sin($ang) * $rIn)
        $corePts[$i]  = Pt ($cx + [Math]::Cos($ang) * $rMid) ($cy + [Math]::Sin($ang) * $rMid)
    }
    $poly = New-Object 'System.Drawing.PointF[]' (($steps + 1) * 2)
    [Array]::Copy($outerPts, 0, $poly, 0, $steps + 1)
    [Array]::Copy($innerPts, 0, $poly, $steps + 1, $steps + 1)
    $b1 = New-Object System.Drawing.SolidBrush((Col $alpha $c1.R $c1.G $c1.B))
    $g.FillPolygon($b1, $poly)
    $p2 = New-Object System.Drawing.Pen((Col $alpha $c2.R $c2.G $c2.B), [float]([Math]::Max(2.0, $thick * 0.24)))
    $p2.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $p2.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLines($p2, $corePts)
    $b1.Dispose(); $p2.Dispose()
}

# Runic sigil circle with radial ticks & inscribed star (matching Boss Sigil Burst!)
function Draw-RunicSigil([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rx, [double]$ry, [double]$rot, [int]$points, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [int]$alpha = 255) {
    $p1 = New-Object System.Drawing.Pen((Col $alpha $c1.R $c1.G $c1.B), 3.4)
    $p2 = New-Object System.Drawing.Pen((Col ([int]($alpha * 0.85)) $c2.R $c2.G $c2.B), 1.8)
    $g.DrawEllipse($p1, [float]($cx - $rx), [float]($cy - $ry), [float]($rx * 2), [float]($ry * 2))
    $g.DrawEllipse($p2, [float]($cx - $rx * 0.86), [float]($cy - $ry * 0.86), [float]($rx * 1.72), [float]($ry * 1.72))
    # Inscribed star lines
    for ($i = 0; $i -lt $points; $i++) {
        $a1 = $rot + ($i * 2.0 * [Math]::PI / $points)
        $a2 = $rot + ((($i + 2) % $points) * 2.0 * [Math]::PI / $points)
        $g.DrawLine($p2, [float]($cx + [Math]::Cos($a1) * $rx * 0.85), [float]($cy + [Math]::Sin($a1) * $ry * 0.85),
                         [float]($cx + [Math]::Cos($a2) * $rx * 0.85), [float]($cy + [Math]::Sin($a2) * $ry * 0.85))
    }
    # Radial sigil ticks
    for ($t = 0; $t -lt 10; $t++) {
        $a = $rot + $t * [Math]::PI / 5.0
        $g.DrawLine($p1, [float]($cx + [Math]::Cos($a) * $rx * 0.84), [float]($cy + [Math]::Sin($a) * $ry * 0.84),
                         [float]($cx + [Math]::Cos($a) * $rx * 1.07), [float]($cy + [Math]::Sin($a) * $ry * 1.07))
    }
    $p1.Dispose(); $p2.Dispose()
}

# Detailed Roguelike Weapon Drawing Helpers (drawn into centered/rotated coordinate space)
function Draw-GothicSword([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$deg, [double]$scale, [System.Drawing.Color]$edgeGlow) {
    $st = $g.Save()
    $g.TranslateTransform([float]$cx, [float]$cy)
    $g.RotateTransform([float]$deg)
    $g.ScaleTransform([float]$scale, [float]$scale)

    # Blade steel gradient
    $blade = [System.Drawing.PointF[]]@(
        (Pt 0 -86), (Pt 12 -64), (Pt 11 26), (Pt -11 26), (Pt -12 -64)
    )
    $bBlade = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt -12 -86), (Pt 12 26), (Hex 'f0f4fa'), (Hex '7d8b9e'))
    $g.FillPolygon($bBlade, $blade)
    $pEdge = New-Object System.Drawing.Pen($edgeGlow, 2.8)
    $g.DrawPolygon($pEdge, $blade)
    # Fuller line down center of blade
    $pFull = New-Object System.Drawing.Pen((Hex '505c6e' 180), 2.0)
    $g.DrawLine($pFull, 0, -56, 0, 20)
    # Brass crossguard
    $bGold = New-Object System.Drawing.SolidBrush((Hex 'd4b072'))
    $g.FillRectangle($bGold, -28, 22, 56, 11)
    $pGold = New-Object System.Drawing.Pen((Hex '6b4a24'), 1.8)
    $g.DrawRectangle($pGold, -28, 22, 56, 11)
    # Leather grip + pommel
    $bGrip = New-Object System.Drawing.SolidBrush((Hex '5c1b22'))
    $g.FillRectangle($bGrip, -6, 33, 12, 32)
    $g.FillEllipse($bGold, -10, 62, 20, 16)

    $bBlade.Dispose(); $pEdge.Dispose(); $pFull.Dispose(); $bGold.Dispose(); $pGold.Dispose(); $bGrip.Dispose()
    $g.Restore($st)
}

function Draw-GothicCrossbow([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$deg, [double]$scale, [System.Drawing.Color]$boltCol) {
    $st = $g.Save()
    $g.TranslateTransform([float]$cx, [float]$cy)
    $g.RotateTransform([float]$deg)
    $g.ScaleTransform([float]$scale, [float]$scale)

    # Curved bow limbs
    $pLimb = New-Object System.Drawing.Pen((Hex 'c9a679'), 10.0)
    $pLimb.StartCap = [System.Drawing.Drawing2D.LineCap]::Flat; $pLimb.EndCap = [System.Drawing.Drawing2D.LineCap]::Flat
    $g.DrawArc($pLimb, -28, -58, 72, 116, -68, 136)
    $pTrim = New-Object System.Drawing.Pen($boltCol, 3.0)
    $g.DrawArc($pTrim, -26, -54, 68, 108, -64, 128)
    # Bowstring
    $pStr = New-Object System.Drawing.Pen((Col 210 $boltCol.R $boltCol.G $boltCol.B), 2.2)
    $g.DrawLine($pStr, 22, -52, -32, 0)
    $g.DrawLine($pStr, 22, 52, -32, 0)
    # Wooden stock
    $bWood = New-Object System.Drawing.SolidBrush((Hex '7d503a'))
    $g.FillRectangle($bWood, -58, -7, 102, 14)
    $pWood = New-Object System.Drawing.Pen((Hex '382016'), 1.8)
    $g.DrawRectangle($pWood, -58, -7, 102, 14)
    # Glowing loaded bolt
    Draw-RazorSlash $g -40 0 68 0 6.5 $boltCol 255

    $pLimb.Dispose(); $pTrim.Dispose(); $pStr.Dispose(); $bWood.Dispose(); $pWood.Dispose()
    $g.Restore($st)
}

function Draw-GothicShield([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$scale, [System.Drawing.Color]$accentCol) {
    $st = $g.Save()
    $g.TranslateTransform([float]$cx, [float]$cy)
    $g.ScaleTransform([float]$scale, [float]$scale)

    $sh = [System.Drawing.PointF[]]@(
        (Pt 0 -66), (Pt 52 -46), (Pt 44 18), (Pt 0 68), (Pt -44 18), (Pt -52 -46)
    )
    $bMetal = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt -52 -66), (Pt 52 68), (Hex '5a6472'), (Hex '20242c'))
    $g.FillPolygon($bMetal, $sh)
    $pRim = New-Object System.Drawing.Pen((Hex 'd6ae68'), 5.5)
    $g.DrawPolygon($pRim, $sh)
    $pGlow = New-Object System.Drawing.Pen($accentCol, 2.2)
    $g.DrawPolygon($pGlow, $sh)
    # Raised cross crest & central boss
    $bCrest = New-Object System.Drawing.SolidBrush((Hex 'd6ae68'))
    $g.FillRectangle($bCrest, -5, -46, 10, 92)
    $g.FillRectangle($bCrest, -34, -12, 68, 10)
    $g.FillEllipse((New-Object System.Drawing.SolidBrush($accentCol)), -12, -16, 24, 24)
    $g.FillEllipse((New-Object System.Drawing.SolidBrush((Hex 'fff6dc'))), -6, -10, 12, 12)

    $bMetal.Dispose(); $pRim.Dispose(); $pGlow.Dispose(); $bCrest.Dispose()
    $g.Restore($st)
}

function Draw-GothicHammer([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$deg, [double]$scale, [System.Drawing.Color]$accentCol) {
    $st = $g.Save()
    $g.TranslateTransform([float]$cx, [float]$cy)
    $g.RotateTransform([float]$deg)
    $g.ScaleTransform([float]$scale, [float]$scale)

    # Shaft
    $bShaft = New-Object System.Drawing.SolidBrush((Hex '6c4832'))
    $g.FillRectangle($bShaft, -6, -34, 12, 102)
    # Iron warhammer head
    $head = [System.Drawing.PointF[]]@(
        (Pt -42 -62), (Pt 42 -62), (Pt 48 -42), (Pt 42 -22), (Pt -42 -22), (Pt -48 -42)
    )
    $bHead = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt -48 -62), (Pt 48 -22), (Hex '9ca6b4'), (Hex '3a404a'))
    $g.FillPolygon($bHead, $head)
    $pTrim = New-Object System.Drawing.Pen((Hex 'd6ae68'), 3.2)
    $g.DrawPolygon($pTrim, $head)
    $pRune = New-Object System.Drawing.Pen($accentCol, 2.5)
    $g.DrawLine($pRune, -24, -42, 24, -42)
    $g.DrawLine($pRune, 0, -54, 0, -30)

    $bShaft.Dispose(); $bHead.Dispose(); $pTrim.Dispose(); $pRune.Dispose()
    $g.Restore($st)
}

function Draw-GothicStaff([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$deg, [double]$scale, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2) {
    $st = $g.Save()
    $g.TranslateTransform([float]$cx, [float]$cy)
    $g.RotateTransform([float]$deg)
    $g.ScaleTransform([float]$scale, [float]$scale)

    # Twisted darkwood staff
    $pWood = New-Object System.Drawing.Pen((Hex '5e3c4c'), 9.0)
    $pWood.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $pWood.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($pWood, 0, -24, 0, 74)
    $pGold = New-Object System.Drawing.Pen((Hex 'd6b274'), 3.2)
    $g.DrawArc($pGold, -26, -74, 52, 56, 15, 150)
    $g.DrawArc($pGold, -22, -70, 44, 48, 200, 140)
    # Floating crystal orb inside cradle
    Glow $g 0 -46 36 (Col 185 $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
    $orb = [System.Drawing.PointF[]]@( (Pt 0 -68), (Pt 16 -46), (Pt 0 -24), (Pt -16 -46) )
    $g.FillPolygon((New-Object System.Drawing.SolidBrush($c1)), $orb)
    $orbIn = [System.Drawing.PointF[]]@( (Pt 0 -60), (Pt 8 -46), (Pt 0 -32), (Pt -8 -46) )
    $g.FillPolygon((New-Object System.Drawing.SolidBrush($c2)), $orbIn)

    $pWood.Dispose(); $pGold.Dispose()
    $g.Restore($st)
}

# Authentic dark roguelike frame (black outer gutter + weathered metallic frame + thin inner accent rule + 4 round corner rivets!)
$rarityFrames = @{
    'common'    = @{ rim = '8c7868'; inner = '6e7f94'; rivet = 'c8b8a2' }
    'rare'      = @{ rim = '7698b8'; inner = '48a8e8'; rivet = 'cce8ff' }
    'epic'      = @{ rim = '9a72b8'; inner = 'c45eff'; rivet = 'ebd2ff' }
    'legendary' = @{ rim = 'c89c52'; inner = 'ffd054'; rivet = 'fff0b8' }
}
$classBgs = @{
    'swordsman' = @{ bg = '160509'; mid = '2c0a12' }
    'marksman'  = @{ bg = '051411'; mid = '0b2822' }
    'tank'      = @{ bg = '161007'; mid = '2b1f0e' }
    'mage'      = @{ bg = '0e071a'; mid = '1f0f36' }
}

$skills = @(
    # SWORDSMAN
    @{ id='sw_rending_dash';     cls='swordsman'; rar='common';    c1='ff2a4d'; c2='ffd6dc'; shape='dash_slash';       seed=1 },
    @{ id='sw_crescent_arc';     cls='swordsman'; rar='common';    c1='ff5442'; c2='ffe4b0'; shape='cleave_arc';       seed=2 },
    @{ id='sw_pommel_strike';    cls='swordsman'; rar='common';    c1='e89c44'; c2='fff0c4'; shape='slam_stun';        seed=3 },
    @{ id='sw_blade_flurry';     cls='swordsman'; rar='common';    c1='ff4068'; c2='ffe0e6'; shape='cone_blast';       seed=4 },
    @{ id='sw_spinning_blade';   cls='swordsman'; rar='rare';      c1='ff2e48'; c2='ffa8b8'; shape='spin_aoe';         seed=5 },
    @{ id='sw_crimson_wave';     cls='swordsman'; rar='rare';      c1='e81e42'; c2='ff9e82'; shape='projectile_pierce';seed=6 },
    @{ id='sw_iron_parry';       cls='swordsman'; rar='rare';      c1='b8cce0'; c2='ff5c74'; shape='shield_buff';      seed=7 },
    @{ id='sw_ground_impact';    cls='swordsman'; rar='rare';      c1='ff6428'; c2='ffe088'; shape='slam_stun';        seed=8 },
    @{ id='sw_phantom_step';     cls='swordsman'; rar='epic';      c1='d83084'; c2='ffa8d8'; shape='blink_strike';     seed=9 },
    @{ id='sw_blood_tempest';    cls='swordsman'; rar='epic';      c1='cc1636'; c2='ff728c'; shape='nova_ring';        seed=10 },
    @{ id='sw_executioner_edge'; cls='swordsman'; rar='epic';      c1='ff243c'; c2='ffd47c'; shape='cleave_arc';       seed=11 },
    @{ id='sw_heaven_splitter';  cls='swordsman'; rar='legendary'; c1='ff9e22'; c2='fff4b8'; shape='meteor_aoe';       seed=12 },

    # MARKSMAN
    @{ id='mk_phantom_vault';    cls='marksman';  rar='common';    c1='32e8ad'; c2='d0fff0'; shape='dash_back_volley'; seed=13 },
    @{ id='mk_piercing_bolt';    cls='marksman';  rar='common';    c1='42d0ff'; c2='dcf8ff'; shape='projectile_pierce';seed=14 },
    @{ id='mk_quick_volley';     cls='marksman';  rar='common';    c1='4ee494'; c2='dcffe8'; shape='projectile_volley';seed=15 },
    @{ id='mk_caltrop_trap';     cls='marksman';  rar='common';    c1='b8c468'; c2='f4f8c4'; shape='slam_stun';        seed=16 },
    @{ id='mk_shadow_shot';      cls='marksman';  rar='rare';      c1='9046ff'; c2='54f0e4'; shape='projectile_pierce';seed=17 },
    @{ id='mk_frost_arrow';      cls='marksman';  rar='rare';      c1='4ccfff'; c2='e8fcff'; shape='meteor_aoe';       seed=18 },
    @{ id='mk_ricochet_shot';    cls='marksman';  rar='rare';      c1='f0d444'; c2='72f0ff'; shape='chain_arc';        seed=19 },
    @{ id='mk_hawks_eye';        cls='marksman';  rar='rare';      c1='68ff98'; c2='fff0a4'; shape='warcry_buff';      seed=20 },
    @{ id='mk_arrow_rain';       cls='marksman';  rar='epic';      c1='32dca4'; c2='c0ffec'; shape='meteor_aoe';       seed=21 },
    @{ id='mk_venom_salvo';      cls='marksman';  rar='epic';      c1='72e42c'; c2='dcff90'; shape='projectile_volley';seed=22 },
    @{ id='mk_ghost_snipe';      cls='marksman';  rar='epic';      c1='a460ff'; c2='88ffe8'; shape='blink_strike';     seed=23 },
    @{ id='mk_starfall_barrage'; cls='marksman';  rar='legendary'; c1='ffd444'; c2='76fff0'; shape='nova_ring';        seed=24 },

    # TANK
    @{ id='tk_shield_bash';      cls='tank';      rar='common';    c1='e4a434'; c2='fff0b4'; shape='slam_stun';        seed=25 },
    @{ id='tk_iron_bulwark';     cls='tank';      rar='common';    c1='d4aa52'; c2='fff6d0'; shape='shield_buff';      seed=26 },
    @{ id='tk_bull_charge';      cls='tank';      rar='common';    c1='ff842c'; c2='ffe0a4'; shape='dash_slash';       seed=27 },
    @{ id='tk_sweep_cleave';     cls='tank';      rar='common';    c1='c8944c'; c2='fae6b8'; shape='cleave_arc';       seed=28 },
    @{ id='tk_quake_stomp';      cls='tank';      rar='rare';      c1='e87224'; c2='ffd680'; shape='spin_aoe';         seed=29 },
    @{ id='tk_gravity_pull';     cls='tank';      rar='rare';      c1='c85234'; c2='ffb480'; shape='pull_vortex';      seed=30 },
    @{ id='tk_fortify_roar';     cls='tank';      rar='rare';      c1='f0bc44'; c2='c0ffa0'; shape='heal_aura';        seed=31 },
    @{ id='tk_anvil_throw';      cls='tank';      rar='rare';      c1='b4c2d4'; c2='ffc86c'; shape='projectile_pierce';seed=32 },
    @{ id='tk_aegis_nova';       cls='tank';      rar='epic';      c1='ffce44'; c2='fff8d0'; shape='nova_ring';        seed=33 },
    @{ id='tk_titan_leap';       cls='tank';      rar='epic';      c1='ff6224'; c2='ffe490'; shape='blink_strike';     seed=34 },
    @{ id='tk_juggernaut_spin';  cls='tank';      rar='epic';      c1='ff982c'; c2='ffeca8'; shape='spin_aoe';         seed=35 },
    @{ id='tk_citadel_judgment'; cls='tank';      rar='legendary'; c1='ffdc4c'; c2='ffffff'; shape='meteor_aoe';       seed=36 },

    # MAGE
    @{ id='mg_arcane_bolt';      cls='mage';      rar='common';    c1='a452ff'; c2='e8d0ff'; shape='projectile_pierce';seed=37 },
    @{ id='mg_frost_nova';       cls='mage';      rar='common';    c1='42ccff'; c2='e4faff'; shape='spin_aoe';         seed=38 },
    @{ id='mg_fireball';         cls='mage';      rar='common';    c1='ff5220'; c2='ffe480'; shape='meteor_aoe';       seed=39 },
    @{ id='mg_phase_blink';      cls='mage';      rar='common';    c1='845cff'; c2='78f0ff'; shape='blink_strike';     seed=40 },
    @{ id='mg_chain_lightning';  cls='mage';      rar='rare';      c1='44d4ff'; c2='fff6a0'; shape='chain_arc';        seed=41 },
    @{ id='mg_mana_barrier';     cls='mage';      rar='rare';      c1='5e94ff'; c2='d4f2ff'; shape='shield_buff';      seed=42 },
    @{ id='mg_void_vortex';      cls='mage';      rar='rare';      c1='8e24e8'; c2='ff7cd8'; shape='pull_vortex';      seed=43 },
    @{ id='mg_prism_fan';        cls='mage';      rar='rare';      c1='cc64ff'; c2='78f8ff'; shape='projectile_volley';seed=44 },
    @{ id='mg_meteor_shower';    cls='mage';      rar='epic';      c1='ff3624'; c2='ffd46c'; shape='meteor_aoe';       seed=45 },
    @{ id='mg_glacial_spire';    cls='mage';      rar='epic';      c1='2ab4ff'; c2='dcfaff'; shape='cone_blast';       seed=46 },
    @{ id='mg_soul_siphon';      cls='mage';      rar='epic';      c1='c834a4'; c2='78ffc8'; shape='heal_aura';        seed=47 },
    @{ id='mg_astral_cataclysm'; cls='mage';      rar='legendary'; c1='d662ff'; c2='ffec80'; shape='nova_ring';        seed=48 }
)

# ---------------------------------------------------------------------------
# 1. OVERHAUL ALL 48 SKILL ICONS (256x256 dark gothic roguelike artwork!)
# ---------------------------------------------------------------------------
function Render-RoguelikeIcon($sk) {
    $S = 256
    $bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    SetupG $g
    $g.Clear((Hex '060508'))

    $cbg = $classBgs[$sk.cls]
    $rf  = $rarityFrames[$sk.rar]
    $c1  = Hex $sk.c1 255
    $c2  = Hex $sk.c2 255

    # Dark vignette dungeon background inside frame
    $bBg = New-Object System.Drawing.SolidBrush((Hex $cbg.bg))
    $g.FillRectangle($bBg, 14, 14, $S - 28, $S - 28)
    $bBg.Dispose()
    Glow $g 138 118 118 (Hex $cbg.mid 220) (Hex $cbg.bg 0)
    Glow $g 128 128 96  (Col 115 $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)

    # Diagonal roguelike speed lines in background (like Rending Dash!)
    $pSpeed = New-Object System.Drawing.Pen((Col 72 $c1.R $c1.G $c1.B), 3.0)
    for ($l = 0; $l -lt 7; $l++) {
        $ly = 56 + $l * 24
        $g.DrawLine($pSpeed, 28, [float]$ly, [float](148 + ($l % 3) * 24), [float]($ly - 28))
    }
    $pSpeed.Dispose()

    # Compose authentic dark-fantasy weapon/spell centerpiece per skill shape & class!
    switch ($sk.shape) {
        'dash_slash' {
            Draw-RazorSlash $g 42 198 208 62 15.0 $c1 240
            Draw-RazorSlash $g 52 68 206 196 13.0 $c1 240
            if ($sk.cls -eq 'tank') {
                Draw-GothicShield $g 132 132 1.15 $c1
            } else {
                Draw-GothicSword $g 132 132 42 1.12 $c1
            }
            Draw-Glint $g 164 114 38 16 $c1 255
        }
        'cleave_arc' {
            Draw-Crescent $g 128 134 80 28 -140 215 $c1 $c2 245
            if ($sk.cls -eq 'tank') {
                Draw-GothicHammer $g 122 132 34 1.10 $c1
            } else {
                Draw-GothicSword $g 118 138 36 1.08 $c1
            }
            Draw-Glint $g 186 78 32 14 $c1 255
        }
        'spin_aoe' {
            Draw-Crescent $g 128 128 76 22 -30 145 $c1 $c2 235
            Draw-Crescent $g 128 128 76 22 150 145 $c1 $c2 235
            if ($sk.cls -eq 'mage') {
                Draw-RunicSigil $g 128 128 66 66 0.3 6 $c1 $c2 230
                Draw-Glint $g 128 128 42 18 $c1 255
            } elseif ($sk.cls -eq 'tank') {
                Draw-GothicHammer $g 128 128 -25 1.05 $c1
                Draw-Glint $g 128 128 32 14 $c2 240
            } else {
                Draw-GothicSword $g 128 128 45 1.02 $c1
                Draw-GothicSword $g 128 128 -45 0.92 $c2
                Draw-Glint $g 128 128 34 14 $c1 255
            }
        }
        'slam_stun' {
            # Ground shockwave ellipses (like Ground Impact upgrade icon!)
            $pRing1 = New-Object System.Drawing.Pen($c2, 6.0)
            $pRing2 = New-Object System.Drawing.Pen($c1, 5.0)
            $g.DrawEllipse($pRing1, 36, 162, 184, 52)
            $g.DrawEllipse($pRing2, 62, 172, 132, 32)
            $pRing1.Dispose(); $pRing2.Dispose()
            if ($sk.cls -eq 'tank') {
                Draw-GothicShield $g 128 110 1.02 $c1
            } elseif ($sk.cls -eq 'marksman') {
                Draw-RazorSlash $g 78 164 178 198 8 $c1 240
                Draw-RazorSlash $g 178 164 78 198 8 $c1 240
                Draw-Glint $g 128 122 44 20 $c1 255
            } else {
                Draw-GothicSword $g 128 108 180 1.05 $c1
            }
            Draw-Glint $g 128 186 28 12 $c2 250
        }
        'projectile_pierce' {
            $pOval = New-Object System.Drawing.Pen($c1, 5.0)
            $g.DrawEllipse($pOval, 34, 62, 54, 132)
            $pOval.Dispose()
            if ($sk.cls -eq 'marksman') {
                Draw-GothicCrossbow $g 122 128 0 1.15 $c1
            } elseif ($sk.cls -eq 'mage') {
                Draw-GothicStaff $g 86 144 28 1.02 $c1 $c2
                Draw-RazorSlash $g 98 118 228 62 14 $c1 250
            } elseif ($sk.cls -eq 'tank') {
                Draw-GothicHammer $g 138 118 45 1.12 $c1
                Draw-RazorSlash $g 34 196 196 58 10 $c1 235
            } else {
                Draw-GothicSword $g 100 144 45 1.02 $c1
                Draw-Crescent $g 144 114 66 24 -75 150 $c1 $c2 250
            }
            Draw-Glint $g 198 128 34 15 $c1 255
        }
        'projectile_volley' {
            if ($sk.cls -eq 'mage') {
                Draw-GothicStaff $g 78 156 26 1.0 $c1 $c2
            } else {
                Draw-GothicCrossbow $g 92 128 0 1.0 $c1
            }
            foreach ($ang in @(-26, -12, 0, 12, 26)) {
                $r = $ang * [Math]::PI / 180.0
                Draw-RazorSlash $g 84 128 (84 + [Math]::Cos($r)*142) (128 + [Math]::Sin($r)*142) 6.5 $c1 245
            }
            Draw-Glint $g 188 128 30 13 $c2 250
        }
        'dash_back_volley' {
            $pPort1 = New-Object System.Drawing.Pen($c1, 6.0)
            $pPort2 = New-Object System.Drawing.Pen((Hex '70827c'), 3.0)
            $g.DrawEllipse($pPort1, 34, 52, 62, 152)
            $g.DrawEllipse($pPort2, 46, 68, 38, 120)
            $pPort1.Dispose(); $pPort2.Dispose()
            Draw-GothicCrossbow $g 132 128 0 1.12 $c1
            Draw-RazorSlash $g 78 128 220 72 9.0 $c1 240
            Draw-RazorSlash $g 78 128 220 184 9.0 $c1 240
            Draw-Glint $g 196 128 36 16 $c1 255
        }
        'shield_buff' {
            Draw-RunicSigil $g 128 128 92 92 0.15 6 $c1 $c2 185
            if ($sk.cls -eq 'mage') {
                Draw-GothicStaff $g 128 136 0 1.05 $c1 $c2
            } elseif ($sk.cls -eq 'swordsman') {
                Draw-GothicSword $g 128 132 28 1.05 $c1
                Draw-Crescent $g 128 128 74 18 -120 240 $c2 $c1 220
            } else {
                Draw-GothicShield $g 128 128 1.25 $c1
            }
            Draw-Glint $g 128 102 32 14 $c2 245
        }
        'warcry_buff' {
            Draw-RunicSigil $g 128 128 84 84 0.3 8 $c1 $c2 230
            if ($sk.cls -eq 'marksman') {
                Draw-GothicCrossbow $g 128 136 -30 1.05 $c1
            }
            Draw-Glint $g 128 128 48 22 $c1 255
        }
        'blink_strike' {
            Draw-RazorSlash $g 34 202 126 112 10 $c2 225
            Draw-RazorSlash $g 102 146 218 44 16 $c1 250
            Draw-RazorSlash $g 126 52 214 148 11 $c1 235
            if ($sk.cls -eq 'mage') {
                Draw-RunicSigil $g 128 128 72 72 0.4 5 $c1 $c2 210
            } elseif ($sk.cls -eq 'tank') {
                Draw-GothicHammer $g 146 112 40 1.05 $c1
            } elseif ($sk.cls -eq 'marksman') {
                Draw-GothicCrossbow $g 138 124 -25 1.05 $c1
            } else {
                Draw-GothicSword $g 142 118 42 1.08 $c1
            }
            Draw-Glint $g 184 74 36 16 $c2 255
        }
        'nova_ring' {
            Draw-RunicSigil $g 128 128 88 88 0.2 8 $c1 $c2 240
            for ($k = 0; $k -lt 8; $k++) {
                $a = $k * [Math]::PI / 4.0
                Draw-RazorSlash $g (128 + [Math]::Cos($a)*22) (128 + [Math]::Sin($a)*22) (128 + [Math]::Cos($a)*96) (128 + [Math]::Sin($a)*96) 7.5 $c1 240
            }
            if ($sk.cls -eq 'tank') { Draw-GothicShield $g 128 128 0.86 $c1 }
            elseif ($sk.cls -eq 'swordsman') { Draw-GothicSword $g 128 128 0 0.96 $c1 }
            Draw-Glint $g 128 128 46 20 $c2 255
        }
        'meteor_aoe' {
            # Vertical light pillar + ground sigil (matching Boss Sigil Burst!)
            $bPil = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt 128 24), (Pt 128 192), (Col 20 $c1.R $c1.G $c1.B), (Col 215 $c1.R $c1.G $c1.B))
            $g.FillRectangle($bPil, 96, 26, 64, 160)
            $bPil.Dispose()
            $bCore = New-Object System.Drawing.SolidBrush((Col 210 255 246 232))
            $g.FillRectangle($bCore, 114, 34, 28, 152)
            $bCore.Dispose()
            Draw-RunicSigil $g 128 182 86 30 0.2 5 $c1 $c2 245
            if ($sk.cls -eq 'swordsman') { Draw-GothicSword $g 128 112 180 1.05 $c2 }
            elseif ($sk.cls -eq 'tank') { Draw-GothicHammer $g 128 112 180 1.02 $c2 }
            Draw-Glint $g 128 176 40 16 $c1 255
        }
        'chain_arc' {
            $pts = [System.Drawing.PointF[]]@( (Pt 34 64), (Pt 98 92), (Pt 84 142), (Pt 164 114), (Pt 154 166), (Pt 222 192) )
            $pG = New-Object System.Drawing.Pen((Col 170 $c1.R $c1.G $c1.B), 14.0)
            $pC = New-Object System.Drawing.Pen((Hex 'fffcf0'), 4.5)
            $pG.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Miter; $pC.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Miter
            $g.DrawLines($pG, $pts); $g.DrawLines($pC, $pts)
            $pG.Dispose(); $pC.Dispose()
            Draw-Glint $g 98 92 26 11 $c1 245
            Draw-Glint $g 164 114 34 15 $c2 255
        }
        'cone_blast' {
            $cone = [System.Drawing.PointF[]]@( (Pt 36 128), (Pt 218 46), (Pt 218 210) )
            $bC = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt 36 128), (Pt 218 128), (Col 210 $c2.R $c2.G $c2.B), (Col 45 $c1.R $c1.G $c1.B))
            $g.FillPolygon($bC, $cone); $bC.Dispose()
            Draw-RazorSlash $g 40 128 216 66 9 $c1 245
            Draw-RazorSlash $g 40 128 224 128 11 $c1 255
            Draw-RazorSlash $g 40 128 216 190 9 $c1 245
            if ($sk.cls -eq 'swordsman') { Draw-GothicSword $g 82 146 58 0.96 $c1 }
            elseif ($sk.cls -eq 'mage') { Draw-GothicStaff $g 78 148 36 0.96 $c1 $c2 }
            Draw-Glint $g 158 128 32 14 $c2 250
        }
        'pull_vortex' {
            Draw-RunicSigil $g 128 128 88 88 0.5 6 $c1 $c2 225
            for ($a = 0; $a -lt 360; $a += 60) {
                Draw-Crescent $g 128 128 58 14 $a 55 $c1 $c2 230
            }
            $g.FillEllipse((New-Object System.Drawing.SolidBrush((Hex '0a0412'))), 96, 96, 64, 64)
            $pV = New-Object System.Drawing.Pen($c2, 4.0)
            $g.DrawEllipse($pV, 96, 96, 64, 64); $pV.Dispose()
            Draw-Glint $g 128 128 28 12 $c1 250
        }
        'heal_aura' {
            Draw-RunicSigil $g 128 128 84 84 0.0 6 $c2 $c1 215
            if ($sk.cls -eq 'mage') { Draw-GothicStaff $g 128 138 0 1.05 $c1 $c2 }
            else { Draw-GothicShield $g 128 130 1.02 $c2 }
            Draw-Glint $g 128 88 38 16 $c2 255
            Draw-Glint $g 76 168 18 8 $c1 220
            Draw-Glint $g 182 162 18 8 $c1 220
        }
    }

    # Subtle spark motes
    $bSpark = New-Object System.Drawing.SolidBrush((Col 215 $c2.R $c2.G $c2.B))
    for ($m = 0; $m -lt 8; $m++) {
        $mx = 32 + (($sk.seed * 37 + $m * 29) % 192)
        $my = 32 + (($sk.seed * 53 + $m * 41) % 192)
        $g.FillEllipse($bSpark, [float]$mx, [float]$my, 4, 4)
    }
    $bSpark.Dispose()

    # Signature Roguelike Double-Bevel Frame + 4 Corner Rivets (matching Rending Dash / Phantom Vault!)
    $pOuter = New-Object System.Drawing.Pen((Hex $rf.rim), 6.0)
    $g.DrawRectangle($pOuter, 12, 12, $S - 24, $S - 24)
    $pInner = New-Object System.Drawing.Pen((Hex $rf.inner), 2.5)
    $g.DrawRectangle($pInner, 19, 19, $S - 38, $S - 38)
    $bRiv = New-Object System.Drawing.SolidBrush((Hex $rf.rivet))
    $pRiv = New-Object System.Drawing.Pen((Hex '1a1210'), 1.5)
    $sFar = $S - 14
    foreach ($rp in @(@(14,14), @($sFar,14), @(14,$sFar), @($sFar,$sFar))) {
        $g.FillEllipse($bRiv, $rp[0] - 6, $rp[1] - 6, 12, 12)
        $g.DrawEllipse($pRiv, $rp[0] - 6, $rp[1] - 6, 12, 12)
    }
    $pOuter.Dispose(); $pInner.Dispose(); $bRiv.Dispose(); $pRiv.Dispose()

    $g.Dispose()
    $bmp.Save((Join-Path $iconsDir "$($sk.id).png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

# ---------------------------------------------------------------------------
# 2. OVERHAUL ALL 48 SKILL VFX SHEETS (10 frames x 256x256, authentic razor/sigil roguelike VFX!)
# ---------------------------------------------------------------------------
function Render-RoguelikeVfx($sk) {
    $frames = 10; $fw = 256; $fh = 256
    $bmp = New-Object System.Drawing.Bitmap(($fw * $frames), $fh, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    SetupG $g
    $g.Clear([System.Drawing.Color]::Transparent)

    $c1 = Hex $sk.c1 255
    $c2 = Hex $sk.c2 255

    for ($f = 0; $f -lt $frames; $f++) {
        $t = $f / [double]($frames - 1)
        $env = if ($t -lt 0.22) { $t / 0.22 } else { [Math]::Max(0.0, 1.0 - ($t - 0.22) / 0.78) }
        $a = [int]([Math]::Max(0, [Math]::Min(255, $env * 250)))
        $ox = $f * $fw; $cx = $ox + 128.0; $cy = 128.0

        # Flying spark streaks (matching Rending Dash VFX!)
        $pStreak = New-Object System.Drawing.Pen((Col ([int]($a * 0.85)) $c1.R $c1.G $c1.B), 2.4)
        $bEmber  = New-Object System.Drawing.SolidBrush((Col ([int]($a * 0.9)) $c2.R $c2.G $c2.B))

        switch ($sk.shape) {
            'dash_slash' {
                $px = $ox + 72.0 + $t * 112.0
                Glow $g ($px - 22) $cy (76 * $env + 18) (Col ([int]($a * 0.58)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                # Leading razor crescent shockwave + X-cross slash (matching Rending Dash VFX!)
                Draw-Crescent $g ($px - 10) $cy (54 + $t * 28) (18 * $env + 4) -68 136 $c1 $c2 $a
                $xr = 52 * $env + 18
                Draw-RazorSlash $g ($px - $xr) ($cy - $xr * 0.85) ($px + $xr * 0.75) ($cy + $xr * 0.85) (10 * $env + 2) $c1 $a
                Draw-RazorSlash $g ($px - $xr) ($cy + $xr * 0.85) ($px + $xr * 0.75) ($cy - $xr * 0.85) (10 * $env + 2) $c1 $a
                for ($k = 0; $k -lt 9; $k++) {
                    $sx = $ox + 20 + (($k * 23 + $f * 17) % 120)
                    $sy = $cy - 54 + (($k * 37) % 108)
                    $g.DrawLine($pStreak, [float]$sx, [float]$sy, [float]($sx + 24), [float]$sy)
                }
            }
            'cleave_arc' {
                $rad = 56 + $t * 56
                Glow $g $cx $cy ($rad * 0.9) (Col ([int]($a * 0.48)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-Crescent $g $cx $cy $rad (30 * $env + 6) (-125 + $t * 40) 215 $c1 $c2 $a
                Draw-Crescent $g $cx $cy ($rad * 0.76) (14 * $env + 3) (-110 + $t * 48) 185 $c2 $c1 ([int]($a * 0.85))
                Draw-Glint $g ($cx + [Math]::Cos((-20 + $t * 40) * [Math]::PI / 180.0) * $rad) ($cy + [Math]::Sin((-20 + $t * 40) * [Math]::PI / 180.0) * $rad) (26 * $env + 6) 10 $c1 $a
            }
            'spin_aoe' {
                $rad = 44 + $t * 68
                Glow $g $cx $cy ($rad * 1.05) (Col ([int]($a * 0.45)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                for ($arm = 0; $arm -lt 3; $arm++) {
                    $ang0 = ($t * 380.0 + $arm * 120.0) % 360.0
                    Draw-Crescent $g $cx $cy $rad (20 * $env + 4) $ang0 98 $c1 $c2 $a
                    Draw-Crescent $g $cx $cy ($rad * 0.65) (11 * $env + 2) ($ang0 + 30) 84 $c2 $c1 ([int]($a * 0.8))
                }
                Draw-Glint $g $cx $cy (28 * $env + 6) 11 $c2 $a
            }
            'slam_stun' {
                $rad = 28 + $t * 90
                Glow $g $cx ($cy + 14) ($rad * 1.05) (Col ([int]($a * 0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-RunicSigil $g $cx ($cy + 16) $rad ($rad * 0.56) ($t * 1.2) 5 $c1 $c2 $a
                for ($ray = 0; $ray -lt 6; $ray++) {
                    $ang = $ray * [Math]::PI / 3.0 + 0.3
                    Draw-RazorSlash $g $cx ($cy + 16) ($cx + [Math]::Cos($ang) * $rad * 1.06) ($cy + 16 + [Math]::Sin($ang) * $rad * 0.6) (7 * $env + 2) $c1 $a
                }
                for ($e = 0; $e -lt 8; $e++) {
                    $ex = $cx + [Math]::Cos($e * 0.9 + $sk.seed) * ($rad * 0.85)
                    $ey = $cy + 16 - $t * (38 + ($e % 3) * 28)
                    $g.FillEllipse($bEmber, [float]$ex, [float]$ey, 6, 6)
                }
            }
            { $_ -in @('projectile_pierce', 'projectile_volley', 'dash_back_volley') } {
                $x0 = $ox + 26.0
                $len = 74.0 + $t * 144.0
                Glow $g ($x0 + 28) $cy (48 * $env + 12) (Col ([int]($a * 0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-Crescent $g ($x0 + 24) $cy (26 + $t * 28) (12 * $env + 3) -65 130 $c1 $c2 $a
                Draw-RazorSlash $g $x0 $cy ($x0 + $len) $cy (14 * $env + 3) $c1 $a
                if ($sk.shape -ne 'projectile_pierce') {
                    Draw-RazorSlash $g $x0 $cy ($x0 + $len * 0.88) ($cy - 36 * $t - 10) (8 * $env + 2) $c1 $a
                    Draw-RazorSlash $g $x0 $cy ($x0 + $len * 0.88) ($cy + 36 * $t + 10) (8 * $env + 2) $c1 $a
                }
                Draw-Glint $g ($x0 + $len * 0.85) $cy (26 * $env + 6) 10 $c2 $a
            }
            { $_ -in @('shield_buff', 'warcry_buff', 'heal_aura') } {
                $rad = 44 + [Math]::Sin($t * [Math]::PI) * 58
                Glow $g $cx $cy ($rad * 1.1) (Col ([int]($a * 0.5)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-RunicSigil $g $cx $cy $rad $rad ($t * 2.2) 6 $c1 $c2 $a
                for ($e = 0; $e -lt 8; $e++) {
                    $ang = $e * [Math]::PI / 4.0 + $t * 2.0
                    $ex = $cx + [Math]::Cos($ang) * ($rad * 0.82)
                    $ey = $cy + [Math]::Sin($ang) * ($rad * 0.82) - $t * 36
                    $g.FillEllipse($bEmber, [float]($ex - 4), [float]($ey - 4), 8, 8)
                }
            }
            'blink_strike' {
                $r = 44 + $t * 62
                Glow $g $cx $cy ($r * 1.05) (Col ([int]($a * 0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-RazorSlash $g ($cx - $r) ($cy - $r * 0.65) ($cx + $r) ($cy + $r * 0.65) (15 * $env + 3) $c1 $a
                Draw-RazorSlash $g ($cx - $r) ($cy + $r * 0.65) ($cx + $r) ($cy - $r * 0.65) (15 * $env + 3) $c1 $a
                Draw-RunicSigil $g $cx $cy ($r * 0.82) ($r * 0.82) ($t * 2.5) 5 $c2 $c1 ([int]($a * 0.75))
                Draw-Glint $g $cx $cy (38 * $env + 8) 16 $c2 $a
            }
            'nova_ring' {
                $rad = 26 + $t * 96
                Glow $g $cx $cy ($rad * 1.12) (Col ([int]($a * 0.52)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-RunicSigil $g $cx $cy $rad $rad ($t * 1.8) 8 $c1 $c2 $a
                for ($k = 0; $k -lt 8; $k++) {
                    $ang = $k * [Math]::PI / 4.0 + $t * 0.9
                    Draw-RazorSlash $g ($cx + [Math]::Cos($ang) * $rad * 0.35) ($cy + [Math]::Sin($ang) * $rad * 0.35) ($cx + [Math]::Cos($ang) * $rad * 1.08) ($cy + [Math]::Sin($ang) * $rad * 1.08) (9 * $env + 2) $c1 $a
                }
                Draw-Glint $g $cx $cy (34 * $env + 8) 14 $c2 $a
            }
            'meteor_aoe' {
                # Authentic Boss Sigil Burst style: expanding runic sigil -> blazing vertical pillar -> rising embers!
                if ($t -lt 0.34) {
                    $u = $t / 0.34
                    $sr = 22 + $u * 82
                    Draw-RunicSigil $g $cx ($cy + 34) $sr ($sr * 0.62) ($u * 1.4) 5 $c1 $c2 ([int](140 + $u * 115))
                } else {
                    $u = ($t - 0.34) / 0.66
                    $pw = 58.0 * (1.0 - $u * 0.62) + 8.0
                    $bPil = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt $cx 12), (Pt $cx ($cy + 46)), (Col 0 $c1.R $c1.G $c1.B), (Col $a $c1.R $c1.G $c1.B))
                    $g.FillRectangle($bPil, [float]($cx - $pw * 0.5), 10, [float]$pw, [float]($cy + 38))
                    $bPil.Dispose()
                    $bCore = New-Object System.Drawing.SolidBrush((Col ([int]($a * 0.9)) 255 248 236))
                    $g.FillRectangle($bCore, [float]($cx - $pw * 0.22), 18, [float]($pw * 0.44), [float]($cy + 28))
                    $bCore.Dispose()
                    $rr = 42 + $u * 76
                    Draw-RunicSigil $g $cx ($cy + 42) $rr ($rr * 0.48) ($u * 1.2) 5 $c1 $c2 $a
                    for ($e = 0; $e -lt 10; $e++) {
                        $ex = $cx + [Math]::Sin($e * 2.1 + $f) * ($rr * 0.92)
                        $ey = $cy + 38 - $u * (62 + ($e % 4) * 34)
                        $g.FillEllipse($bEmber, [float]$ex, [float]$ey, 7, 7)
                    }
                }
            }
            'chain_arc' {
                $pts = New-Object 'System.Drawing.PointF[]' 7
                for ($k = 0; $k -lt 7; $k++) {
                    $px = $ox + 20.0 + $k * 36.0
                    $jit = [Math]::Sin($k * 2.6 + $f * 2.1) * (42 * $env + 6)
                    $pts[$k] = Pt $px ($cy + $jit)
                }
                $pOuter = New-Object System.Drawing.Pen((Col $a $c1.R $c1.G $c1.B), [float](14 * $env + 3))
                $pCore  = New-Object System.Drawing.Pen((Col $a 255 252 240), [float](4.5 * $env + 1.5))
                $g.DrawLines($pOuter, $pts); $g.DrawLines($pCore, $pts)
                $pOuter.Dispose(); $pCore.Dispose()
                Draw-Glint $g $pts[3].X $pts[3].Y (26 * $env + 6) 10 $c2 $a
            }
            'cone_blast' {
                $x0 = $ox + 24.0
                $reach = 66 + $t * 154
                Glow $g ($x0 + $reach * 0.45) $cy (68 * $env + 16) (Col ([int]($a * 0.48)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-Crescent $g $x0 $cy $reach (20 * $env + 5) -34 68 $c1 $c2 $a
                foreach ($deg in @(-24, -8, 8, 24)) {
                    $r = $deg * [Math]::PI / 180.0
                    Draw-RazorSlash $g $x0 $cy ($x0 + [Math]::Cos($r) * $reach) ($cy + [Math]::Sin($r) * $reach) (9 * $env + 2) $c1 $a
                }
            }
            'pull_vortex' {
                $rad = 104 * (1.0 - $t * 0.62)
                Glow $g $cx $cy ($rad * 1.1) (Col ([int]($a * 0.55)) $c1.R $c1.G $c1.B) (Col 0 $c1.R $c1.G $c1.B)
                Draw-RunicSigil $g $cx $cy $rad $rad (-$t * 3.4) 6 $c1 $c2 $a
                for ($arm = 0; $arm -lt 4; $arm++) {
                    Draw-Crescent $g $cx $cy ($rad * 0.78) (13 * $env + 3) (-$t * 420 + $arm * 90) 64 $c1 $c2 $a
                }
                Draw-Glint $g $cx $cy (26 * $env + 6) 10 $c2 $a
            }
        }
        $pStreak.Dispose(); $bEmber.Dispose()
    }

    $g.Dispose()
    $bmp.Save((Join-Path $vfxDir "$($sk.id)_vfx.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

foreach ($sk in $skills) {
    Render-RoguelikeIcon $sk
    Render-RoguelikeVfx $sk
}

# ---------------------------------------------------------------------------
# 3. OVERHAUL GACHA CARD FRAMES & 12-FRAME SUMMON PORTAL TO MATCH DARK GOTHIC THEME
# ---------------------------------------------------------------------------
foreach ($rar in @('common', 'rare', 'epic', 'legendary')) {
    $rf = $rarityFrames[$rar]
    $card = New-Object System.Drawing.Bitmap(220, 290, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($card)
    SetupG $g
    $g.Clear((Hex '07050a'))
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush((Pt 0 0), (Pt 0 290), (Hex '180c18'), (Hex '0a060e'))
    $g.FillRectangle($bg, 10, 10, 200, 270); $bg.Dispose()
    $ic = Hex $rf.inner 255
    Glow $g 110 104 92 (Col 95 $ic.R $ic.G $ic.B) (Col 0 $ic.R $ic.G $ic.B)
    Draw-RunicSigil $g 110 104 72 72 0.25 6 $ic (Hex $rf.rivet) 75
    $pO = New-Object System.Drawing.Pen((Hex $rf.rim), 6.0)
    $g.DrawRectangle($pO, 10, 10, 200, 270)
    $pI = New-Object System.Drawing.Pen($ic, 2.5)
    $g.DrawRectangle($pI, 17, 17, 186, 256)
    $bRiv = New-Object System.Drawing.SolidBrush((Hex $rf.rivet))
    foreach ($rp in @(@(12,12), @(208,12), @(12,278), @(208,278))) {
        $g.FillEllipse($bRiv, $rp[0]-6, $rp[1]-6, 12, 12)
    }
    $pO.Dispose(); $pI.Dispose(); $bRiv.Dispose(); $g.Dispose()
    $card.Save((Join-Path $gachaDir "frame_$rar.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $card.Dispose()
}

# Upgraded 12-frame gothic summoning portal (3072x256) with runic sigils & starbursts
$gFrames = 12
$gVfx = New-Object System.Drawing.Bitmap((256 * $gFrames), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($gVfx)
SetupG $g
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $gFrames; $f++) {
    $t = $f / [double]($gFrames - 1)
    $cx = $f * 256.0 + 128.0; $cy = 128.0
    $pulse = 0.55 + 0.45 * [Math]::Sin($t * [Math]::PI)
    $rad = 36.0 + $t * 78.0
    Glow $g $cx $cy ($rad * 1.15) (Col ([int](180 * $pulse)) 255 215 120) (Col 0 180 90 255)
    Draw-RunicSigil $g $cx $cy $rad $rad ($t * 3.14) 6 (Hex 'ffd064') (Hex 'ffffff') ([int](240 * $pulse))
    Draw-Crescent $g $cx $cy ($rad * 0.88) 16 ($t * 360.0) 110 (Hex 'c864ff') (Hex 'fff0c0') ([int](220 * $pulse))
    Draw-Crescent $g $cx $cy ($rad * 0.88) 16 ($t * 360.0 + 180) 110 (Hex 'c864ff') (Hex 'fff0c0') ([int](220 * $pulse))
    Draw-Glint $g $cx $cy ($rad * 0.65) ($rad * 0.28) (Hex 'ffd064') ([int](245 * $pulse))
}
$g.Dispose()
$gVfx.Save((Join-Path $gachaDir 'gacha_summon_vfx.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$gVfx.Dispose()

Write-Output 'ROGUELIKE_OVERHAUL_OK'
