# Generates all visual assets for:
# 1) 48 Class Skills (48 icons + 48 10-frame animated VFX sheets)
# 2) 4 Class Emblems
# 3) Gacha System (banner, 12-frame summon portal VFX, 4 rarity card frames, shard icon)
# 4) 5 10-frame Animated Telegraph Indicator Sheets (Leap, Charged Shot, Boss AoE, Boss Cone, Boss Charge)
# 5) Upgraded high-frame-count (10-12 frame) animation sheets for all 9 Floor Mini-Bosses

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Drawing

$projectRoot = 'C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking'
$iconsDir = Join-Path $projectRoot 'ASSETS\SKILL ASSETS\ClassSkills\Icons'
$vfxDir = Join-Path $projectRoot 'ASSETS\SKILL ASSETS\ClassSkills\VFX'
$classesDir = Join-Path $projectRoot 'ASSETS\UI ASSETS\Classes'
$gachaDir = Join-Path $projectRoot 'ASSETS\UI ASSETS\Gacha'
$indicatorsDir = Join-Path $projectRoot 'ASSETS\VISUAL EFFECTS ASSETS\Indicators'
$miniBossRoot = Join-Path $projectRoot 'ASSETS\BOSS ASSETS\MiniBosses'

foreach ($d in @($iconsDir, $vfxDir, $classesDir, $gachaDir, $indicatorsDir)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

function New-Color([int]$a, [int]$r, [int]$g, [int]$b) {
    return [System.Drawing.Color]::FromArgb(
        [Math]::Max(0, [Math]::Min(255, $a)),
        [Math]::Max(0, [Math]::Min(255, $r)),
        [Math]::Max(0, [Math]::Min(255, $g)),
        [Math]::Max(0, [Math]::Min(255, $b))
    )
}

function HexColor([string]$hex, [int]$alpha = 255) {
    $h = $hex.TrimStart('#')
    $r = [Convert]::ToInt32($h.Substring(0,2), 16)
    $g = [Convert]::ToInt32($h.Substring(2,2), 16)
    $b = [Convert]::ToInt32($h.Substring(4,2), 16)
    return New-Color $alpha $r $g $b
}

function LerpColor([System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [double]$t, [int]$alpha = -1) {
    $u = [Math]::Max(0.0, [Math]::Min(1.0, $t))
    $a = if ($alpha -ge 0) { $alpha } else { [int]($c1.A + ($c2.A - $c1.A) * $u) }
    $r = [int]($c1.R + ($c2.R - $c1.R) * $u)
    $g = [int]($c1.G + ($c2.G - $c1.G) * $u)
    $b = [int]($c1.B + ($c2.B - $c1.B) * $u)
    return New-Color $a $r $g $b
}

function Setup-Graphics([System.Drawing.Graphics]$g, [bool]$smooth = $true) {
    if ($smooth) {
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    } else {
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    }
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
}

function Draw-GlowCircle([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rad, [System.Drawing.Color]$inner, [System.Drawing.Color]$outer) {
    if ($rad -lt 2.0) { return }
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse([float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2.0), [float]($rad * 2.0))
    $brush = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
    $brush.CenterColor = $inner
    $brush.SurroundColors = [System.Drawing.Color[]]@($outer)
    $g.FillEllipse($brush, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2.0), [float]($rad * 2.0))
    $brush.Dispose()
    $path.Dispose()
}

function Draw-StarPoly([System.Drawing.Graphics]$g, [double]$cx, [double]$cy, [double]$rOuter, [double]$rInner, [int]$points, [double]$rotRad, [System.Drawing.Brush]$brush, [System.Drawing.Pen]$pen = $null) {
    $pts = New-Object 'System.Drawing.PointF[]' ($points * 2)
    for ($k = 0; $k -lt $points * 2; $k++) {
        $ang = $rotRad + ($k * [Math]::PI / $points)
        $r = if ($k % 2 -eq 0) { $rOuter } else { $rInner }
        $pts[$k] = New-Object System.Drawing.PointF([float]($cx + [Math]::Cos($ang) * $r), [float]($cy + [Math]::Sin($ang) * $r))
    }
    if ($brush -ne $null) { $g.FillPolygon($brush, $pts) }
    if ($pen -ne $null) { $g.DrawPolygon($pen, $pts) }
}

# Rarity palettes
$rarityColors = @{
    'common'    = @{ border = '8aa0b8'; glow = '5b738c'; bg1 = '161b24'; bg2 = '0c0f15' }
    'rare'      = @{ border = '4cb8ff'; glow = '2a7fd4'; bg1 = '122033'; bg2 = '09111c' }
    'epic'      = @{ border = 'c864ff'; glow = '8a30cc'; bg1 = '221233'; bg2 = '11081c' }
    'legendary' = @{ border = 'ffd048'; glow = 'ff8a20'; bg1 = '33210e'; bg2 = '1a0e06' }
}

# Complete 48-skill visual specification matching ClassSkillCatalog
$skills = @(
    # SWORDSMAN (12)
    @{ id='sw_rending_dash';     cls='swordsman'; rar='common';    c1='ff3a58'; c2='ffb480'; shape='dash_slash';       motif='dash' },
    @{ id='sw_crescent_arc';     cls='swordsman'; rar='common';    c1='ff6454'; c2='ffe0a8'; shape='cleave_arc';       motif='crescent' },
    @{ id='sw_pommel_strike';    cls='swordsman'; rar='common';    c1='e8a454'; c2='fff0c4'; shape='slam_stun';        motif='impact' },
    @{ id='sw_blade_flurry';     cls='swordsman'; rar='common';    c1='ff5272'; c2='ffd6dc'; shape='cone_blast';       motif='flurry' },
    @{ id='sw_spinning_blade';   cls='swordsman'; rar='rare';      c1='ff3850'; c2='ff90a4'; shape='spin_aoe';         motif='whirl' },
    @{ id='sw_crimson_wave';     cls='swordsman'; rar='rare';      c1='e82448'; c2='ff8c70'; shape='projectile_pierce';motif='wave' },
    @{ id='sw_iron_parry';       cls='swordsman'; rar='rare';      c1='c8d8e8'; c2='ff6c7c'; shape='shield_buff';      motif='parry' },
    @{ id='sw_ground_impact';    cls='swordsman'; rar='rare';      c1='ff6a2c'; c2='ffe088'; shape='slam_stun';        motif='crater' },
    @{ id='sw_phantom_step';     cls='swordsman'; rar='epic';      c1='d83888'; c2='ff9ad0'; shape='blink_strike';     motif='blink' },
    @{ id='sw_blood_tempest';    cls='swordsman'; rar='epic';      c1='cc1838'; c2='ff6884'; shape='nova_ring';        motif='tempest' },
    @{ id='sw_executioner_edge'; cls='swordsman'; rar='epic';      c1='ff2844'; c2='ffd278'; shape='cleave_arc';       motif='guillotine' },
    @{ id='sw_heaven_splitter';  cls='swordsman'; rar='legendary'; c1='ffaa24'; c2='fff2b0'; shape='meteor_aoe';       motif='skyblade' },

    # MARKSMAN (12)
    @{ id='mk_phantom_vault';    cls='marksman';  rar='common';    c1='3cf0b4'; c2='c8ffe8'; shape='dash_back_volley'; motif='vault' },
    @{ id='mk_piercing_bolt';    cls='marksman';  rar='common';    c1='48d8ff'; c2='d4f6ff'; shape='projectile_pierce';motif='bolt' },
    @{ id='mk_quick_volley';     cls='marksman';  rar='common';    c1='58e898'; c2='d8ffe4'; shape='projectile_volley';motif='volley' },
    @{ id='mk_caltrop_trap';     cls='marksman';  rar='common';    c1='b8c474'; c2='f0f4b8'; shape='slam_stun';        motif='trap' },
    @{ id='mk_shadow_shot';      cls='marksman';  rar='rare';      c1='9048ff'; c2='58f0e0'; shape='projectile_pierce';motif='rail' },
    @{ id='mk_frost_arrow';      cls='marksman';  rar='rare';      c1='54d4ff'; c2='e4faff'; shape='meteor_aoe';       motif='frost' },
    @{ id='mk_ricochet_shot';    cls='marksman';  rar='rare';      c1='f0d848'; c2='72f0ff'; shape='chain_arc';        motif='chain' },
    @{ id='mk_hawks_eye';        cls='marksman';  rar='rare';      c1='70ff9c'; c2='fff098'; shape='warcry_buff';      motif='eye' },
    @{ id='mk_arrow_rain';       cls='marksman';  rar='epic';      c1='38e0a8'; c2='b8ffea'; shape='meteor_aoe';       motif='rain' },
    @{ id='mk_venom_salvo';      cls='marksman';  rar='epic';      c1='78e830'; c2='d8ff88'; shape='projectile_volley';motif='venom' },
    @{ id='mk_ghost_snipe';      cls='marksman';  rar='epic';      c1='a864ff'; c2='88ffe8'; shape='blink_strike';     motif='snipe' },
    @{ id='mk_starfall_barrage'; cls='marksman';  rar='legendary'; c1='ffd848'; c2='72fff0'; shape='nova_ring';        motif='starfall' },

    # TANK (12)
    @{ id='tk_shield_bash';      cls='tank';      rar='common';    c1='e8a838'; c2='fff0b0'; shape='slam_stun';        motif='shield' },
    @{ id='tk_iron_bulwark';     cls='tank';      rar='common';    c1='d8b058'; c2='fff4cc'; shape='shield_buff';      motif='aegis' },
    @{ id='tk_bull_charge';      cls='tank';      rar='common';    c1='ff8830'; c2='ffdca0'; shape='dash_slash';       motif='horn' },
    @{ id='tk_sweep_cleave';     cls='tank';      rar='common';    c1='c89850'; c2='f8e4b0'; shape='cleave_arc';       motif='hammer' },
    @{ id='tk_quake_stomp';      cls='tank';      rar='rare';      c1='e87828'; c2='ffd478'; shape='spin_aoe';         motif='quake' },
    @{ id='tk_gravity_pull';     cls='tank';      rar='rare';      c1='c85838'; c2='ffb078'; shape='pull_vortex';      motif='chain' },
    @{ id='tk_fortify_roar';     cls='tank';      rar='rare';      c1='f0c048'; c2='b8ff98'; shape='heal_aura';        motif='roar' },
    @{ id='tk_anvil_throw';      cls='tank';      rar='rare';      c1='b8c4d4'; c2='ffc868'; shape='projectile_pierce';motif='anvil' },
    @{ id='tk_aegis_nova';       cls='tank';      rar='epic';      c1='ffd048'; c2='fff8cc'; shape='nova_ring';        motif='sunburst' },
    @{ id='tk_titan_leap';       cls='tank';      rar='epic';      c1='ff6828'; c2='ffe088'; shape='blink_strike';     motif='leap' },
    @{ id='tk_juggernaut_spin';  cls='tank';      rar='epic';      c1='ff9c30'; c2='ffe8a0'; shape='spin_aoe';         motif='cyclone' },
    @{ id='tk_citadel_judgment'; cls='tank';      rar='legendary'; c1='ffe054'; c2='ffffff'; shape='meteor_aoe';       motif='citadel' },

    # MAGE (12)
    @{ id='mg_arcane_bolt';      cls='mage';      rar='common';    c1='a858ff'; c2='e4c8ff'; shape='projectile_pierce';motif='orb' },
    @{ id='mg_frost_nova';       cls='mage';      rar='common';    c1='48d0ff'; c2='e0f8ff'; shape='spin_aoe';         motif='snowflake' },
    @{ id='mg_fireball';         cls='mage';      rar='common';    c1='ff5824'; c2='ffe078'; shape='meteor_aoe';       motif='flame' },
    @{ id='mg_phase_blink';      cls='mage';      rar='common';    c1='8860ff'; c2='78f0ff'; shape='blink_strike';     motif='portal' },
    @{ id='mg_chain_lightning';  cls='mage';      rar='rare';      c1='48d8ff'; c2='fff498'; shape='chain_arc';        motif='lightning' },
    @{ id='mg_mana_barrier';     cls='mage';      rar='rare';      c1='6498ff'; c2='d0f0ff'; shape='shield_buff';      motif='crystal' },
    @{ id='mg_void_vortex';      cls='mage';      rar='rare';      c1='9028e8'; c2='ff78d8'; shape='pull_vortex';      motif='vortex' },
    @{ id='mg_prism_fan';        cls='mage';      rar='rare';      c1='d068ff'; c2='78f8ff'; shape='projectile_volley';motif='prism' },
    @{ id='mg_meteor_shower';    cls='mage';      rar='epic';      c1='ff3c28'; c2='ffd068'; shape='meteor_aoe';       motif='meteor' },
    @{ id='mg_glacial_spire';    cls='mage';      rar='epic';      c1='30b8ff'; c2='d8f8ff'; shape='cone_blast';       motif='spire' },
    @{ id='mg_soul_siphon';      cls='mage';      rar='epic';      c1='c838a8'; c2='78ffc8'; shape='heal_aura';        motif='siphon' },
    @{ id='mg_astral_cataclysm'; cls='mage';      rar='legendary'; c1='d868ff'; c2='ffe878'; shape='nova_ring';        motif='cosmos' }
)

# ---------------------------------------------------------------------------
# 1. GENERATE 48 SKILL ICONS (128x128 each)
# ---------------------------------------------------------------------------
function Generate-SkillIcon($sk) {
    $size = 128
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    Setup-Graphics $g $true
    $g.Clear([System.Drawing.Color]::Transparent)

    $rp = $rarityColors[$sk.rar]
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Point(0, 0)),
        (New-Object System.Drawing.Point(0, $size)),
        (HexColor $rp.bg1 255),
        (HexColor $rp.bg2 255)
    )
    $g.FillRectangle($bgBrush, 4, 4, $size - 8, $size - 8)
    $bgBrush.Dispose()

    $c1 = HexColor $sk.c1 255
    $c2 = HexColor $sk.c2 255
    Draw-GlowCircle $g 64 64 56 (New-Color 140 $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)

    $pMain = New-Object System.Drawing.Pen($c1, 7.0)
    $pMain.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pMain.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pCore = New-Object System.Drawing.Pen($c2, 3.2)
    $pCore.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pCore.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $bMain = New-Object System.Drawing.SolidBrush($c1)
    $bCore = New-Object System.Drawing.SolidBrush($c2)

    switch ($sk.shape) {
        'dash_slash' {
            $g.DrawLine($pMain, 24, 96, 102, 26)
            $g.DrawLine($pCore, 28, 92, 98, 30)
            $g.DrawLine($pCore, 22, 68, 76, 22)
            $g.DrawLine($pCore, 52, 104, 106, 56)
            Draw-StarPoly $g 98 30 16 6 4 0.4 $bCore
        }
        'cleave_arc' {
            $pArc = New-Object System.Drawing.Pen($c1, 14.0)
            $pArc.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
            $pArc.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
            $g.DrawArc($pArc, 18, 18, 92, 92, -135, 195)
            $g.DrawArc($pCore, 24, 24, 80, 80, -130, 185)
            $pArc.Dispose()
            Draw-StarPoly $g 94 42 12 4 4 0 $bCore
        }
        'spin_aoe' {
            $pSpin = New-Object System.Drawing.Pen($c1, 8.0)
            $g.DrawArc($pSpin, 22, 22, 84, 84, 0, 140)
            $g.DrawArc($pSpin, 22, 22, 84, 84, 180, 140)
            $g.DrawArc($pCore, 34, 34, 60, 60, 45, 130)
            $g.DrawArc($pCore, 34, 34, 60, 60, 225, 130)
            $pSpin.Dispose()
            Draw-StarPoly $g 64 64 14 5 6 0 $bCore
        }
        'slam_stun' {
            $g.DrawEllipse($pMain, 22, 54, 84, 44)
            $g.DrawEllipse($pCore, 34, 62, 60, 28)
            $g.DrawLine($pMain, 64, 18, 64, 72)
            $g.DrawLine($pCore, 64, 22, 64, 70)
            Draw-StarPoly $g 64 74 22 9 6 0.2 $bCore
        }
        'projectile_pierce' {
            $g.DrawLine($pMain, 20, 94, 102, 28)
            $g.DrawLine($pCore, 24, 90, 98, 32)
            $head = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF(108, 22)),
                (New-Object System.Drawing.PointF(78, 28)),
                (New-Object System.Drawing.PointF(94, 52))
            )
            $g.FillPolygon($bCore, $head)
            $g.DrawEllipse($pMain, 44, 44, 40, 40)
        }
        'projectile_volley' {
            foreach ($ang in @(-32, 0, 32)) {
                $rad = ($ang - 45) * [Math]::PI / 180.0
                $x2 = 34 + [Math]::Cos($rad) * 76
                $y2 = 94 + [Math]::Sin($rad) * 76
                $g.DrawLine($pMain, 34, 94, [float]$x2, [float]$y2)
                $g.DrawLine($pCore, 34, 94, [float]$x2, [float]$y2)
                Draw-StarPoly $g $x2 $y2 9 3 4 0 $bCore
            }
        }
        'dash_back_volley' {
            $g.DrawArc($pMain, 20, 32, 76, 68, 120, 150)
            foreach ($dy in @(-22, 0, 22)) {
                $g.DrawLine($pCore, 52, 64, 106, [float](64 + $dy))
            }
            Draw-StarPoly $g 52 64 14 5 4 0 $bCore
        }
        'shield_buff' {
            $sh = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF(64, 20)),
                (New-Object System.Drawing.PointF(102, 34)),
                (New-Object System.Drawing.PointF(94, 78)),
                (New-Object System.Drawing.PointF(64, 108)),
                (New-Object System.Drawing.PointF(34, 78)),
                (New-Object System.Drawing.PointF(26, 34))
            )
            $g.FillPolygon((New-Object System.Drawing.SolidBrush((New-Color 95 $c1.R $c1.G $c1.B))), $sh)
            $g.DrawPolygon($pMain, $sh)
            Draw-StarPoly $g 64 60 18 7 4 0 $bCore
        }
        'warcry_buff' {
            $g.DrawEllipse($pMain, 22, 22, 84, 84)
            $g.DrawEllipse($pCore, 36, 36, 56, 56)
            Draw-StarPoly $g 64 64 26 10 8 0 $bCore
        }
        'blink_strike' {
            $g.DrawLine($pMain, 24, 96, 62, 50)
            $g.DrawLine($pMain, 62, 50, 48, 72)
            $g.DrawLine($pMain, 48, 72, 104, 24)
            $g.DrawLine($pCore, 24, 96, 62, 50)
            $g.DrawLine($pCore, 48, 72, 104, 24)
            Draw-StarPoly $g 100 28 18 6 4 0 $bCore
        }
        'nova_ring' {
            $g.DrawEllipse($pMain, 18, 18, 92, 92)
            Draw-StarPoly $g 64 64 42 16 8 0 $bMain
            Draw-StarPoly $g 64 64 24 10 8 0.39 $bCore
        }
        'meteor_aoe' {
            $g.DrawLine($pMain, 96, 20, 50, 74)
            $g.DrawLine($pCore, 96, 20, 54, 70)
            $g.FillEllipse($bMain, 34, 54, 42, 42)
            $g.FillEllipse($bCore, 44, 64, 22, 22)
            $g.DrawEllipse($pCore, 20, 74, 88, 30)
        }
        'chain_arc' {
            $pts = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF(22, 34)),
                (New-Object System.Drawing.PointF(58, 48)),
                (New-Object System.Drawing.PointF(46, 72)),
                (New-Object System.Drawing.PointF(88, 64)),
                (New-Object System.Drawing.PointF(104, 98))
            )
            $g.DrawLines($pMain, $pts)
            $g.DrawLines($pCore, $pts)
            Draw-StarPoly $g 58 48 12 4 4 0 $bCore
            Draw-StarPoly $g 88 64 12 4 4 0 $bCore
        }
        'cone_blast' {
            $poly = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF(22, 64)),
                (New-Object System.Drawing.PointF(104, 24)),
                (New-Object System.Drawing.PointF(104, 104))
            )
            $g.FillPolygon((New-Object System.Drawing.SolidBrush((New-Color 100 $c1.R $c1.G $c1.B))), $poly)
            $g.DrawPolygon($pMain, $poly)
            $g.DrawLine($pCore, 26, 64, 100, 40)
            $g.DrawLine($pCore, 26, 64, 102, 64)
            $g.DrawLine($pCore, 26, 64, 100, 88)
        }
        'pull_vortex' {
            for ($a = 0; $a -lt 360; $a += 60) {
                $r1 = $a * [Math]::PI / 180.0
                $r2 = ($a + 45) * [Math]::PI / 180.0
                $g.DrawBezier(
                    $pMain,
                    [float](64 + [Math]::Cos($r1) * 44), [float](64 + [Math]::Sin($r1) * 44),
                    [float](64 + [Math]::Cos($r2) * 30), [float](64 + [Math]::Sin($r2) * 30),
                    [float](64 + [Math]::Cos($r2) * 16), [float](64 + [Math]::Sin($r2) * 16),
                    64, 64
                )
            }
            $g.FillEllipse($bCore, 52, 52, 24, 24)
        }
        'heal_aura' {
            $g.DrawEllipse($pMain, 22, 22, 84, 84)
            $g.FillRectangle($bCore, 56, 34, 16, 60)
            $g.FillRectangle($bCore, 34, 56, 60, 16)
            $g.DrawEllipse($pCore, 30, 30, 68, 68)
        }
    }

    # Ornate rarity border
    $pOuter = New-Object System.Drawing.Pen((HexColor $rp.border 255), 5.0)
    $g.DrawRectangle($pOuter, 3, 3, $size - 6, $size - 6)
    $pInner = New-Object System.Drawing.Pen((HexColor $rp.glow 190), 2.0)
    $g.DrawRectangle($pInner, 9, 9, $size - 18, $size - 18)
    # Corner rivets
    $bCorner = New-Object System.Drawing.SolidBrush((HexColor $rp.border 255))
    foreach ($pt in @(@(4,4), @(114,4), @(4,114), @(114,114))) {
        $g.FillRectangle($bCorner, $pt[0], $pt[1], 10, 10)
    }

    $pMain.Dispose(); $pCore.Dispose(); $bMain.Dispose(); $bCore.Dispose()
    $pOuter.Dispose(); $pInner.Dispose(); $bCorner.Dispose()
    $g.Dispose()
    $outPath = Join-Path $iconsDir "$($sk.id).png"
    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

