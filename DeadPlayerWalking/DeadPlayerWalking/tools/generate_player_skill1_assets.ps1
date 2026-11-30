$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$skillSheetPath = Join-Path $projectRoot "ASSETS\SKILL ASSETS\Skill Animations.png"
$swordOutRoot = Join-Path $projectRoot "ASSETS\SKILL ASSETS\Sword Rending Dash"
$xbowOutRoot = Join-Path $projectRoot "ASSETS\SKILL ASSETS\Crossbow Phantom Vault"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class PlayerSkill1AssetGenerator
{
    private const int CellW = 320;
    private const int CellH = 360;
    private const int VfxW = 320;
    private const int VfxH = 240;

    public static void GenerateAll(string skillSheetPath, string swordOutRoot, string xbowOutRoot)
    {
        Directory.CreateDirectory(swordOutRoot);
        Directory.CreateDirectory(xbowOutRoot);

        using (var src = new Bitmap(skillSheetPath))
        {
            GenerateSwordRendingDash(src, swordOutRoot);
            GenerateCrossbowPhantomVault(src, xbowOutRoot);
        }

        GenerateRendingDashIcon(Path.Combine(swordOutRoot, "Rending Dash — Icon.png"));
        GeneratePhantomVaultIcon(Path.Combine(xbowOutRoot, "Phantom Vault — Icon.png"));
        Console.WriteLine("PLAYER_SKILL1_ASSETS_GENERATED_OK");
    }

    private static Bitmap ExtractCell(Bitmap sheet, int row, int col)
    {
        var cell = new Bitmap(CellW, CellH, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(cell))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(sheet, new Rectangle(0, 0, CellW, CellH), new Rectangle(col * CellW, row * CellH, CellW, CellH), GraphicsUnit.Pixel);
        }
        return cell;
    }

    private static Bitmap TintBitmap(Bitmap src, Color tint, float alpha)
    {
        var dst = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
        for (int y = 0; y < src.Height; y++)
        {
            for (int x = 0; x < src.Width; x++)
            {
                Color c = src.GetPixel(x, y);
                if (c.A > 20)
                {
                    int na = Math.Min(255, Math.Max(0, (int)(c.A * alpha)));
                    // Preserve slight luminance contrast from source pixel
                    float lum = (c.R * 0.299f + c.G * 0.587f + c.B * 0.114f) / 255f;
                    int r = Math.Min(255, (int)(tint.R * (0.55f + lum * 0.65f)));
                    int g = Math.Min(255, (int)(tint.G * (0.55f + lum * 0.65f)));
                    int b = Math.Min(255, (int)(tint.B * (0.55f + lum * 0.65f)));
                    dst.SetPixel(x, y, Color.FromArgb(na, r, g, b));
                }
            }
        }
        return dst;
    }

    private static void DrawShearedPose(Graphics g, Bitmap pose, float offsetX, float offsetY, float shearX, float scaleX, float scaleY)
    {
        var state = g.Save();
        // Anchor shear around foot pivot (CellW/2, CellH - 42)
        float pivotX = CellW * 0.5f;
        float pivotY = CellH - 42f;
        using (var m = new Matrix())
        {
            m.Translate(pivotX + offsetX, pivotY + offsetY);
            m.Shear(shearX, 0f);
            m.Scale(scaleX, scaleY);
            m.Translate(-pivotX, -pivotY);
            g.Transform = m;
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(pose, 0, 0, CellW, CellH);
        }
        g.Restore(state);
    }

    private static void SavePack(string outRoot, string subFolder, string sheetName, List<Bitmap> frames)
    {
        string dir = Path.Combine(outRoot, subFolder);
        Directory.CreateDirectory(dir);
        int fw = frames[0].Width, fh = frames[0].Height;
        using (var sheet = new Bitmap(fw * frames.Count, fh, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(sheet))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            for (int i = 0; i < frames.Count; i++)
            {
                g.DrawImage(frames[i], i * fw, 0, fw, fh);
                frames[i].Save(Path.Combine(dir, string.Format("frame_{0:D2}.png", i + 1)), ImageFormat.Png);
            }
            sheet.Save(Path.Combine(outRoot, sheetName), ImageFormat.Png);
        }
        foreach (var f in frames) f.Dispose();
    }

    // ==================== SWORD SKILL 1: RENDING DASH ====================
    private static void GenerateSwordRendingDash(Bitmap src, string outRoot)
    {
        // Compose 8 bespoke frame-by-frame mutilation-dash character poses using authentic hooded knight sprites
        // Row 3 = quick_slash, Row 4 = spinning_blade, Row 5 = ground_impact
        int[,] poseSpec = {
            {4, 0}, // Frame 1: low coiled crouch, blade drawn back
            {3, 2}, // Frame 2: explosive forward lunge launch
            {3, 3}, // Frame 3: mid-dash slashing rend #1
            {4, 3}, // Frame 4: mid-dash spinning cross-mutilation #2
            {3, 4}, // Frame 5: peak X-mutilation finisher #3
            {4, 5}, // Frame 6: skidding brake follow-through
            {3, 6}, // Frame 7: rising recovery
            {3, 7}  // Frame 8: ready guard
        };
        float[] shearVals = { 0.10f, -0.22f, -0.28f, -0.26f, -0.20f, -0.10f, -0.03f, 0.0f };
        float[] dxVals    = { -14f,   12f,    22f,    26f,    20f,    10f,     2f,    0f };
        float[] dyVals    = {   6f,   -4f,    -8f,    -6f,    -2f,     4f,     0f,    0f };

        var charFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var pose = ExtractCell(src, poseSpec[i, 0], poseSpec[i, 1]))
            {
                var frame = new Bitmap(CellW, CellH, PixelFormat.Format32bppArgb);
                using (var g = Graphics.FromImage(frame))
                {
                    g.Clear(Color.Transparent);
                    g.SmoothingMode = SmoothingMode.AntiAlias;

                    // Crimson energy buildup / velocity wake
                    if (i == 0)
                    {
                        DrawSoftGlow(g, 155f, 210f, 82f, 94f, Color.FromArgb(125, 220, 24, 58), Color.Transparent);
                    }
                    else if (i >= 1 && i <= 5)
                    {
                        // Twin trailing crimson phantom afterimages
                        using (var ghost1 = TintBitmap(pose, Color.FromArgb(255, 175, 18, 52), 0.34f))
                        using (var ghost2 = TintBitmap(pose, Color.FromArgb(255, 255, 58, 92), 0.56f))
                        {
                            DrawShearedPose(g, ghost1, dxVals[i] - 52f, dyVals[i], shearVals[i] * 1.1f, 1.0f, 1.0f);
                            DrawShearedPose(g, ghost2, dxVals[i] - 26f, dyVals[i], shearVals[i] * 1.05f, 1.0f, 1.0f);
                        }
                        DrawSoftGlow(g, 168f + dxVals[i], 200f, 110f, 78f, Color.FromArgb(140, 235, 26, 62), Color.Transparent);

                        // Horizontal dash speed streaks
                        var rng = new Random(2100 + i * 29);
                        for (int s = 0; s < 14; s++)
                        {
                            float sy = 100f + (float)rng.NextDouble() * 190f;
                            float sx = 12f + (float)rng.NextDouble() * 110f;
                            float len = 60f + (float)rng.NextDouble() * 110f;
                            using (var pen = new Pen(Color.FromArgb(145 + rng.Next(95), 255, 68 + rng.Next(90), 102), 1.8f + (float)rng.NextDouble() * 2.4f))
                                g.DrawLine(pen, sx, sy, sx + len, sy);
                        }
                    }

                    // Main sheared hooded warrior pose
                    DrawShearedPose(g, pose, dxVals[i], dyVals[i], shearVals[i], 1.0f, 1.0f);

                    // Mutilation crimson-steel crescent arcs layered in front of warrior!
                    if (i == 2)
                    {
                        DrawCrescentArc(g, 190f, 190f, 94f, -100f, 160f, 24f,
                            Color.FromArgb(225, 255, 36, 72), Color.FromArgb(245, 255, 234, 240));
                    }
                    else if (i == 3)
                    {
                        DrawCrescentArc(g, 192f, 198f, 102f, -45f, 175f, 26f,
                            Color.FromArgb(230, 255, 42, 78), Color.FromArgb(250, 255, 238, 244));
                        DrawSlashCut(g, new PointF(96f, 246f), new PointF(286f, 134f), 16f, Color.FromArgb(230, 255, 58, 92), Color.FromArgb(250, 255, 242, 246));
                    }
                    else if (i == 4)
                    {
                        // Brutal X-shaped cross-mutilation finisher
                        DrawSlashCut(g, new PointF(84f, 128f), new PointF(296f, 268f), 20f, Color.FromArgb(235, 255, 32, 68), Color.FromArgb(255, 255, 242, 246));
                        DrawSlashCut(g, new PointF(88f, 268f), new PointF(294f, 126f), 20f, Color.FromArgb(235, 255, 46, 82), Color.FromArgb(255, 255, 242, 246));
                        DrawStarburst(g, 196f, 196f, 52f, 8, Color.FromArgb(245, 255, 238, 242), Color.FromArgb(190, 255, 42, 76));
                    }
                    else if (i == 5)
                    {
                        DrawCrescentArc(g, 194f, 206f, 106f, -55f, 130f, 12f,
                            Color.FromArgb(145, 235, 38, 72), Color.FromArgb(170, 255, 210, 220));
                    }
                }
                charFrames.Add(frame);
            }
        }
        SavePack(outRoot, "frames", "Rending Dash — Character Sheet.png", charFrames);

        // Smooth directional 8-frame Rending Dash VFX overlay sheet (rotated along aim vector in game!)
        var vfxFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float env = (float)Math.Sin(Math.Min(1.0, t * 1.08) * Math.PI);
            var bmp = new Bitmap(VfxW, VfxH, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cy = VfxH * 0.5f;
                float headX = 76f + t * 212f;

                // Dark crimson-black dash wake ribbon
                DrawSoftGlow(g, headX - 42f, cy, 118f, 52f * Math.Max(0.25f, env), Color.FromArgb((int)(195 * env), 220, 18, 56), Color.Transparent);
                using (var gp = new GraphicsPath())
                {
                    float tailX = Math.Max(6f, headX - 210f);
                    gp.AddPolygon(new[] {
                        new PointF(tailX, cy),
                        new PointF(headX - 38f, cy - 42f * env),
                        new PointF(headX + 24f, cy),
                        new PointF(headX - 38f, cy + 42f * env)
                    });
                    using (var br = new LinearGradientBrush(new PointF(tailX, cy), new PointF(headX + 24f, cy),
                        Color.FromArgb(0, 120, 8, 36), Color.FromArgb((int)(225 * env), 255, 48, 84)))
                        g.FillPath(br, gp);
                }

                // Multi-stage crisscrossing mutilation slashes along the dash path
                if (i >= 1 && i <= 6)
                {
                    DrawSlashCut(g, new PointF(headX - 110f, cy - 66f), new PointF(headX + 22f, cy + 54f), 16f * env,
                        Color.FromArgb((int)(235 * env), 255, 36, 72), Color.FromArgb((int)(250 * env), 255, 236, 242));
                }
                if (i >= 2 && i <= 6)
                {
                    DrawSlashCut(g, new PointF(headX - 96f, cy + 62f), new PointF(headX + 28f, cy - 56f), 17f * env,
                        Color.FromArgb((int)(235 * env), 255, 48, 86), Color.FromArgb((int)(250 * env), 255, 240, 245));
                }
                if (i >= 3 && i <= 5)
                {
                    DrawCrescentArc(g, headX - 26f, cy, 68f + (i - 3) * 14f, -72f, 144f, 18f * env,
                        Color.FromArgb((int)(235 * env), 255, 42, 76), Color.FromArgb((int)(250 * env), 255, 235, 240));
                }

                // Flying metallic & crimson sparks
                var rng = new Random(2500 + i * 37);
                for (int k = 0; k < 20; k++)
                {
                    float sx = Math.Max(8f, headX - (float)rng.NextDouble() * 195f);
                    float sy = cy + ((float)rng.NextDouble() * 2f - 1f) * 68f;
                    float len = 10f + (float)rng.NextDouble() * 24f;
                    using (var pen = new Pen(k % 3 == 0 ? Color.FromArgb((int)(240 * env), 255, 236, 212) : Color.FromArgb((int)(225 * env), 255, 62, 98), 2.0f))
                        g.DrawLine(pen, sx, sy, sx - len, sy + ((float)rng.NextDouble() - 0.5f) * 8f);
                }
            }
            vfxFrames.Add(bmp);
        }
        SavePack(outRoot, "vfx_frames", "Rending Dash — VFX Sheet.png", vfxFrames);
    }

    // ==================== CROSSBOW SKILL 1: PHANTOM VAULT ====================
    private static void GenerateCrossbowPhantomVault(Bitmap src, string outRoot)
    {
        // Row 0 = quick_draw, Row 1 = volley, Row 2 = shadow_shot
        int[,] poseSpec = {
            {1, 0}, // Frame 1: agile crouch charge
            {2, 5}, // Frame 2: low phantom vault launch
            {0, 3}, // Frame 3: mid-air dash aim & first spectral burst
            {0, 4}, // Frame 4: peak phantom glide firing twin emerald bolts
            {2, 3}, // Frame 5: streamlined spectral phase-drift
            {0, 5}, // Frame 6: sleek acrobatic braking slide
            {0, 6}, // Frame 7: rising hunter guard
            {0, 7}  // Frame 8: ready stance
        };
        float[] shearVals = { 0.08f, -0.24f, -0.22f, -0.18f, -0.20f, -0.12f, -0.04f, 0.0f };
        float[] dxVals    = { -12f,   14f,    18f,    18f,     4f,     8f,     2f,    0f };
        float[] dyVals    = {   6f,  -16f,   -20f,   -14f,   -10f,     2f,     0f,    0f };

        var charFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var pose = ExtractCell(src, poseSpec[i, 0], poseSpec[i, 1]))
            {
                var frame = new Bitmap(CellW, CellH, PixelFormat.Format32bppArgb);
                using (var g = Graphics.FromImage(frame))
                {
                    g.Clear(Color.Transparent);
                    g.SmoothingMode = SmoothingMode.AntiAlias;

                    // Spectral emerald phase ring on launch (frames 1..2)
                    if (i == 0 || i == 1)
                    {
                        float rx = i == 0 ? 156f : 112f;
                        float r = i == 0 ? 48f : 74f;
                        DrawSoftGlow(g, rx, 206f, r * 1.2f, r * 1.1f, Color.FromArgb(140, 42, 235, 195), Color.Transparent);
                        using (var p = new Pen(Color.FromArgb(220, 114, 245, 212), 4.0f))
                            g.DrawEllipse(p, rx - r * 0.45f, 206f - r * 0.85f, r * 0.9f, r * 1.7f);
                    }

                    // Dual emerald-cyan phantom afterimages during vault-glide frames 1..5
                    if (i >= 1 && i <= 5)
                    {
                        using (var ghost1 = TintBitmap(pose, Color.FromArgb(255, 36, 188, 168), 0.36f))
                        using (var ghost2 = TintBitmap(pose, Color.FromArgb(255, 114, 248, 214), 0.58f))
                        {
                            DrawShearedPose(g, ghost1, dxVals[i] - 54f, dyVals[i] + 6f, shearVals[i] * 1.1f, 1.0f, 1.0f);
                            DrawShearedPose(g, ghost2, dxVals[i] - 26f, dyVals[i] + 3f, shearVals[i] * 1.05f, 1.0f, 1.0f);
                        }
                        DrawSoftGlow(g, 166f + dxVals[i], 192f + dyVals[i], 96f, 82f, Color.FromArgb(130, 56, 238, 198), Color.Transparent);

                        // Silky curved emerald wind ribbons
                        using (var pen = new Pen(Color.FromArgb(190, 114, 246, 212), 3.2f))
                        {
                            g.DrawBezier(pen, 26f, 210f, 92f, 154f + i * 8f, 178f, 224f - i * 6f, 274f, 176f);
                        }
                        using (var pen2 = new Pen(Color.FromArgb(150, 210, 255, 242), 1.8f))
                        {
                            g.DrawBezier(pen2, 34f, 238f, 110f, 202f, 186f, 168f, 282f, 196f);
                        }
                    }

                    // Main hooded crossbowman pose
                    DrawShearedPose(g, pose, dxVals[i], dyVals[i], shearVals[i], 1.0f, 1.0f);

                    // Luminous spectral crossbow muzzle starburst on firing frames 2..4
                    if (i == 2 || i == 3 || i == 4)
                    {
                        float mx = 236f + dxVals[i] * 0.6f;
                        float my = 166f + dyVals[i];
                        DrawStarburst(g, mx, my, i == 3 ? 46f : 34f, 8, Color.FromArgb(245, 228, 255, 248), Color.FromArgb(205, 52, 240, 198));
                        // Emerald tracer lines shooting forward
                        using (var boltPen = new Pen(Color.FromArgb(230, 140, 255, 226), 3.0f))
                        {
                            g.DrawLine(boltPen, mx, my, Math.Min(CellW - 6f, mx + 68f), my - 12f);
                            g.DrawLine(boltPen, mx, my, Math.Min(CellW - 6f, mx + 76f), my);
                            g.DrawLine(boltPen, mx, my, Math.Min(CellW - 6f, mx + 68f), my + 12f);
                        }
                    }
                    else if (i == 5)
                    {
                        // Ground landing spectral dust sparks
                        DrawSoftGlow(g, 168f, 298f, 68f, 22f, Color.FromArgb(140, 90, 245, 210), Color.Transparent);
                    }
                }
                charFrames.Add(frame);
            }
        }
        SavePack(outRoot, "frames", "Phantom Vault — Character Sheet.png", charFrames);

        // Smooth directional 8-frame Phantom Vault VFX overlay sheet (rotated along aim/dash vector!)
        var vfxFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float env = (float)Math.Sin(Math.Min(1.0, t * 1.08) * Math.PI);
            var bmp = new Bitmap(VfxW, VfxH, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cy = VfxH * 0.5f;
                float headX = 72f + t * 218f;

                // Expanding spectral phase portal at origin (frames 0..4)
                if (i <= 4)
                {
                    float pt = i / 4.0f;
                    float pa = 1.0f - pt * 0.78f;
                    float pr = 22f + pt * 46f;
                    DrawSoftGlow(g, 52f, cy, pr * 0.9f, pr * 1.35f, Color.FromArgb((int)(185 * pa), 46, 232, 192), Color.Transparent);
                    using (var pp = new Pen(Color.FromArgb((int)(240 * pa), 165, 255, 236), 4.0f * pa))
                        g.DrawEllipse(pp, 52f - pr * 0.38f, cy - pr, pr * 0.76f, pr * 2f);
                }

                // Flowing emerald-cyan spectral slipstream tunnel
                DrawSoftGlow(g, headX - 48f, cy, 124f, 48f * Math.Max(0.25f, env), Color.FromArgb((int)(185 * env), 44, 232, 192), Color.Transparent);
                using (var gp = new GraphicsPath())
                {
                    float tailX = Math.Max(14f, headX - 205f);
                    gp.AddPolygon(new[] {
                        new PointF(tailX, cy),
                        new PointF(headX - 42f, cy - 34f * env),
                        new PointF(headX + 22f, cy),
                        new PointF(headX - 42f, cy + 34f * env)
                    });
                    using (var br = new LinearGradientBrush(new PointF(tailX, cy), new PointF(headX + 22f, cy),
                        Color.FromArgb(0, 22, 145, 138), Color.FromArgb((int)(215 * env), 114, 248, 214)))
                        g.FillPath(br, gp);
                }

                // Dual intertwining sine-wave energy ribbons
                var wave1 = new PointF[18];
                var wave2 = new PointF[18];
                for (int p = 0; p < 18; p++)
                {
                    float u = p / 17f;
                    float wx = Math.Max(18f, headX - 190f) + u * Math.Min(195f, headX);
                    float amp = 28f * (float)Math.Sin(u * Math.PI) * env;
                    float ph = u * 9.5f - t * 8.0f;
                    wave1[p] = new PointF(wx, cy + (float)Math.Sin(ph) * amp);
                    wave2[p] = new PointF(wx, cy - (float)Math.Sin(ph) * amp * 0.85f);
                }
                using (var p1 = new Pen(Color.FromArgb((int)(235 * env), 130, 255, 224), 3.6f))
                using (var p2 = new Pen(Color.FromArgb((int)(205 * env), 220, 255, 246), 2.0f))
                {
                    g.DrawCurve(p1, wave1);
                    g.DrawCurve(p2, wave2);
                }

                // Star-flare muzzle & diamond spectral motes
                DrawStarburst(g, headX, cy, 42f * env, 8, Color.FromArgb((int)(245 * env), 232, 255, 248), Color.FromArgb((int)(195 * env), 52, 238, 198));
                var rng = new Random(3100 + i * 41);
                for (int m = 0; m < 16; m++)
                {
                    float mx = Math.Max(14f, headX - (float)rng.NextDouble() * 195f);
                    float my = cy + ((float)rng.NextDouble() * 2f - 1f) * 60f;
                    float r = 2.5f + (float)rng.NextDouble() * 4.0f;
                    DrawDiamond(g, mx, my, r, Color.FromArgb((int)(235 * env), 185, 255, 238));
                }
            }
            vfxFrames.Add(bmp);
        }
        SavePack(outRoot, "vfx_frames", "Phantom Vault — VFX Sheet.png", vfxFrames);
    }

    // ==================== DARK-GOTHIC SKILL ICONS (256x256) ====================
    private static void GenerateRendingDashIcon(string outPath)
    {
        const int sz = 256;
        using (var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            DrawGothicIconBackdrop(g, sz, Color.FromArgb(255, 36, 10, 18), Color.FromArgb(255, 16, 6, 12), Color.FromArgb(255, 210, 38, 68));

            // Speed streaks
            for (int i = 0; i < 9; i++)
            {
                float y = 52f + i * 19f;
                using (var p = new Pen(Color.FromArgb(90 + (i % 3) * 45, 255, 62, 94), 2.5f))
                    g.DrawLine(p, 26f, y + 18f, 130f + (i % 4) * 22f, y - 10f);
            }

            // Blazing twin X-mutilation slashes
            DrawSlashCut(g, new PointF(40f, 196f), new PointF(216f, 52f), 26f, Color.FromArgb(240, 255, 38, 72), Color.FromArgb(255, 255, 236, 240));
            DrawSlashCut(g, new PointF(46f, 64f), new PointF(212f, 204f), 22f, Color.FromArgb(230, 235, 34, 68), Color.FromArgb(250, 255, 224, 232));

            // Forged steel sword blade streaking across diagonal
            using (var gp = new GraphicsPath())
            {
                gp.AddPolygon(new[] {
                    new PointF(64f, 196f), new PointF(186f, 52f), new PointF(214f, 44f),
                    new PointF(204f, 72f), new PointF(82f, 212f)
                });
                using (var br = new LinearGradientBrush(new PointF(64, 212), new PointF(214, 44),
                    Color.FromArgb(255, 115, 118, 130), Color.FromArgb(255, 245, 244, 250)))
                    g.FillPath(br, gp);
                using (var p = new Pen(Color.FromArgb(255, 255, 86, 112), 2.5f))
                    g.DrawPath(p, gp);
            }
            // Crossguard & hilt
            using (var guard = new Pen(Color.FromArgb(255, 215, 175, 124), 9f))
                g.DrawLine(guard, 54f, 168f, 102f, 216f);
            using (var hilt = new Pen(Color.FromArgb(255, 128, 36, 48), 9f))
                g.DrawLine(hilt, 74f, 196f, 46f, 224f);

            DrawStarburst(g, 164f, 114f, 38f, 8, Color.FromArgb(245, 255, 242, 245), Color.FromArgb(190, 255, 42, 76));
            DrawGothicIconFrame(g, sz, Color.FromArgb(255, 168, 114, 86), Color.FromArgb(255, 255, 78, 104));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    private static void GeneratePhantomVaultIcon(string outPath)
    {
        const int sz = 256;
        using (var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            DrawGothicIconBackdrop(g, sz, Color.FromArgb(255, 10, 34, 34), Color.FromArgb(255, 7, 16, 20), Color.FromArgb(255, 58, 232, 194));

            // Spectral phase ring behind
            using (var rp = new Pen(Color.FromArgb(225, 114, 248, 214), 5.0f))
                g.DrawEllipse(rp, 34f, 54f, 64f, 148f);
            using (var rp2 = new Pen(Color.FromArgb(145, 220, 255, 246), 2.5f))
                g.DrawEllipse(rp2, 44f, 68f, 44f, 120f);

            // Triple glowing emerald spectral bolt streaks fanning out
            DrawSlashCut(g, new PointF(68f, 128f), new PointF(224f, 68f), 14f, Color.FromArgb(230, 56, 238, 198), Color.FromArgb(255, 230, 255, 248));
            DrawSlashCut(g, new PointF(62f, 128f), new PointF(232f, 128f), 18f, Color.FromArgb(245, 86, 248, 214), Color.FromArgb(255, 240, 255, 252));
            DrawSlashCut(g, new PointF(68f, 128f), new PointF(224f, 188f), 14f, Color.FromArgb(230, 56, 238, 198), Color.FromArgb(255, 230, 255, 248));

            // Stylized Warden Crossbow silhouette glowing with emerald edge
            using (var bow = new Pen(Color.FromArgb(255, 205, 178, 140), 9f))
                g.DrawArc(bow, 92f, 58f, 92f, 140f, -72f, 144f);
            using (var bowEdge = new Pen(Color.FromArgb(255, 130, 255, 224), 3.0f))
                g.DrawArc(bowEdge, 94f, 60f, 92f, 140f, -72f, 144f);
            using (var stock = new Pen(Color.FromArgb(255, 132, 92, 74), 12f))
                g.DrawLine(stock, 68f, 128f, 184f, 128f);
            using (var rail = new Pen(Color.FromArgb(255, 225, 255, 246), 3.5f))
                g.DrawLine(rail, 92f, 128f, 196f, 128f);

            DrawStarburst(g, 196f, 128f, 36f, 8, Color.FromArgb(250, 236, 255, 250), Color.FromArgb(200, 52, 238, 198));
            DrawGothicIconFrame(g, sz, Color.FromArgb(255, 128, 152, 144), Color.FromArgb(255, 114, 246, 212));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    private static void DrawGothicIconBackdrop(Graphics g, int sz, Color c1, Color c2, Color glow)
    {
        using (var br = new LinearGradientBrush(new PointF(0, 0), new PointF(sz, sz), c1, c2))
            g.FillRectangle(br, 14, 14, sz - 28, sz - 28);
        DrawSoftGlow(g, sz * 0.52f, sz * 0.5f, 108f, 108f, Color.FromArgb(110, glow), Color.Transparent);
    }

    private static void DrawGothicIconFrame(Graphics g, int sz, Color metal, Color accent)
    {
        using (var dark = new Pen(Color.FromArgb(255, 14, 10, 16), 16f))
            g.DrawRectangle(dark, 8, 8, sz - 16, sz - 16);
        using (var outer = new Pen(metal, 5f))
            g.DrawRectangle(outer, 12, 12, sz - 24, sz - 24);
        using (var inner = new Pen(Color.FromArgb(180, accent), 2f))
            g.DrawRectangle(inner, 18, 18, sz - 36, sz - 36);
        // Corner rivets
        int[] pts = { 16, sz - 16 };
        foreach (int x in pts)
            foreach (int y in pts)
                using (var b = new SolidBrush(Color.FromArgb(255, 224, 192, 152)))
                    g.FillEllipse(b, x - 5, y - 5, 10, 10);
    }

    // ==================== VFX HELPERS ====================
    private static void DrawSoftGlow(Graphics g, float cx, float cy, float rx, float ry, Color centerColor, Color edgeColor)
    {
        if (rx < 1f || ry < 1f || centerColor.A <= 1) return;
        using (var gp = new GraphicsPath())
        {
            gp.AddEllipse(cx - rx, cy - ry, rx * 2f, ry * 2f);
            using (var pgb = new PathGradientBrush(gp))
            {
                pgb.CenterPoint = new PointF(cx, cy);
                pgb.CenterColor = centerColor;
                pgb.SurroundColors = new[] { edgeColor };
                g.FillPath(pgb, gp);
            }
        }
    }

    private static void DrawCrescentArc(Graphics g, float cx, float cy, float radius, float startDeg, float sweepDeg, float thickness, Color outerCol, Color coreCol)
    {
        if (thickness < 1f) return;
        int steps = 26;
        var oPts = new List<PointF>();
        var iPts = new List<PointF>();
        for (int i = 0; i <= steps; i++)
        {
            float u = i / (float)steps;
            double a = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            float tap = (float)Math.Sin(u * Math.PI);
            oPts.Add(new PointF(cx + (float)Math.Cos(a) * (radius + thickness * 0.5f * tap), cy + (float)Math.Sin(a) * (radius + thickness * 0.5f * tap)));
            iPts.Add(new PointF(cx + (float)Math.Cos(a) * (radius - thickness * 0.65f * tap), cy + (float)Math.Sin(a) * (radius - thickness * 0.65f * tap)));
        }
        iPts.Reverse();
        oPts.AddRange(iPts);
        using (var gp = new GraphicsPath()) { gp.AddPolygon(oPts.ToArray()); using (var b = new SolidBrush(outerCol)) g.FillPath(b, gp); }

        var co = new List<PointF>();
        var ci = new List<PointF>();
        for (int i = 0; i <= steps; i++)
        {
            float u = i / (float)steps;
            double a = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            float tap = (float)Math.Sin(u * Math.PI);
            co.Add(new PointF(cx + (float)Math.Cos(a) * (radius + thickness * 0.34f * tap), cy + (float)Math.Sin(a) * (radius + thickness * 0.34f * tap)));
            ci.Add(new PointF(cx + (float)Math.Cos(a) * (radius + thickness * 0.02f * tap), cy + (float)Math.Sin(a) * (radius + thickness * 0.02f * tap)));
        }
        ci.Reverse();
        co.AddRange(ci);
        using (var gp = new GraphicsPath()) { gp.AddPolygon(co.ToArray()); using (var b = new SolidBrush(coreCol)) g.FillPath(b, gp); }
    }

    private static void DrawSlashCut(Graphics g, PointF a, PointF b, float width, Color outerCol, Color coreCol)
    {
        float dx = b.X - a.X, dy = b.Y - a.Y;
        float len = Math.Max(1f, (float)Math.Sqrt(dx * dx + dy * dy));
        float nx = -dy / len, ny = dx / len;
        PointF mid = new PointF((a.X + b.X) * 0.5f, (a.Y + b.Y) * 0.5f);

        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(new[] {
                a,
                new PointF(mid.X + nx * width * 0.55f, mid.Y + ny * width * 0.55f),
                b,
                new PointF(mid.X - nx * width * 0.55f, mid.Y - ny * width * 0.55f)
            });
            using (var br = new SolidBrush(outerCol)) g.FillPath(br, gp);
        }
        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(new[] {
                a,
                new PointF(mid.X + nx * width * 0.22f, mid.Y + ny * width * 0.22f),
                b,
                new PointF(mid.X - nx * width * 0.22f, mid.Y - ny * width * 0.22f)
            });
            using (var br = new SolidBrush(coreCol)) g.FillPath(br, gp);
        }
    }

    private static void DrawStarburst(Graphics g, float cx, float cy, float radius, int rays, Color coreColor, Color glowColor)
    {
        DrawSoftGlow(g, cx, cy, radius * 0.85f, radius * 0.85f, glowColor, Color.Transparent);
        for (int r = 0; r < rays; r++)
        {
            double a = r * (Math.PI * 2.0 / rays);
            float len = (r % 2 == 0) ? radius : radius * 0.58f;
            float px = (float)-Math.Sin(a) * 3.5f, py = (float)Math.Cos(a) * 3.5f;
            using (var gp = new GraphicsPath())
            {
                gp.AddPolygon(new[] {
                    new PointF(cx - px, cy - py),
                    new PointF(cx + (float)Math.Cos(a) * len, cy + (float)Math.Sin(a) * len),
                    new PointF(cx + px, cy + py)
                });
                using (var b = new SolidBrush(coreColor)) g.FillPath(b, gp);
            }
        }
    }

    private static void DrawDiamond(Graphics g, float cx, float cy, float r, Color col)
    {
        using (var b = new SolidBrush(col))
            g.FillPolygon(b, new[] {
                new PointF(cx, cy - r), new PointF(cx + r * 0.7f, cy),
                new PointF(cx, cy + r), new PointF(cx - r * 0.7f, cy)
            });
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies @("System.Drawing.dll")
[PlayerSkill1AssetGenerator]::GenerateAll($skillSheetPath, $swordOutRoot, $xbowOutRoot)