# ---------------------------------------------------------------------------
# 2. GENERATE 48 SKILL VFX SHEETS (10 frames x 256x256 = 2560x256 each!)
# ---------------------------------------------------------------------------
function Generate-SkillVfx($sk) {
    $frames = 10
    $fw = 256
    $fh = 256
    $bmp = New-Object System.Drawing.Bitmap(($fw * $frames), $fh, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    Setup-Graphics $g $true
    $g.Clear([System.Drawing.Color]::Transparent)

    $c1 = HexColor $sk.c1 255
    $c2 = HexColor $sk.c2 255

    for ($f = 0; $f -lt $frames; $f++) {
        $t = $f / [double]($frames - 1)
        $env = if ($t -lt 0.25) { $t / 0.25 } else { [Math]::Max(0.0, 1.0 - ($t - 0.25) / 0.75) }
        $alpha = [int]([Math]::Max(0, [Math]::Min(255, $env * 245)))
        $cx = $f * $fw + 128.0
        $cy = 128.0

        $p1 = New-Object System.Drawing.Pen((New-Color $alpha $c1.R $c1.G $c1.B), [float](14.0 * $env + 3.0))
        $p1.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $p1.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $p2 = New-Object System.Drawing.Pen((New-Color $alpha $c2.R $c2.G $c2.B), [float](6.0 * $env + 1.5))
        $p2.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $p2.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $b1 = New-Object System.Drawing.SolidBrush((New-Color ([int]($alpha * 0.55)) $c1.R $c1.G $c1.B))
        $b2 = New-Object System.Drawing.SolidBrush((New-Color $alpha $c2.R $c2.G $c2.B))

        switch ($sk.shape) {
            'dash_slash' {
                $xStart = $f * $fw + 24.0 + $t * 36.0
                $xEnd = $f * $fw + 110.0 + $t * 124.0
                Draw-GlowCircle $g (($xStart + $xEnd) * 0.5) $cy (76.0 * $env + 18.0) (New-Color ([int]($alpha * 0.5)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                foreach ($dy in @(-26, 0, 26)) {
                    $g.DrawLine($p1, [float]$xStart, [float]($cy + $dy), [float]$xEnd, [float]($cy + $dy * 0.45))
                    $g.DrawLine($p2, [float]($xStart + 16), [float]($cy + $dy), [float]$xEnd, [float]($cy + $dy * 0.45))
                }
                Draw-StarPoly $g $xEnd $cy (32.0 * $env + 8.0) (10.0 * $env + 3.0) 4 ($t * 3.0) $b2
            }
            'cleave_arc' {
                $rad = 68.0 + $t * 48.0
                $startAng = -115.0 + $t * 50.0
                $sweep = 210.0 - $t * 45.0
                Draw-GlowCircle $g $cx $cy ($rad * 0.9) (New-Color ([int]($alpha * 0.45)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $pThick = New-Object System.Drawing.Pen((New-Color $alpha $c1.R $c1.G $c1.B), [float](24.0 * $env + 4.0))
                $pThick.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
                $pThick.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
                $g.DrawArc($pThick, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2), [float]$startAng, [float]$sweep)
                $g.DrawArc($p2, [float]($cx - $rad + 8), [float]($cy - $rad + 8), [float](($rad - 8) * 2), [float](($rad - 8) * 2), [float]($startAng + 8), [float]($sweep - 16))
                $pThick.Dispose()
            }
            'spin_aoe' {
                $rad = 44.0 + $t * 72.0
                Draw-GlowCircle $g $cx $cy ($rad * 1.05) (New-Color ([int]($alpha * 0.42)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                for ($arm = 0; $arm -lt 3; $arm++) {
                    $a0 = ($t * 340.0 + $arm * 120.0) % 360.0
                    $g.DrawArc($p1, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2), [float]$a0, 88.0)
                    $g.DrawArc($p2, [float]($cx - $rad * 0.72), [float]($cy - $rad * 0.72), [float]($rad * 1.44), [float]($rad * 1.44), [float]($a0 + 20.0), 75.0)
                }
                Draw-StarPoly $g $cx $cy (26.0 * $env + 6.0) (10.0 * $env + 3.0) 6 ($t * 4.5) $b2
            }
            'slam_stun' {
                $rad = 26.0 + $t * 92.0
                Draw-GlowCircle $g $cx $cy ($rad * 1.05) (New-Color ([int]($alpha * 0.52)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawEllipse($p1, [float]($cx - $rad), [float]($cy - $rad * 0.68), [float]($rad * 2), [float]($rad * 1.36))
                $g.DrawEllipse($p2, [float]($cx - $rad * 0.72), [float]($cy - $rad * 0.48), [float]($rad * 1.44), [float]($rad * 0.96))
                for ($ray = 0; $ray -lt 8; $ray++) {
                    $ang = $ray * [Math]::PI / 4.0 + 0.2
                    $rA = $rad * 0.35
                    $rB = $rad * 1.05
                    $g.DrawLine($p2, [float]($cx + [Math]::Cos($ang) * $rA), [float]($cy + [Math]::Sin($ang) * $rA * 0.68), [float]($cx + [Math]::Cos($ang) * $rB), [float]($cy + [Math]::Sin($ang) * $rB * 0.68))
                }
            }
            { $_ -in @('projectile_pierce', 'projectile_volley', 'dash_back_volley') } {
                $len = 80.0 + $t * 145.0
                $x0 = $f * $fw + 22.0
                Draw-GlowCircle $g ($x0 + 36.0) $cy (54.0 * $env + 14.0) (New-Color ([int]($alpha * 0.55)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawLine($p1, [float]$x0, [float]$cy, [float]($x0 + $len), [float]$cy)
                $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $len), [float]$cy)
                if ($sk.shape -ne 'projectile_pierce') {
                    $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $len * 0.88), [float]($cy - 44.0 * $t - 10.0))
                    $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $len * 0.88), [float]($cy + 44.0 * $t + 10.0))
                }
                Draw-StarPoly $g ($x0 + $len) $cy (24.0 * $env + 6.0) (8.0 * $env + 3.0) 4 ($t * 5.0) $b2
            }
            { $_ -in @('shield_buff', 'warcry_buff', 'heal_aura') } {
                $rad = 48.0 + [Math]::Sin($t * [Math]::PI) * 52.0
                Draw-GlowCircle $g $cx $cy ($rad * 1.1) (New-Color ([int]($alpha * 0.45)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawEllipse($p1, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
                Draw-StarPoly $g $cx $cy ($rad * 0.92) ($rad * 0.58) 6 ($t * 2.4) $null $p2
                for ($s = 0; $s -lt 6; $s++) {
                    $ang = $s * [Math]::PI / 3.0 + $t * 2.5
                    $px = $cx + [Math]::Cos($ang) * ($rad * 0.82)
                    $py = $cy + [Math]::Sin($ang) * ($rad * 0.82) - $t * 24.0
                    $g.FillEllipse($b2, [float]($px - 5), [float]($py - 5), 10, 10)
                }
            }
            'blink_strike' {
                $rad = 32.0 + $t * 78.0
                Draw-GlowCircle $g $cx $cy ($rad * 1.05) (New-Color ([int]($alpha * 0.55)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawLine($p1, [float]($cx - 90 * $env), [float]($cy - 54 * $env), [float]($cx + 90 * $env), [float]($cy + 54 * $env))
                $g.DrawLine($p1, [float]($cx - 90 * $env), [float]($cy + 54 * $env), [float]($cx + 90 * $env), [float]($cy - 54 * $env))
                $g.DrawLine($p2, [float]($cx - 84 * $env), [float]($cy - 50 * $env), [float]($cx + 84 * $env), [float]($cy + 50 * $env))
                $g.DrawLine($p2, [float]($cx - 84 * $env), [float]($cy + 50 * $env), [float]($cx + 84 * $env), [float]($cy - 50 * $env))
                Draw-StarPoly $g $cx $cy (38.0 * $env + 8.0) (12.0 * $env + 3.0) 8 ($t * 3.0) $b2
            }
            'nova_ring' {
                $rad = 24.0 + $t * 98.0
                Draw-GlowCircle $g $cx $cy ($rad * 1.08) (New-Color ([int]($alpha * 0.5)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawEllipse($p1, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
                $g.DrawEllipse($p2, [float]($cx - $rad * 0.78), [float]($cy - $rad * 0.78), [float]($rad * 1.56), [float]($rad * 1.56))
                Draw-StarPoly $g $cx $cy ($rad * 0.96) ($rad * 0.42) 10 ($t * 2.2) $b1 $p2
            }
            'meteor_aoe' {
                if ($t -lt 0.38) {
                    $u = $t / 0.38
                    $mx = $cx + (1.0 - $u) * 70.0
                    $my = $cy - (1.0 - $u) * 110.0
                    $g.DrawLine($p1, [float]($mx + 44), [float]($my - 64), [float]$mx, [float]$my)
                    Draw-GlowCircle $g $mx $my 46 (New-Color 220 $c2.R $c2.G $c2.B) (New-Color 0 $c1.R $c1.G $c1.B)
                    $g.FillEllipse($b2, [float]($mx - 18), [float]($my - 18), 36, 36)
                } else {
                    $u = ($t - 0.38) / 0.62
                    $rad = 30.0 + $u * 92.0
                    Draw-GlowCircle $g $cx $cy ($rad * 1.1) (New-Color ([int]($alpha * 0.62)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                    $g.DrawEllipse($p1, [float]($cx - $rad), [float]($cy - $rad * 0.74), [float]($rad * 2), [float]($rad * 1.48))
                    Draw-StarPoly $g $cx $cy ($rad * 0.95) ($rad * 0.38) 8 ($u * 2.0) $b1 $p2
                }
            }
            'chain_arc' {
                $pts = New-Object 'System.Drawing.PointF[]' 7
                for ($k = 0; $k -lt 7; $k++) {
                    $px = $f * $fw + 22.0 + ($k * 35.0)
                    $jit = [Math]::Sin($k * 2.3 + $f * 1.9) * (38.0 * $env + 8.0)
                    $pts[$k] = New-Object System.Drawing.PointF([float]$px, [float]($cy + $jit))
                }
                $g.DrawLines($p1, $pts)
                $g.DrawLines($p2, $pts)
                Draw-StarPoly $g $pts[3].X $pts[3].Y (24.0 * $env + 6.0) 8 6 ($t * 4.0) $b2
            }
            'cone_blast' {
                $reach = 56.0 + $t * 160.0
                $spread = 28.0 + $t * 74.0
                $x0 = $f * $fw + 24.0
                $poly = [System.Drawing.PointF[]]@(
                    (New-Object System.Drawing.PointF([float]$x0, [float]$cy)),
                    (New-Object System.Drawing.PointF([float]($x0 + $reach), [float]($cy - $spread))),
                    (New-Object System.Drawing.PointF([float]($x0 + $reach), [float]($cy + $spread)))
                )
                $g.FillPolygon($b1, $poly)
                $g.DrawPolygon($p1, $poly)
                $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $reach), [float]($cy - $spread * 0.5))
                $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $reach), [float]$cy)
                $g.DrawLine($p2, [float]$x0, [float]$cy, [float]($x0 + $reach), [float]($cy + $spread * 0.5))
            }
            'pull_vortex' {
                $rad = 104.0 * (1.0 - $t * 0.65)
                Draw-GlowCircle $g $cx $cy ($rad * 1.1) (New-Color ([int]($alpha * 0.55)) $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
                for ($arm = 0; $arm -lt 4; $arm++) {
                    $a0 = ($t * -420.0 + $arm * 90.0)
                    $g.DrawArc($p1, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2), [float]$a0, 72.0)
                    $g.DrawArc($p2, [float]($cx - $rad * 0.55), [float]($cy - $rad * 0.55), [float]($rad * 1.1), [float]($rad * 1.1), [float]($a0 + 35.0), 65.0)
                }
                $g.FillEllipse($b2, [float]($cx - 16 * $env - 4), [float]($cy - 16 * $env - 4), [float](32 * $env + 8), [float](32 * $env + 8))
            }
        }

        $p1.Dispose(); $p2.Dispose(); $b1.Dispose(); $b2.Dispose()
    }

    $g.Dispose()
    $outPath = Join-Path $vfxDir "$($sk.id)_vfx.png"
    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

foreach ($sk in $skills) {
    Generate-SkillIcon $sk
    Generate-SkillVfx $sk
}

# ---------------------------------------------------------------------------
# 3. GENERATE 4 CLASS EMBLEMS (160x160 each)
# ---------------------------------------------------------------------------
$classSpecs = @(
    @{ id='swordsman'; c1='ff4460'; c2='ffd690'; bg='200c14' },
    @{ id='marksman';  c1='3ce8ad'; c2='d0fff0'; bg='0c1e1b' },
    @{ id='tank';      c1='f0b844'; c2='fff2ba'; bg='21180b' },
    @{ id='mage';      c1='a860ff'; c2='74e8ff'; bg='170d26' }
)
foreach ($cs in $classSpecs) {
    $bmp = New-Object System.Drawing.Bitmap(160, 160, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    Setup-Graphics $g $true
    $g.Clear([System.Drawing.Color]::Transparent)

    $bBg = New-Object System.Drawing.SolidBrush((HexColor $cs.bg 245))
    $g.FillEllipse($bBg, 8, 8, 144, 144)
    $c1 = HexColor $cs.c1 255
    $c2 = HexColor $cs.c2 255
    Draw-GlowCircle $g 80 80 68 (New-Color 150 $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
    $p1 = New-Object System.Drawing.Pen($c1, 8.0)
    $p1.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $p1.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $p2 = New-Object System.Drawing.Pen($c2, 3.5)
    $p2.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $p2.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $b2 = New-Object System.Drawing.SolidBrush($c2)

    switch ($cs.id) {
        'swordsman' {
            $g.DrawLine($p1, 38, 122, 122, 38)
            $g.DrawLine($p2, 42, 118, 118, 42)
            $g.DrawLine($p1, 48, 92, 68, 112)
            Draw-StarPoly $g 118 42 14 5 4 0 $b2
        }
        'marksman' {
            $g.DrawArc($p1, 32, 32, 92, 96, -70, 140)
            $g.DrawLine($p2, 90, 36, 90, 124)
            $g.DrawLine($p1, 38, 80, 124, 80)
            $g.DrawLine($p2, 42, 80, 120, 80)
            Draw-StarPoly $g 122 80 12 4 4 0 $b2
        }
        'tank' {
            $sh = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF(80, 26)),
                (New-Object System.Drawing.PointF(126, 44)),
                (New-Object System.Drawing.PointF(116, 98)),
                (New-Object System.Drawing.PointF(80, 134)),
                (New-Object System.Drawing.PointF(44, 98)),
                (New-Object System.Drawing.PointF(34, 44))
            )
            $g.FillPolygon((New-Object System.Drawing.SolidBrush((New-Color 95 $c1.R $c1.G $c1.B))), $sh)
            $g.DrawPolygon($p1, $sh)
            $g.DrawLine($p2, 80, 42, 80, 118)
            $g.DrawLine($p2, 54, 72, 106, 72)
        }
        'mage' {
            $g.DrawLine($p1, 46, 126, 108, 46)
            $g.DrawLine($p2, 48, 124, 106, 48)
            Draw-GlowCircle $g 108 46 28 (New-Color 220 $c2.R $c2.G $c2.B) (New-Color 0 $c1.R $c1.G $c1.B)
            Draw-StarPoly $g 108 46 22 8 6 0 $b2
        }
    }
    $pRing = New-Object System.Drawing.Pen($c1, 5.0)
    $g.DrawEllipse($pRing, 8, 8, 144, 144)
    $pRing2 = New-Object System.Drawing.Pen($c2, 2.0)
    $g.DrawEllipse($pRing2, 14, 14, 132, 132)
    $bBg.Dispose(); $p1.Dispose(); $p2.Dispose(); $b2.Dispose(); $pRing.Dispose(); $pRing2.Dispose()
    $g.Dispose()
    $bmp.Save((Join-Path $classesDir "$($cs.id).png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

# ---------------------------------------------------------------------------
# 4. GENERATE GACHA ASSETS (Banner, 12-frame Summon Portal, 4 Card Frames, Shard Icon)
# ---------------------------------------------------------------------------
# 4a. Gacha Banner (640x200)
$banner = New-Object System.Drawing.Bitmap(640, 200, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($banner)
Setup-Graphics $g $true
$bgGrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point(0, 0)), (New-Object System.Drawing.Point(640, 200)),
    (HexColor '140b24' 255), (HexColor '2c0e28' 255)
)
$g.FillRectangle($bgGrad, 0, 0, 640, 200)
$bgGrad.Dispose()
Draw-GlowCircle $g 320 100 180 (HexColor 'a048ff' 110) (HexColor '140b24' 0)
Draw-GlowCircle $g 320 100 95 (HexColor 'ffd064' 130) (HexColor 'a048ff' 0)
$pGold = New-Object System.Drawing.Pen((HexColor 'e8b858' 200), 2.5)
$g.DrawEllipse($pGold, 224, 4, 192, 192)
$g.DrawEllipse($pGold, 248, 28, 144, 144)
Draw-StarPoly $g 320 100 84 44 8 0.2 $null $pGold
$bStar = New-Object System.Drawing.SolidBrush((HexColor 'fff0b8' 180))
foreach ($pt in @(@(74,42), @(132,148), @(518,38), @(572,138), @(204,54), @(442,154), @(94,96), @(548,88))) {
    Draw-StarPoly $g $pt[0] $pt[1] 9 3 4 0 $bStar
}
$pBorder = New-Object System.Drawing.Pen((HexColor 'ffd064' 220), 4.0)
$g.DrawRectangle($pBorder, 2, 2, 636, 196)
$pGold.Dispose(); $bStar.Dispose(); $pBorder.Dispose(); $g.Dispose()
$banner.Save((Join-Path $gachaDir 'gacha_banner.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$banner.Dispose()

# 4b. Gacha 12-frame Summon Portal VFX (3072x256)
$gFrames = 12
$gVfx = New-Object System.Drawing.Bitmap((256 * $gFrames), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($gVfx)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $gFrames; $f++) {
    $t = $f / [double]($gFrames - 1)
    $cx = $f * 256.0 + 128.0
    $cy = 128.0
    $pulse = 0.55 + 0.45 * [Math]::Sin($t * [Math]::PI)
    $rad = 38.0 + $t * 78.0
    Draw-GlowCircle $g $cx $cy ($rad * 1.15) (New-Color ([int](195 * $pulse)) 180 96 255) (New-Color 0 180 96 255)
    Draw-GlowCircle $g $cx $cy ($rad * 0.72) (New-Color ([int](230 * $pulse)) 255 216 96) (New-Color 0 255 216 96)
    $pV = New-Object System.Drawing.Pen((New-Color ([int](235 * $pulse)) 255 216 110), 6.0)
    $pC = New-Object System.Drawing.Pen((New-Color ([int](215 * $pulse)) 140 235 255), 3.5)
    $g.DrawEllipse($pV, [float]($cx - $rad), [float]($cy - $rad), [float]($rad * 2), [float]($rad * 2))
    Draw-StarPoly $g $cx $cy ($rad * 0.96) ($rad * 0.46) 8 ($t * 3.14) $null $pV
    Draw-StarPoly $g $cx $cy ($rad * 0.70) ($rad * 0.28) 8 (-$t * 4.2) (New-Object System.Drawing.SolidBrush((New-Color ([int](210 * $pulse)) 255 245 200))) $pC
    $pV.Dispose(); $pC.Dispose()
}
$g.Dispose()
$gVfx.Save((Join-Path $gachaDir 'gacha_summon_vfx.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$gVfx.Dispose()

# 4c. 4 Rarity Card Frames (180x240)
foreach ($rar in @('common', 'rare', 'epic', 'legendary')) {
    $rp = $rarityColors[$rar]
    $card = New-Object System.Drawing.Bitmap(180, 240, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($card)
    Setup-Graphics $g $true
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Point(0, 0)), (New-Object System.Drawing.Point(0, 240)),
        (HexColor $rp.bg1 250), (HexColor $rp.bg2 255)
    )
    $g.FillRectangle($bg, 3, 3, 174, 234)
    $bg.Dispose()
    Draw-GlowCircle $g 90 92 84 (HexColor $rp.glow 115) (HexColor $rp.bg2 0)
    $pB = New-Object System.Drawing.Pen((HexColor $rp.border 255), 5.0)
    $g.DrawRectangle($pB, 3, 3, 174, 234)
    $pI = New-Object System.Drawing.Pen((HexColor $rp.glow 200), 2.0)
    $g.DrawRectangle($pI, 10, 10, 160, 220)
    $bC = New-Object System.Drawing.SolidBrush((HexColor $rp.border 255))
    Draw-StarPoly $g 90 12 10 4 4 0 $bC
    Draw-StarPoly $g 90 228 10 4 4 0 $bC
    $pB.Dispose(); $pI.Dispose(); $bC.Dispose(); $g.Dispose()
    $card.Save((Join-Path $gachaDir "frame_$rar.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $card.Dispose()
}

# 4d. Skill Shard Icon (96x96)
$shard = New-Object System.Drawing.Bitmap(96, 96, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($shard)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
Draw-GlowCircle $g 48 48 42 (HexColor '72e4ff' 150) (HexColor '72e4ff' 0)
$gem = [System.Drawing.PointF[]]@(
    (New-Object System.Drawing.PointF(48, 8)),
    (New-Object System.Drawing.PointF(78, 38)),
    (New-Object System.Drawing.PointF(62, 86)),
    (New-Object System.Drawing.PointF(34, 86)),
    (New-Object System.Drawing.PointF(18, 38))
)
$g.FillPolygon((New-Object System.Drawing.SolidBrush((HexColor '4cc8ff' 240))), $gem)
$facet = [System.Drawing.PointF[]]@(
    (New-Object System.Drawing.PointF(48, 8)),
    (New-Object System.Drawing.PointF(62, 42)),
    (New-Object System.Drawing.PointF(48, 80)),
    (New-Object System.Drawing.PointF(34, 42))
)
$g.FillPolygon((New-Object System.Drawing.SolidBrush((HexColor 'd8f8ff' 235))), $facet)
$pGem = New-Object System.Drawing.Pen((HexColor 'ffffff' 240), 3.0)
$g.DrawPolygon($pGem, $gem)
$pGem.Dispose(); $g.Dispose()
$shard.Save((Join-Path $gachaDir 'shard_icon.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$shard.Dispose()

# ---------------------------------------------------------------------------
# 5. GENERATE 5 ANIMATED TELEGRAPH INDICATOR SHEETS (10 frames each!)
# ---------------------------------------------------------------------------
# 5a. Leap Target Indicator Sheet (10 x 256x256)
$indFrames = 10
$leapInd = New-Object System.Drawing.Bitmap((256 * $indFrames), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($leapInd)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $indFrames; $f++) {
    $t = $f / [double]($indFrames - 1)
    $cx = $f * 256.0 + 128.0; $cy = 128.0
    $outerR = 106.0
    $innerR = 104.0 - $t * 82.0
    Draw-GlowCircle $g $cx $cy $outerR (New-Color ([int](50 + $t * 95)) 255 62 78) (New-Color 0 255 62 78)
    $pOut = New-Object System.Drawing.Pen((New-Color ([int](175 + $t * 75)) 255 82 96), 5.0)
    $pIn = New-Object System.Drawing.Pen((New-Color 245 255 224 148), 4.0)
    $g.DrawEllipse($pOut, [float]($cx - $outerR), [float]($cy - $outerR), [float]($outerR * 2), [float]($outerR * 2))
    $g.DrawEllipse($pIn, [float]($cx - $innerR), [float]($cy - $innerR), [float]($innerR * 2), [float]($innerR * 2))
    for ($k = 0; $k -lt 4; $k++) {
        $ang = $k * [Math]::PI * 0.5 + $t * 0.8
        $g.DrawLine($pIn, [float]($cx + [Math]::Cos($ang) * ($outerR + 8)), [float]($cy + [Math]::Sin($ang) * ($outerR + 8)), [float]($cx + [Math]::Cos($ang) * ($outerR - 22)), [float]($cy + [Math]::Sin($ang) * ($outerR - 22)))
    }
    Draw-StarPoly $g $cx $cy (16.0 + $t * 14.0) 6 4 ($t * 1.57) (New-Object System.Drawing.SolidBrush((New-Color 235 255 210 150)))
    $pOut.Dispose(); $pIn.Dispose()
}
$g.Dispose()
$leapInd.Save((Join-Path $indicatorsDir 'Leap Target Indicator Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$leapInd.Dispose()

# 5b. Charged Shot Sightline Sheet (10 x 384x128)
$shotInd = New-Object System.Drawing.Bitmap((384 * $indFrames), 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($shotInd)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $indFrames; $f++) {
    $t = $f / [double]($indFrames - 1)
    $x0 = $f * 384.0 + 16.0
    $x1 = $f * 384.0 + 368.0
    $cy = 64.0
    $pGlow = New-Object System.Drawing.Pen((New-Color ([int](80 + $t * 120)) 255 110 56), [float](24.0 - $t * 10.0))
    $pCore = New-Object System.Drawing.Pen((New-Color ([int](180 + $t * 75)) 255 236 168), [float](5.0 - $t * 1.5))
    $g.DrawLine($pGlow, [float]$x0, [float]$cy, [float]$x1, [float]$cy)
    $g.DrawLine($pCore, [float]$x0, [float]$cy, [float]$x1, [float]$cy)
    for ($c = 0; $c -lt 4; $c++) {
        $px = $x0 + ((($c * 0.25 + $t * 0.85) % 1.0) * 320.0)
        $g.DrawLine($pCore, [float]($px - 10), [float]($cy - 14), [float]$px, [float]$cy)
        $g.DrawLine($pCore, [float]($px - 10), [float]($cy + 14), [float]$px, [float]$cy)
    }
    $rLock = 34.0 - $t * 18.0
    $g.DrawEllipse($pCore, [float]($x1 - 24 - $rLock), [float]($cy - $rLock), [float]($rLock * 2), [float]($rLock * 2))
    $pGlow.Dispose(); $pCore.Dispose()
}
$g.Dispose()
$shotInd.Save((Join-Path $indicatorsDir 'Charged Shot Sightline Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$shotInd.Dispose()

# 5c. Boss AoE Circle Indicator Sheet (10 x 256x256)
$bossCircle = New-Object System.Drawing.Bitmap((256 * $indFrames), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bossCircle)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $indFrames; $f++) {
    $t = $f / [double]($indFrames - 1)
    $cx = $f * 256.0 + 128.0; $cy = 128.0
    $fillR = 16.0 + $t * 96.0
    Draw-GlowCircle $g $cx $cy 112 (New-Color ([int](55 + $t * 115)) 255 68 92) (New-Color 0 255 68 92)
    $bFill = New-Object System.Drawing.SolidBrush((New-Color ([int](45 + $t * 85)) 255 72 96))
    $g.FillEllipse($bFill, [float]($cx - $fillR), [float]($cy - $fillR), [float]($fillR * 2), [float]($fillR * 2))
    $pRing = New-Object System.Drawing.Pen((New-Color 235 255 110 128), 5.0)
    $pRune = New-Object System.Drawing.Pen((New-Color 230 255 228 168), 3.0)
    $g.DrawEllipse($pRing, [float]($cx - 110), [float]($cy - 110), 220, 220)
    Draw-StarPoly $g $cx $cy 104 72 6 ($t * 1.5) $null $pRune
    $bFill.Dispose(); $pRing.Dispose(); $pRune.Dispose()
}
$g.Dispose()
$bossCircle.Save((Join-Path $indicatorsDir 'Boss AoE Circle Indicator Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bossCircle.Dispose()

# 5d. Boss Cone Sweep Indicator Sheet (10 x 320x256)
$bossCone = New-Object System.Drawing.Bitmap((320 * $indFrames), 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bossCone)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $indFrames; $f++) {
    $t = $f / [double]($indFrames - 1)
    $ox = $f * 320.0 + 24.0; $oy = 128.0
    $reach = 274.0
    $fillReach = 60.0 + $t * 214.0
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddPie([float]($ox - $reach), [float]($oy - $reach), [float]($reach * 2), [float]($reach * 2), -36.0, 72.0)
    $g.FillPath((New-Object System.Drawing.SolidBrush((New-Color ([int](45 + $t * 70)) 255 72 92))), $path)
    $pathFill = New-Object System.Drawing.Drawing2D.GraphicsPath
    $pathFill.AddPie([float]($ox - $fillReach), [float]($oy - $fillReach), [float]($fillReach * 2), [float]($fillReach * 2), -36.0, 72.0)
    $g.FillPath((New-Object System.Drawing.SolidBrush((New-Color ([int](65 + $t * 95)) 255 150 110))), $pathFill)
    $pEdge = New-Object System.Drawing.Pen((New-Color 240 255 215 155), 4.5)
    $g.DrawPath($pEdge, $path)
    $path.Dispose(); $pathFill.Dispose(); $pEdge.Dispose()
}
$g.Dispose()
$bossCone.Save((Join-Path $indicatorsDir 'Boss Cone Sweep Indicator Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bossCone.Dispose()

# 5e. Boss Charge Lane Indicator Sheet (10 x 384x160)
$bossLane = New-Object System.Drawing.Bitmap((384 * $indFrames), 160, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bossLane)
Setup-Graphics $g $true
$g.Clear([System.Drawing.Color]::Transparent)
for ($f = 0; $f -lt $indFrames; $f++) {
    $t = $f / [double]($indFrames - 1)
    $x0 = $f * 384.0 + 16.0; $w = 352.0
    $bLane = New-Object System.Drawing.SolidBrush((New-Color ([int](52 + $t * 78)) 255 72 90))
    $g.FillRectangle($bLane, [float]$x0, 26, [float]$w, 108)
    $pSide = New-Object System.Drawing.Pen((New-Color 235 255 120 130), 4.0)
    $g.DrawLine($pSide, [float]$x0, 26, [float]($x0 + $w), 26)
    $g.DrawLine($pSide, [float]$x0, 134, [float]($x0 + $w), 134)
    $pChev = New-Object System.Drawing.Pen((New-Color 240 255 228 165), 6.0)
    $pChev.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $pChev.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    for ($c = 0; $c -lt 4; $c++) {
        $px = $x0 + ((($c * 0.25 + $t * 0.9) % 1.0) * ($w - 40.0)) + 20.0
        $g.DrawLine($pChev, [float]($px - 18), 44, [float]($px + 14), 80)
        $g.DrawLine($pChev, [float]($px - 18), 116, [float]($px + 14), 80)
    }
    $bLane.Dispose(); $pSide.Dispose(); $pChev.Dispose()
}
$g.Dispose()
$bossLane.Save((Join-Path $indicatorsDir 'Boss Charge Lane Indicator Sheet.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bossLane.Dispose()

# ---------------------------------------------------------------------------
# 6. UPGRADE ALL 9 MINI-BOSS ANIMATION SHEETS TO SMOOTH 10-12 FRAME ANIMATIONS
#    (with energy aura breathing, dynamic lunge/swing slash trails, hit sparks, ember dissolution)
# ---------------------------------------------------------------------------
$bossVisuals = @(
    @{ folder='Floor01_OssuaryGaoler';  c1='ffa838'; c2='ffe098'; role='melee' },
    @{ folder='Floor02_CryptMarksman';  c1='ff7a30'; c2='84bcff'; role='ranged' },
    @{ folder='Floor03_BoneCantor';     c1='58e8b4'; c2='d0fff0'; role='mage' },
    @{ folder='Floor04_IronJuggernaut'; c1='ff8830'; c2='ffdca0'; role='melee' },
    @{ folder='Floor05_FrostMatriarch'; c1='58d4ff'; c2='e4faff'; role='mage' },
    @{ folder='Floor06_PlagueHarvester';c1='84e838'; c2='e0ff98'; role='ranged' },
    @{ folder='Floor07_CrimsonArchon';  c1='ff3c28'; c2='ffd068'; role='mage' },
    @{ folder='Floor08_GraveHunter';    c1='c068ff'; c2='ffd8ff'; role='ranged' },
    @{ folder='Floor09_ChainWarden';    c1='ff5828'; c2='ffc878'; role='melee' }
)

function Make-UpgradedBossStrip([System.Drawing.Bitmap]$portrait, [string]$outPath, [string]$mode, [int]$frames, [System.Drawing.Color]$c1, [System.Drawing.Color]$c2, [string]$role) {
    $cell = 256
    $sheet = New-Object System.Drawing.Bitmap(($cell * $frames), $cell, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($sheet)
    Setup-Graphics $g $true
    $g.Clear([System.Drawing.Color]::Transparent)

    for ($f = 0; $f -lt $frames; $f++) {
        $t = if ($frames -gt 1) { $f / [double]($frames - 1) } else { 0.0 }
        $phase = $f * (2.0 * [Math]::PI / $frames)
        $ox = $f * $cell
        $cx = $ox + 128.0
        $cy = 128.0

        # Ground shadow
        $shadowScale = 1.0
        $dx = 0.0; $dy = 0.0; $sx = 1.0; $sy = 1.0; $rotDeg = 0.0; $alpha = 1.0; $whiteMix = 0.0

        switch ($mode) {
            'idle' {
                $bob = [Math]::Sin($phase)
                $dy = $bob * 5.0
                $sx = 1.0 - $bob * 0.025
                $sy = 1.0 + $bob * 0.032
                $rotDeg = [Math]::Sin($phase * 0.5) * 1.6
                $shadowScale = 1.0 - $bob * 0.06
            }
            'walk' {
                $stride = [Math]::Sin($phase)
                $hop = [Math]::Abs([Math]::Sin($phase))
                $dx = $stride * 8.0
                $dy = -$hop * 12.0 + 3.0
                $rotDeg = $stride * 6.2
                $sx = 1.0 + $hop * 0.035
                $sy = 1.0 - $hop * 0.03
                $shadowScale = 1.0 - $hop * 0.14
            }
            'attack' {
                if ($t -lt 0.35) {
                    $u = $t / 0.35
                    $dx = -$u * 18.0
                    $dy = -$u * 10.0
                    $rotDeg = -$u * 11.0
                    $sx = 1.0 - $u * 0.06
                    $sy = 1.0 + $u * 0.08
                } elseif ($t -lt 0.62) {
                    $u = ($t - 0.35) / 0.27
                    $dx = -18.0 + $u * 44.0
                    $dy = -10.0 + $u * 14.0
                    $rotDeg = -11.0 + $u * 23.0
                    $sx = 1.08 + $u * 0.06
                    $sy = 0.94
                } else {
                    $u = ($t - 0.62) / 0.38
                    $dx = 26.0 * (1.0 - $u)
                    $dy = 4.0 * (1.0 - $u)
                    $rotDeg = 12.0 * (1.0 - $u)
                    $sx = 1.0 + 0.08 * (1.0 - $u)
                    $sy = 1.0 - 0.04 * (1.0 - $u)
                }
            }
            'hurt' {
                $recoil = [Math]::Sin($t * [Math]::PI)
                $dx = -$recoil * 14.0
                $dy = -$recoil * 6.0
                $rotDeg = -$recoil * 12.0
                $whiteMix = $recoil * 0.65
            }
            'death' {
                $dy = $t * 44.0
                $rotDeg = $t * 78.0
                $sx = 1.0 + $t * 0.12
                $sy = [Math]::Max(0.18, 1.0 - $t * 0.72)
                $alpha = [Math]::Max(0.0, 1.0 - $t * 0.92)
                $shadowScale = [Math]::Max(0.2, 1.0 - $t * 0.8)
            }
        }

        # Soft ground shadow
        $shW = 112.0 * $shadowScale
        $shH = 28.0 * $shadowScale
        $bSh = New-Object System.Drawing.SolidBrush((New-Color ([int](105 * $alpha)) 10 6 14))
        $g.FillEllipse($bSh, [float]($cx + $dx * 0.4 - $shW * 0.5), [float](222.0 - $shH * 0.5), [float]$shW, [float]$shH)
        $bSh.Dispose()

        # Subtle role aura behind boss during idle/attack
        if ($mode -in @('idle', 'attack')) {
            $auraA = if ($mode -eq 'attack') { [int](65 + [Math]::Sin($t * [Math]::PI) * 125) } else { [int](38 + (0.5 + 0.5 * [Math]::Sin($phase)) * 34) }
            $auraR = if ($mode -eq 'attack') { 72.0 + [Math]::Sin($t * [Math]::PI) * 34.0 } else { 66.0 + [Math]::Sin($phase) * 8.0 }
            Draw-GlowCircle $g ($cx + $dx) ($cy + $dy) $auraR (New-Color $auraA $c1.R $c1.G $c1.B) (New-Color 0 $c1.R $c1.G $c1.B)
        }

        # Draw transformed boss portrait
        $state = $g.Save()
        $g.TranslateTransform([float]($cx + $dx), [float]($cy + 26.0 + $dy))
        $g.RotateTransform([float]$rotDeg)
        $g.ScaleTransform([float]$sx, [float]$sy)

        $ia = New-Object System.Drawing.Imaging.ImageAttributes
        $cm = New-Object System.Drawing.Imaging.ColorMatrix
        $cm.Matrix00 = [float](1.0 + $whiteMix * 0.7)
        $cm.Matrix11 = [float](1.0 + $whiteMix * 0.7)
        $cm.Matrix22 = [float](1.0 + $whiteMix * 0.7)
        $cm.Matrix33 = [float]$alpha
        if ($whiteMix -gt 0.05) {
            $cm.Matrix40 = [float]($whiteMix * 0.35)
            $cm.Matrix41 = [float]($whiteMix * 0.22)
            $cm.Matrix42 = [float]($whiteMix * 0.22)
        }
        $ia.SetColorMatrix($cm)
        $destRect = New-Object System.Drawing.Rectangle(-112, -138, 224, 224)
        $g.DrawImage($portrait, $destRect, 0, 0, $portrait.Width, $portrait.Height, [System.Drawing.GraphicsUnit]::Pixel, $ia)
        $ia.Dispose()
        $g.Restore($state)

        # Foreground dynamic VFX overlays per animation state!
        if ($mode -eq 'walk' -and ($f % 5 -eq 1 -or $f % 5 -eq 2)) {
            $bDust = New-Object System.Drawing.SolidBrush((New-Color 120 $c2.R $c2.G $c2.B))
            $g.FillEllipse($bDust, [float]($cx - 38 + $dx), 214, 16, 8)
            $g.FillEllipse($bDust, [float]($cx + 18 + $dx), 216, 12, 6)
            $bDust.Dispose()
        }
        if ($mode -eq 'attack' -and $t -ge 0.36 -and $t -le 0.82) {
            $u = ($t - 0.36) / 0.46
            $aS = [int]([Math]::Sin($u * [Math]::PI) * 235)
            $pArc1 = New-Object System.Drawing.Pen((New-Color $aS $c1.R $c1.G $c1.B), [float](14.0 * [Math]::Sin($u * [Math]::PI) + 3.0))
            $pArc1.StartCap = [System.Drawing.Drawing2D.LineCap]::Round; $pArc1.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
            $pArc2 = New-Object System.Drawing.Pen((New-Color $aS $c2.R $c2.G $c2.B), 4.0)
            if ($role -eq 'melee') {
                $g.DrawArc($pArc1, [float]($cx - 72), [float]($cy - 86), 178, 178, [float](-110 + $u * 65), 145)
                $g.DrawArc($pArc2, [float]($cx - 64), [float]($cy - 78), 162, 162, [float](-105 + $u * 65), 135)
            } elseif ($role -eq 'ranged') {
                Draw-GlowCircle $g ($cx + 58) ($cy - 6) (36.0 * [Math]::Sin($u * [Math]::PI) + 8.0) (New-Color $aS $c2.R $c2.G $c2.B) (New-Color 0 $c1.R $c1.G $c1.B)
                $g.DrawLine($pArc1, [float]($cx + 28), [float]($cy - 6), [float]($cx + 114), [float]($cy - 6))
                $g.DrawLine($pArc2, [float]($cx + 28), [float]($cy - 6), [float]($cx + 118), [float]($cy - 6))
            } else {
                $rMagic = 44.0 + $u * 52.0
                $g.DrawEllipse($pArc1, [float]($cx - $rMagic), [float]($cy - $rMagic * 0.48 + 38), [float]($rMagic * 2), [float]($rMagic * 0.96))
                Draw-StarPoly $g ($cx + 42) ($cy - 24) (26.0 * [Math]::Sin($u * [Math]::PI) + 6.0) 8 6 ($u * 3.14) (New-Object System.Drawing.SolidBrush((New-Color $aS $c2.R $c2.G $c2.B)))
            }
            $pArc1.Dispose(); $pArc2.Dispose()
        }
        if ($mode -eq 'hurt' -and $f -ge 1 -and $f -le 4) {
            $bSp = New-Object System.Drawing.SolidBrush((New-Color 225 255 230 170))
            Draw-StarPoly $g ($cx + 22) ($cy - 18) 18 6 4 ($t * 2.0) $bSp
            $bSp.Dispose()
        }
        if ($mode -eq 'death' -and $f -ge 2) {
            $bEmb = New-Object System.Drawing.SolidBrush((New-Color ([int]((1.0 - $t) * 235)) $c1.R $c1.G $c1.B))
            for ($k = 0; $k -lt 8; $k++) {
                $ex = $cx + [Math]::Sin($k * 1.9 + $f) * (24.0 + $t * 62.0)
                $ey = $cy + 36.0 - $t * (70.0 + ($k % 3) * 28.0)
                $g.FillEllipse($bEmb, [float]$ex, [float]$ey, 7, 7)
            }
            $bEmb.Dispose()
        }
    }

    $g.Dispose()
    $sheet.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
}

foreach ($bv in $bossVisuals) {
    $dir = Join-Path $miniBossRoot $bv.folder
    $portraitPath = Join-Path $dir 'portrait.png'
    if (Test-Path -LiteralPath $portraitPath) {
        $bytes = [System.IO.File]::ReadAllBytes($portraitPath)
        $ms = New-Object System.IO.MemoryStream(,$bytes)
        $portrait = New-Object System.Drawing.Bitmap($ms)
        $c1 = HexColor $bv.c1 255
        $c2 = HexColor $bv.c2 255
        Make-UpgradedBossStrip $portrait (Join-Path $dir 'idle_sheet.png')   'idle'   10 $c1 $c2 $bv.role
        Make-UpgradedBossStrip $portrait (Join-Path $dir 'walk_sheet.png')   'walk'   10 $c1 $c2 $bv.role
        Make-UpgradedBossStrip $portrait (Join-Path $dir 'attack_sheet.png') 'attack' 12 $c1 $c2 $bv.role
        Make-UpgradedBossStrip $portrait (Join-Path $dir 'hurt_sheet.png')   'hurt'    6 $c1 $c2 $bv.role
        Make-UpgradedBossStrip $portrait (Join-Path $dir 'death_sheet.png')  'death'  10 $c1 $c2 $bv.role
        $portrait.Dispose()
        $ms.Dispose()
    }
}

Write-Output 'CLASS_GACHA_INDICATORS_AND_UPGRADED_BOSSES_OK'
