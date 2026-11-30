$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$bossSrcPath = Join-Path $projectRoot "ASSETS\BOSS ASSETS\Asset 26 — Floor 10 boss animations.png"
$bossOutRoot = Join-Path $projectRoot "ASSETS\BOSS ASSETS\Hollow Warden"
$vfxOutRoot = Join-Path $projectRoot "ASSETS\VISUAL EFFECTS ASSETS\Boss Skills"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class BossAssetGenerator
{
    private const int BossCell = 256;

    public static void GenerateAll(string bossSrcPath, string bossOutRoot, string vfxOutRoot)
    {
        Directory.CreateDirectory(bossOutRoot);
        Directory.CreateDirectory(vfxOutRoot);

        using (var src = new Bitmap(bossSrcPath))
        {
            // 1. Complete Frame-by-Frame Hollow Warden Boss Animations (uniform 256x256 frames + individual frame PNGs)
            GenerateBossAnimations(src, bossOutRoot);
        }

        // 2. Detailed Frame-by-Frame Boss Skill VFX (sheets + individual frame PNGs)
        GenerateBossAuraRingVfx(vfxOutRoot);
        GenerateRiftVolleyVfx(vfxOutRoot);
        GenerateRiftBoltVfx(vfxOutRoot);
        GenerateSigilBurstVfx(vfxOutRoot);
        GenerateSanguineSweepVfx(vfxOutRoot);
        GenerateAbyssalChargeVfx(vfxOutRoot);
        GenerateEnrageNovaVfx(vfxOutRoot);

        Console.WriteLine("BOSS_ASSETS_GENERATED_OK");
    }

    private static Bitmap ExtractCrop(Bitmap src, int x0, int y0, int x1, int y1)
    {
        x0 = Math.Max(0, x0);
        y0 = Math.Max(0, y0);
        x1 = Math.Min(src.Width - 1, x1);
        y1 = Math.Min(src.Height - 1, y1);
        int w = Math.Max(1, x1 - x0 + 1);
        int h = Math.Max(1, y1 - y0 + 1);
        var crop = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(crop))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(src, new Rectangle(0, 0, w, h), new Rectangle(x0, y0, w, h), GraphicsUnit.Pixel);
        }
        return crop;
    }

    // Trim transparent margins and align bottom-center onto uniform 256x256 cell
    private static Bitmap NormalizeBossFrame(Bitmap crop, float scale, float offsetX, float offsetY, bool addEmberAura, int seed, float glowIntensity)
    {
        int minX = crop.Width, minY = crop.Height, maxX = -1, maxY = -1;
        for (int y = 0; y < crop.Height; y++)
        {
            for (int x = 0; x < crop.Width; x++)
            {
                if (crop.GetPixel(x, y).A > 25)
                {
                    if (x < minX) minX = x;
                    if (y < minY) minY = y;
                    if (x > maxX) maxX = x;
                    if (y > maxY) maxY = y;
                }
            }
        }
        if (maxX < minX)
        {
            minX = 0; minY = 0; maxX = crop.Width - 1; maxY = crop.Height - 1;
        }
        int tw = maxX - minX + 1;
        int th = maxY - minY + 1;

        var cell = new Bitmap(BossCell, BossCell, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(cell))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;

            float drawW = tw * scale;
            float drawH = th * scale;
            // Clamp if oversized while keeping foot baseline at y = 238
            if (drawW > BossCell - 12)
            {
                float s = (BossCell - 12) / drawW;
                drawW *= s; drawH *= s;
            }
            if (drawH > BossCell - 14)
            {
                float s = (BossCell - 14) / drawH;
                drawW *= s; drawH *= s;
            }

            float footY = 238f + offsetY;
            float destX = (BossCell - drawW) * 0.5f + offsetX;
            float destY = footY - drawH;

            // Subtle dark crimson grounding shadow & ambient ember halo behind boss
            if (addEmberAura)
            {
                DrawSoftGlow(g, BossCell * 0.5f + offsetX, footY - 8f, 64f, 18f, Color.FromArgb((int)(120 * glowIntensity), 24, 4, 14), Color.Transparent);
                DrawSoftGlow(g, BossCell * 0.5f + offsetX, destY + drawH * 0.48f, 76f, 84f, Color.FromArgb((int)(70 * glowIntensity), 210, 22, 58), Color.Transparent);
            }

            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(crop, new RectangleF(destX, destY, drawW, drawH), new RectangleF(minX, minY, tw, th), GraphicsUnit.Pixel);

            if (addEmberAura && glowIntensity > 0.2f)
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                var rng = new Random(seed);
                int sparkCount = (int)(10 * glowIntensity);
                for (int i = 0; i < sparkCount; i++)
                {
                    float sx = destX + (float)rng.NextDouble() * drawW;
                    float sy = destY + (float)rng.NextDouble() * drawH;
                    float r = 1.3f + (float)rng.NextDouble() * 2.2f;
                    int a = (int)((110 + rng.Next(125)) * Math.Min(1f, glowIntensity));
                    using (var b = new SolidBrush(Color.FromArgb(a, 255, 88 + rng.Next(95), 115 + rng.Next(60))))
                        g.FillEllipse(b, sx - r, sy - r, r * 2f, r * 2f);
                }
            }
        }
        return cell;
    }

    private static Bitmap TintSilhouette(Bitmap src, Color tint, float alpha)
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
                    dst.SetPixel(x, y, Color.FromArgb(na, tint.R, tint.G, tint.B));
                }
            }
        }
        return dst;
    }

    private static void SaveAnimationPack(string rootDir, string folderName, string sheetFileName, List<Bitmap> frames)
    {
        string subDir = Path.Combine(rootDir, folderName);
        Directory.CreateDirectory(subDir);
        int fw = frames[0].Width;
        int fh = frames[0].Height;
        using (var sheet = new Bitmap(fw * frames.Count, fh, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(sheet))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            for (int i = 0; i < frames.Count; i++)
            {
                g.DrawImage(frames[i], i * fw, 0, fw, fh);
                string framePath = Path.Combine(subDir, string.Format("frame_{0:D2}.png", i + 1));
                frames[i].Save(framePath, ImageFormat.Png);
            }
            string sheetPath = Path.Combine(rootDir, sheetFileName);
            sheet.Save(sheetPath, ImageFormat.Png);
        }
        foreach (var f in frames) f.Dispose();
    }

    private static void GenerateBossAnimations(Bitmap src, string bossOutRoot)
    {
        const float baseScale = 1.28f;

        // 1. IDLE (8 frames)
        int[,] idleBoxes = {
            {20,4,153,168}, {161,4,292,168}, {305,4,430,168}, {443,4,568,168},
            {582,4,704,168}, {720,4,843,168}, {857,4,986,168}, {997,4,1127,168}
        };
        var idleFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, idleBoxes[i,0], idleBoxes[i,1], idleBoxes[i,2], idleBoxes[i,3]))
            {
                float bob = (float)Math.Sin(i * Math.PI * 2.0 / 8.0) * 1.5f;
                float pulse = 0.65f + 0.35f * (float)Math.Sin(i * Math.PI * 2.0 / 8.0);
                idleFrames.Add(NormalizeBossFrame(c, baseScale, 0f, bob, true, 100 + i, pulse));
            }
        }
        SaveAnimationPack(bossOutRoot, "Idle", "Hollow Warden — Idle Sheet.png", idleFrames);

        // 2. WALK (8 smooth stride frames from row 1)
        int[,] walkBoxes = {
            {12,176,154,322}, {154,176,294,322}, {294,176,434,322}, {434,176,568,322},
            {571,176,710,322}, {714,176,853,322}, {856,176,996,322}, {996,176,1140,322}
        };
        var walkFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, walkBoxes[i,0], walkBoxes[i,1], walkBoxes[i,2], walkBoxes[i,3]))
                walkFrames.Add(NormalizeBossFrame(c, baseScale, 0f, 0f, true, 200 + i, 0.72f));
        }
        SaveAnimationPack(bossOutRoot, "Walk", "Hollow Warden — Walk Sheet.png", walkFrames);

        // 3. SANGUINE SWEEP (8 frames from row 2 + blazing crimson crescent accent on impact frames 3-5)
        int[,] sweepBoxes = {
            {22,332,194,488}, {228,332,420,488}, {430,332,571,488}, {580,332,764,488},
            {782,332,966,488}, {966,332,1155,488}, {1169,332,1335,488}, {1335,332,1505,488}
        };
        var sweepFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, sweepBoxes[i,0], sweepBoxes[i,1], sweepBoxes[i,2], sweepBoxes[i,3]))
            {
                float glow = (i >= 3 && i <= 5) ? 1.35f : 0.75f;
                var frame = NormalizeBossFrame(c, baseScale * 0.96f, (i >= 3 && i <= 5) ? 8f : 0f, 0f, true, 300 + i, glow);
                if (i >= 2 && i <= 5)
                {
                    using (var g = Graphics.FromImage(frame))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        float t = (i - 2) / 3.0f;
                        DrawCrescentArc(g, 134f, 132f, 88f + t * 22f, -110f + t * 40f, 155f, 18f - t * 6f,
                            Color.FromArgb((int)(200 * (1f - t * 0.25f)), 255, 42, 76),
                            Color.FromArgb((int)(230 * (1f - t * 0.3f)), 255, 220, 228));
                    }
                }
                sweepFrames.Add(frame);
            }
        }
        SaveAnimationPack(bossOutRoot, "SanguineSweep", "Hollow Warden — Sanguine Sweep Sheet.png", sweepFrames);

        // 4. RIFT VOLLEY CAST (8 frames from row 3 + converging crimson void flare on cast frames)
        int[,] thrustBoxes = {
            {17,498,164,626}, {164,498,292,626}, {304,498,464,626}, {474,498,632,626},
            {642,498,838,626}, {838,498,1016,626}, {1214,498,1428,626}, {1335,332,1505,488}
        };
        var riftFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, thrustBoxes[i,0], thrustBoxes[i,1], thrustBoxes[i,2], thrustBoxes[i,3]))
            {
                float glow = (i >= 3 && i <= 6) ? 1.4f : 0.7f;
                var frame = NormalizeBossFrame(c, baseScale * 1.04f, (i >= 4 && i <= 6) ? 10f : 0f, 0f, true, 400 + i, glow);
                if (i >= 3 && i <= 6)
                {
                    using (var g = Graphics.FromImage(frame))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        float fx = 192f + (i - 3) * 10f;
                        float fy = 136f;
                        float rad = 22f + (i == 5 ? 24f : (i - 3) * 8f);
                        DrawSoftGlow(g, fx, fy, rad * 1.8f, rad * 1.1f, Color.FromArgb(190, 235, 32, 78), Color.Transparent);
                        DrawSoftGlow(g, fx, fy, rad * 0.8f, rad * 0.55f, Color.FromArgb(240, 255, 224, 235), Color.Transparent);
                        DrawLightningFork(g, new PointF(fx - 34f, fy), new PointF(fx + 28f, fy - 12f), 3, 14f, 450 + i * 7, Color.FromArgb(220, 255, 88, 128), 2.2f);
                    }
                }
                riftFrames.Add(frame);
            }
        }
        SaveAnimationPack(bossOutRoot, "RiftVolley", "Hollow Warden — Rift Volley Cast Sheet.png", riftFrames);

        // 5. SIGIL BURST SLAM (8 frames from row 4 — preserving full vertical blazing sword pillar up to Y=536!)
        int[,] slamBoxes = {
            {20,628,162,814}, {182,628,312,814}, {338,628,492,814}, {516,628,748,814},
            {764,628,966,814}, {968,618,1164,814}, {1164,628,1316,814}, {1316,618,1520,814}
        };
        var slamFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, slamBoxes[i,0], slamBoxes[i,1], slamBoxes[i,2], slamBoxes[i,3]))
            {
                if (i == 5)
                {
                    for (int cy = 0; cy < Math.Min(20, c.Height); cy++)
                        for (int cx = 0; cx < c.Width; cx++)
                            if (cx < 46 || cx > 142) c.SetPixel(cx, cy, Color.Transparent);
                }
                else if (i == 6)
                {
                    for (int cy = c.Height - 40; cy < c.Height; cy++)
                        for (int cx = c.Width - 28; cx < c.Width; cx++)
                            if (cy >= 0 && cx >= 0) c.SetPixel(cx, cy, Color.Transparent);
                }
                else if (i == 7)
                {
                    for (int cy = 0; cy < Math.Min(16, c.Height); cy++)
                        for (int cx = 0; cx < Math.Min(42, c.Width); cx++)
                            c.SetPixel(cx, cy, Color.Transparent);
                }
                float glow = (i >= 4) ? 1.55f : 0.85f;
                float sc = (i == 5) ? 1.08f : (i == 7 ? 1.06f : baseScale * 0.96f);
                var frame = NormalizeBossFrame(c, sc, 0f, 0f, true, 500 + i, glow);
                if (i == 5)
                {
                    // Paint a glowing tapered crimson spire flame crest rising smoothly above the plunged greatsword
                    using (var g = Graphics.FromImage(frame))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        DrawSoftGlow(g, 128f, 48f, 34f, 44f, Color.FromArgb(195, 245, 32, 74), Color.Transparent);
                        using (var gp = new GraphicsPath())
                        {
                            gp.AddPolygon(new[] { new PointF(112f, 82f), new PointF(128f, 14f), new PointF(144f, 82f) });
                            using (var br = new LinearGradientBrush(new PointF(128, 14), new PointF(128, 82), Color.FromArgb(0, 255, 58, 96), Color.FromArgb(230, 255, 42, 82)))
                                g.FillPath(br, gp);
                        }
                        using (var gp2 = new GraphicsPath())
                        {
                            gp2.AddPolygon(new[] { new PointF(121f, 82f), new PointF(128f, 24f), new PointF(135f, 82f) });
                            using (var br2 = new LinearGradientBrush(new PointF(128, 24), new PointF(128, 82), Color.FromArgb(0, 255, 232, 240), Color.FromArgb(245, 255, 230, 238)))
                                g.FillPath(br2, gp2);
                        }
                    }
                }
                if (i >= 5)
                {
                    using (var g = Graphics.FromImage(frame))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        float ringW = 90f + (i - 5) * 48f;
                        float ringH = 24f + (i - 5) * 12f;
                        int a = Math.Max(40, 220 - (i - 5) * 65);
                        using (var p = new Pen(Color.FromArgb(a, 255, 58, 92), 4.5f - (i - 5) * 1.1f))
                            g.DrawEllipse(p, 128f - ringW * 0.5f, 232f - ringH * 0.5f, ringW, ringH);
                    }
                }
                slamFrames.Add(frame);
            }
        }
        SaveAnimationPack(bossOutRoot, "SigilBurst", "Hollow Warden — Sigil Burst Slam Sheet.png", slamFrames);

        // 6. ABYSSAL CHARGE (BRAND NEW 8-frame dash-cleave boss skill animation with phantom afterimages & speed streaks!)
        int[,] chargePoseBoxes = {
            {17,498,164,626},   // 1: crouch coil
            {304,498,464,626},  // 2: explosive launch
            {474,498,632,626},  // 3: phantom rush 1
            {642,498,816,626},  // 4: phantom rush 2
            {580,332,764,488},  // 5: arriving crimson cleave
            {782,332,966,488},  // 6: full follow-through slash
            {1169,332,1335,488},// 7: skidding brake
            {1335,332,1505,488} // 8: recover
        };
        var chargeFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, chargePoseBoxes[i,0], chargePoseBoxes[i,1], chargePoseBoxes[i,2], chargePoseBoxes[i,3]))
            {
                var cell = new Bitmap(BossCell, BossCell, PixelFormat.Format32bppArgb);
                using (var g = Graphics.FromImage(cell))
                {
                    g.Clear(Color.Transparent);
                    g.SmoothingMode = SmoothingMode.AntiAlias;

                    // Phantom crimson afterimages during dash frames 2..5
                    if (i >= 1 && i <= 5)
                    {
                        using (var ghost1 = NormalizeBossFrame(c, baseScale * 0.98f, -44f, 0f, false, 600 + i, 0f))
                        using (var tint1 = TintSilhouette(ghost1, Color.FromArgb(255, 195, 22, 58), 0.34f))
                        using (var ghost2 = NormalizeBossFrame(c, baseScale * 0.98f, -22f, 0f, false, 610 + i, 0f))
                        using (var tint2 = TintSilhouette(ghost2, Color.FromArgb(255, 255, 62, 98), 0.55f))
                        {
                            g.DrawImage(tint1, 0, 0);
                            g.DrawImage(tint2, 0, 0);
                        }

                        // Horizontal crimson speed streaks
                        var rng = new Random(650 + i * 19);
                        for (int s = 0; s < 14; s++)
                        {
                            float sy = 64f + (float)rng.NextDouble() * 155f;
                            float sx = 12f + (float)rng.NextDouble() * 90f;
                            float len = 48f + (float)rng.NextDouble() * 92f;
                            using (var pen = new Pen(Color.FromArgb(130 + rng.Next(100), 255, 58 + rng.Next(80), 96), 1.5f + (float)rng.NextDouble() * 2.2f))
                                g.DrawLine(pen, sx, sy, sx + len, sy);
                        }
                    }

                    using (var mainPose = NormalizeBossFrame(c, baseScale * 1.0f, (i >= 2 && i <= 5) ? 14f : 0f, 0f, true, 620 + i, 1.3f))
                        g.DrawImage(mainPose, 0, 0);

                    if (i == 4 || i == 5)
                    {
                        DrawCrescentArc(g, 146f, 138f, 78f, -82f, 162f, 18f,
                            Color.FromArgb(230, 255, 38, 72), Color.FromArgb(245, 255, 232, 238));
                    }
                }
                chargeFrames.Add(cell);
            }
        }
        SaveAnimationPack(bossOutRoot, "AbyssalCharge", "Hollow Warden — Abyssal Charge Sheet.png", chargeFrames);

        // 7. HURT (6 frames from row 5)
        int[,] hurtBoxes = {
            {24,816,149,918}, {167,816,253,918}, {311,816,396,918},
            {450,816,532,918}, {599,816,675,918}, {736,816,831,918}
        };
        var hurtFrames = new List<Bitmap>();
        for (int i = 0; i < 6; i++)
        {
            using (var c = ExtractCrop(src, hurtBoxes[i,0], hurtBoxes[i,1], hurtBoxes[i,2], hurtBoxes[i,3]))
            {
                float recoil = (i == 1 || i == 2) ? -10f : (i == 3 ? -5f : 0f);
                var frame = NormalizeBossFrame(c, baseScale * 1.35f, recoil, 0f, true, 700 + i, 1.1f);
                if (i == 1 || i == 2)
                {
                    using (var g = Graphics.FromImage(frame))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        DrawStarburst(g, 132f + recoil, 138f, 36f, 8, Color.FromArgb(200, 255, 210, 175), Color.FromArgb(160, 255, 65, 92));
                    }
                }
                hurtFrames.Add(frame);
            }
        }
        SaveAnimationPack(bossOutRoot, "Hurt", "Hollow Warden — Hurt Sheet.png", hurtFrames);

        // 8. DEATH (8 frames from row 6 + dissolving crimson soul ash)
        int[,] deathBoxes = {
            {18,919,136,1012}, {165,919,273,1012}, {304,919,404,1012}, {430,919,537,1012},
            {563,919,690,1012}, {730,919,853,1012}, {894,919,1041,1012}, {1305,919,1462,1012}
        };
        var deathFrames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            using (var c = ExtractCrop(src, deathBoxes[i,0], deathBoxes[i,1], deathBoxes[i,2], deathBoxes[i,3]))
            {
                var frame = NormalizeBossFrame(c, baseScale * 1.32f, 0f, 0f, true, 800 + i, Math.Max(0.25f, 1.2f - i * 0.12f));
                using (var g = Graphics.FromImage(frame))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    // Rising soul embers as boss dissolves
                    var rng = new Random(840 + i * 29);
                    int count = 10 + i * 5;
                    for (int k = 0; k < count; k++)
                    {
                        float px = 64f + (float)rng.NextDouble() * 128f;
                        float py = 228f - (float)rng.NextDouble() * (45f + i * 24f);
                        float sz = 1.6f + (float)rng.NextDouble() * 3.0f;
                        int alpha = Math.Max(25, 220 - (int)((230f - py) * 0.9f));
                        using (var b = new SolidBrush(Color.FromArgb(alpha, 255, 48 + rng.Next(110), 86 + rng.Next(60))))
                            g.FillEllipse(b, px - sz * 0.5f, py - sz * 0.5f, sz, sz);
                    }
                }
                deathFrames.Add(frame);
            }
        }
        SaveAnimationPack(bossOutRoot, "Death", "Hollow Warden — Death Sheet.png", deathFrames);
    }

    // ==================== DETAILED FRAME-BY-FRAME BOSS SKILL VFX ====================

    private static void GenerateBossAuraRingVfx(string vfxRoot)
    {
        const int sz = 256;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 8.0f;
            float angle = t * 360f;
            float pulse = 0.85f + 0.15f * (float)Math.Sin(t * Math.PI * 2.0);
            var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = sz * 0.5f, cy = sz * 0.5f;

                DrawSoftGlow(g, cx, cy, 118f * pulse, 118f * pulse, Color.FromArgb(125, 190, 14, 46), Color.Transparent);
                DrawSoftGlow(g, cx, cy, 74f * pulse, 74f * pulse, Color.FromArgb(95, 255, 58, 92), Color.Transparent);

                // Outer rotating runic ring
                DrawRuneCircle(g, cx, cy, 98f, angle, 12, Color.FromArgb(190, 235, 38, 72), 2.5f);
                // Counter-rotating inner sigil ring
                DrawRuneCircle(g, cx, cy, 68f, -angle * 1.5f, 8, Color.FromArgb(215, 255, 115, 138), 2.0f);

                // Orbiting crimson soul wisps
                for (int w = 0; w < 6; w++)
                {
                    double rad = (angle + w * 60.0) * Math.PI / 180.0;
                    float wx = cx + (float)Math.Cos(rad) * 84f;
                    float wy = cy + (float)Math.Sin(rad) * 84f;
                    DrawSoftGlow(g, wx, wy, 14f, 14f, Color.FromArgb(210, 255, 86, 122), Color.Transparent);
                    using (var b = new SolidBrush(Color.FromArgb(240, 255, 220, 232)))
                        g.FillEllipse(b, wx - 3.5f, wy - 3.5f, 7f, 7f);
                }
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Boss Aura Ring", "Boss Aura Ring VFX Sheet.png", frames);
    }

    private static void GenerateRiftVolleyVfx(string vfxRoot)
    {
        const int w = 384, h = 160;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float env = (float)Math.Sin(Math.Min(1.0, t * 1.15) * Math.PI);
            float coreH = 10f + env * 34f;
            var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cy = h * 0.5f;

                // Void rift beam glow
                DrawSoftGlow(g, w * 0.5f, cy, w * 0.48f, coreH * 2.1f, Color.FromArgb((int)(185 * env), 210, 18, 62), Color.Transparent);
                DrawSoftGlow(g, 38f, cy, 42f + env * 22f, 44f + env * 24f, Color.FromArgb((int)(235 * env), 255, 64, 108), Color.Transparent);

                // Beam body
                if (env > 0.05f)
                {
                    using (var gp = new GraphicsPath())
                    {
                        gp.AddPolygon(new[] {
                            new PointF(20f, cy),
                            new PointF(64f, cy - coreH * 0.72f),
                            new PointF(w - 20f, cy - coreH * 0.35f),
                            new PointF(w - 6f, cy),
                            new PointF(w - 20f, cy + coreH * 0.35f),
                            new PointF(64f, cy + coreH * 0.72f)
                        });
                        using (var br = new LinearGradientBrush(new PointF(0, cy - coreH), new PointF(0, cy + coreH),
                            Color.FromArgb((int)(210 * env), 235, 32, 78), Color.FromArgb((int)(210 * env), 140, 12, 52)))
                            g.FillPath(br, gp);
                    }
                    // White-hot plasma core
                    using (var pen = new Pen(Color.FromArgb((int)(245 * env), 255, 228, 238), Math.Max(2f, coreH * 0.34f)))
                        g.DrawLine(pen, 28f, cy, w - 16f, cy);

                    // Crackling void lightning along beam
                    DrawLightningFork(g, new PointF(32f, cy), new PointF(w - 22f, cy - 18f), 4, 24f * env, 910 + i * 13, Color.FromArgb((int)(230 * env), 255, 110, 165), 2.4f);
                    DrawLightningFork(g, new PointF(40f, cy), new PointF(w - 28f, cy + 16f), 4, 22f * env, 990 + i * 17, Color.FromArgb((int)(210 * env), 255, 76, 124), 2.0f);

                    // Launch rings
                    float rx = 44f + t * 90f;
                    using (var rp = new Pen(Color.FromArgb((int)(220 * (1f - t * 0.6f)), 255, 130, 160), 3.0f))
                        g.DrawEllipse(rp, rx - 10f, cy - 36f * env, 20f, 72f * env);
                }
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Rift Volley", "Boss Rift Volley VFX Sheet.png", frames);
    }

    private static void GenerateRiftBoltVfx(string vfxRoot)
    {
        const int sz = 128;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 8.0f;
            float wave = (float)Math.Sin(t * Math.PI * 2.0);
            var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cy = sz * 0.5f;

                DrawSoftGlow(g, 76f, cy, 44f, 26f, Color.FromArgb(190, 225, 24, 68), Color.Transparent);
                // Tapered ember tail
                using (var gp = new GraphicsPath())
                {
                    gp.AddPolygon(new[] {
                        new PointF(10f, cy + wave * 4f),
                        new PointF(76f, cy - 15f),
                        new PointF(116f, cy),
                        new PointF(76f, cy + 15f)
                    });
                    using (var br = new LinearGradientBrush(new PointF(10, cy), new PointF(116, cy),
                        Color.FromArgb(30, 145, 10, 48), Color.FromArgb(245, 255, 58, 96)))
                        g.FillPath(br, gp);
                }
                // Inner white-hot spear tip
                using (var gp = new GraphicsPath())
                {
                    gp.AddPolygon(new[] {
                        new PointF(42f, cy),
                        new PointF(84f, cy - 6.5f),
                        new PointF(112f, cy),
                        new PointF(84f, cy + 6.5f)
                    });
                    using (var b = new SolidBrush(Color.FromArgb(245, 255, 232, 240)))
                        g.FillPath(b, gp);
                }
                // Swirling energy spark
                float sx = 34f + ((i * 11) % 42);
                float sy = cy + wave * 12f;
                using (var b = new SolidBrush(Color.FromArgb(220, 255, 170, 195)))
                    g.FillEllipse(b, sx - 3f, sy - 3f, 6f, 6f);
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Rift Bolt", "Boss Rift Bolt VFX Sheet.png", frames);
    }

    private static void GenerateSigilBurstVfx(string vfxRoot)
    {
        const int sz = 288;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = sz * 0.5f, cy = sz * 0.64f;

                if (i <= 2)
                {
                    // Charge & fracture buildup
                    float charge = (i + 1) / 3.0f;
                    DrawSoftGlow(g, cx, cy, 110f * charge, 70f * charge, Color.FromArgb((int)(160 * charge), 220, 24, 58), Color.Transparent);
                    DrawRuneCircle(g, cx, cy, 88f * charge, i * 28f, 10, Color.FromArgb(230, 255, 76, 104), 3.0f);
                    DrawPentagram(g, cx, cy, 78f * charge, i * 18f, Color.FromArgb(220, 255, 128, 148), 2.4f);
                }
                else
                {
                    // Massive crimson pillar eruption & shockwave ring (frames 3..7)
                    float et = (i - 3) / 4.0f;
                    float fade = 1.0f - et * 0.78f;
                    float pillarW = (76f + et * 26f) * fade;
                    float pillarH = 195f * (0.75f + (float)Math.Sin(Math.Min(1f, et * 1.4f) * Math.PI * 0.5f) * 0.35f);

                    DrawSoftGlow(g, cx, cy, 128f * (0.7f + et * 0.5f), 84f * (0.7f + et * 0.4f), Color.FromArgb((int)(210 * fade), 240, 26, 66), Color.Transparent);
                    // Vertical crimson pillar
                    using (var br = new LinearGradientBrush(new PointF(cx, cy - pillarH), new PointF(cx, cy + 28f),
                        Color.FromArgb(0, 255, 42, 86), Color.FromArgb((int)(235 * fade), 255, 58, 92)))
                        g.FillRectangle(br, cx - pillarW * 0.5f, cy - pillarH, pillarW, pillarH + 20f);
                    using (var br = new LinearGradientBrush(new PointF(cx, cy - pillarH * 0.9f), new PointF(cx, cy + 16f),
                        Color.FromArgb(0, 255, 224, 232), Color.FromArgb((int)(245 * fade), 255, 238, 244)))
                        g.FillRectangle(br, cx - pillarW * 0.22f, cy - pillarH * 0.9f, pillarW * 0.44f, pillarH * 0.9f + 12f);

                    // Expanding ground shockwave ring
                    float rw = 96f + et * 150f;
                    float rh = 56f + et * 84f;
                    using (var rp = new Pen(Color.FromArgb((int)(235 * fade), 255, 112, 138), 6.0f * fade))
                        g.DrawEllipse(rp, cx - rw * 0.5f, cy - rh * 0.5f, rw, rh);
                    using (var rp2 = new Pen(Color.FromArgb((int)(245 * fade), 255, 235, 240), 2.5f * fade))
                        g.DrawEllipse(rp2, cx - rw * 0.44f, cy - rh * 0.44f, rw * 0.88f, rh * 0.88f);

                    // Flying obsidian shards & sparks
                    var rng = new Random(1200 + i * 31);
                    for (int k = 0; k < 16; k++)
                    {
                        double ang = rng.NextDouble() * Math.PI * 2.0;
                        float dist = 28f + et * (75f + (float)rng.NextDouble() * 55f);
                        float sx = cx + (float)Math.Cos(ang) * dist;
                        float sy = cy - et * (35f + (float)rng.NextDouble() * 95f) + (float)Math.Sin(ang) * dist * 0.45f;
                        float r = 2.5f + (float)rng.NextDouble() * 4.5f;
                        using (var b = new SolidBrush(k % 3 == 0 ? Color.FromArgb((int)(235 * fade), 255, 224, 185) : Color.FromArgb((int)(220 * fade), 255, 58, 92)))
                            g.FillEllipse(b, sx - r, sy - r, r * 2f, r * 2f);
                    }
                }
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Sigil Burst", "Boss Sigil Burst VFX Sheet.png", frames);
    }

    private static void GenerateSanguineSweepVfx(string vfxRoot)
    {
        const int w = 384, h = 320;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float fade = (float)Math.Sin(Math.Min(1.0, t * 1.08) * Math.PI);
            var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 96f, cy = h * 0.5f;

                float radius = 112f + t * 138f;
                float startDeg = -78f + t * 24f;
                float sweepDeg = 156f - t * 22f;
                float thickness = (38f - t * 18f) * Math.Max(0.25f, fade);

                // Dark crimson outer wake
                DrawCrescentArc(g, cx, cy, radius - 10f, startDeg - 8f, sweepDeg + 16f, thickness * 1.55f,
                    Color.FromArgb((int)(145 * fade), 150, 12, 42), Color.FromArgb((int)(175 * fade), 225, 26, 66));
                // Main razor blood-moon crescent
                DrawCrescentArc(g, cx, cy, radius, startDeg, sweepDeg, thickness,
                    Color.FromArgb((int)(235 * fade), 255, 42, 76), Color.FromArgb((int)(250 * fade), 255, 232, 238));

                // Trailing ember arcs
                var rng = new Random(1500 + i * 23);
                for (int s = 0; s < 18; s++)
                {
                    double a = (startDeg + rng.NextDouble() * sweepDeg) * Math.PI / 180.0;
                    float r = radius - 24f + (float)rng.NextDouble() * 34f;
                    float sx = cx + (float)Math.Cos(a) * r;
                    float sy = cy + (float)Math.Sin(a) * r;
                    float sz = 2f + (float)rng.NextDouble() * 3.8f;
                    using (var b = new SolidBrush(Color.FromArgb((int)(230 * fade), 255, 110 + rng.Next(125), 140 + rng.Next(80))))
                        g.FillEllipse(b, sx - sz, sy - sz, sz * 2f, sz * 2f);
                }
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Sanguine Sweep", "Boss Sanguine Sweep VFX Sheet.png", frames);
    }

    private static void GenerateAbyssalChargeVfx(string vfxRoot)
    {
        const int w = 320, h = 224;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float fade = (float)Math.Sin(Math.Min(1.0, t * 1.1) * Math.PI);
            var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cy = h * 0.5f;

                DrawSoftGlow(g, 80f + t * 170f, cy, 96f, 62f, Color.FromArgb((int)(185 * fade), 220, 22, 62), Color.Transparent);

                // Blazing horizontal rush cone & lightning
                float headX = 90f + t * 200f;
                using (var gp = new GraphicsPath())
                {
                    gp.AddPolygon(new[] {
                        new PointF(Math.Max(8f, headX - 180f), cy),
                        new PointF(headX - 30f, cy - 42f * fade),
                        new PointF(headX + 20f, cy),
                        new PointF(headX - 30f, cy + 42f * fade)
                    });
                    using (var br = new LinearGradientBrush(new PointF(Math.Max(0f, headX - 180f), cy), new PointF(headX + 20f, cy),
                        Color.FromArgb(0, 120, 8, 38), Color.FromArgb((int)(225 * fade), 255, 58, 96)))
                        g.FillPath(br, gp);
                }
                DrawLightningFork(g, new PointF(Math.Max(14f, headX - 150f), cy - 12f), new PointF(headX + 12f, cy + 6f), 4, 22f * fade, 1800 + i * 19, Color.FromArgb((int)(235 * fade), 255, 190, 212), 2.5f);

                // Impact X-slash burst on frames 4..6
                if (i >= 4 && i <= 6)
                {
                    float bt = (i - 4) / 2.0f;
                    float ix = 232f;
                    DrawStarburst(g, ix, cy, 58f + bt * 24f, 6, Color.FromArgb((int)(235 * (1f - bt * 0.5f)), 255, 232, 240), Color.FromArgb((int)(210 * (1f - bt * 0.5f)), 255, 42, 82));
                }
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Abyssal Charge", "Boss Abyssal Charge VFX Sheet.png", frames);
    }

    private static void GenerateEnrageNovaVfx(string vfxRoot)
    {
        const int sz = 320;
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float fade = 1.0f - t * 0.82f;
            float r = 34f + t * 124f;
            var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = sz * 0.5f, cy = sz * 0.5f;

                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 1.15f, Color.FromArgb((int)(190 * fade), 235, 22, 62), Color.Transparent);
                using (var p1 = new Pen(Color.FromArgb((int)(240 * fade), 255, 58, 94), 10f * fade))
                    g.DrawEllipse(p1, cx - r, cy - r, r * 2f, r * 2f);
                using (var p2 = new Pen(Color.FromArgb((int)(250 * fade), 255, 228, 238), 3.5f * fade))
                    g.DrawEllipse(p2, cx - r * 0.92f, cy - r * 0.92f, r * 1.84f, r * 1.84f);
                DrawRuneCircle(g, cx, cy, r * 0.78f, t * 90f, 12, Color.FromArgb((int)(210 * fade), 255, 118, 146), 2.2f);
                DrawStarburst(g, cx, cy, r * 0.65f, 12, Color.FromArgb((int)(200 * fade), 255, 230, 238), Color.FromArgb((int)(170 * fade), 255, 48, 86));
            }
            frames.Add(bmp);
        }
        SaveAnimationPack(vfxRoot, "Phase Enrage Nova", "Boss Enrage Nova VFX Sheet.png", frames);
    }

    // ==================== SHARED HIGH-CRAFT VFX DRAWING HELPERS ====================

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
        int steps = 28;
        var outerPts = new List<PointF>();
        var innerPts = new List<PointF>();
        for (int i = 0; i <= steps; i++)
        {
            float u = i / (float)steps;
            double a = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            float taper = (float)Math.Sin(u * Math.PI);
            float rOut = radius + thickness * 0.5f * taper;
            float rIn = radius - thickness * 0.65f * taper;
            outerPts.Add(new PointF(cx + (float)Math.Cos(a) * rOut, cy + (float)Math.Sin(a) * rOut));
            innerPts.Add(new PointF(cx + (float)Math.Cos(a) * rIn, cy + (float)Math.Sin(a) * rIn));
        }
        innerPts.Reverse();
        var poly = new List<PointF>(outerPts);
        poly.AddRange(innerPts);
        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(poly.ToArray());
            using (var b = new SolidBrush(outerCol))
                g.FillPath(b, gp);
        }
        // Bright razor core along outer rim
        var coreOuter = new List<PointF>();
        var coreInner = new List<PointF>();
        for (int i = 0; i <= steps; i++)
        {
            float u = i / (float)steps;
            double a = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            float taper = (float)Math.Sin(u * Math.PI);
            float rOut = radius + thickness * 0.36f * taper;
            float rIn = radius + thickness * 0.04f * taper;
            coreOuter.Add(new PointF(cx + (float)Math.Cos(a) * rOut, cy + (float)Math.Sin(a) * rOut));
            coreInner.Add(new PointF(cx + (float)Math.Cos(a) * rIn, cy + (float)Math.Sin(a) * rIn));
        }
        coreInner.Reverse();
        var corePoly = new List<PointF>(coreOuter);
        corePoly.AddRange(coreInner);
        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(corePoly.ToArray());
            using (var b = new SolidBrush(coreCol))
                g.FillPath(b, gp);
        }
    }

    private static void DrawRuneCircle(Graphics g, float cx, float cy, float radius, float rotDeg, int notches, Color color, float penW)
    {
        if (radius < 4f) return;
        using (var pen = new Pen(color, penW))
        {
            g.DrawEllipse(pen, cx - radius, cy - radius, radius * 2f, radius * 2f);
            using (var thin = new Pen(Color.FromArgb((int)(color.A * 0.7f), color), Math.Max(1f, penW * 0.6f)))
                g.DrawEllipse(thin, cx - radius * 0.88f, cy - radius * 0.88f, radius * 1.76f, radius * 1.76f);
            for (int n = 0; n < notches; n++)
            {
                double a = (rotDeg + n * (360.0 / notches)) * Math.PI / 180.0;
                float x1 = cx + (float)Math.Cos(a) * radius * 0.84f;
                float y1 = cy + (float)Math.Sin(a) * radius * 0.84f;
                float x2 = cx + (float)Math.Cos(a) * radius * 1.08f;
                float y2 = cy + (float)Math.Sin(a) * radius * 1.08f;
                g.DrawLine(pen, x1, y1, x2, y2);
            }
        }
    }

    private static void DrawPentagram(Graphics g, float cx, float cy, float radius, float rotDeg, Color color, float penW)
    {
        var pts = new PointF[5];
        for (int i = 0; i < 5; i++)
        {
            double a = (rotDeg - 90.0 + i * 72.0) * Math.PI / 180.0;
            pts[i] = new PointF(cx + (float)Math.Cos(a) * radius, cy + (float)Math.Sin(a) * radius);
        }
        int[] order = { 0, 2, 4, 1, 3, 0 };
        using (var pen = new Pen(color, penW))
        {
            for (int i = 0; i < 5; i++)
                g.DrawLine(pen, pts[order[i]], pts[order[i + 1]]);
        }
    }

    private static void DrawStarburst(Graphics g, float cx, float cy, float radius, int rays, Color coreColor, Color glowColor)
    {
        DrawSoftGlow(g, cx, cy, radius * 0.85f, radius * 0.85f, glowColor, Color.Transparent);
        for (int r = 0; r < rays; r++)
        {
            double a = r * (Math.PI * 2.0 / rays);
            float len = (r % 2 == 0) ? radius : radius * 0.62f;
            float perpX = (float)-Math.Sin(a) * 3.5f;
            float perpY = (float)Math.Cos(a) * 3.5f;
            using (var gp = new GraphicsPath())
            {
                gp.AddPolygon(new[] {
                    new PointF(cx - perpX, cy - perpY),
                    new PointF(cx + (float)Math.Cos(a) * len, cy + (float)Math.Sin(a) * len),
                    new PointF(cx + perpX, cy + perpY)
                });
                using (var b = new SolidBrush(coreColor))
                    g.FillPath(b, gp);
            }
        }
    }

    private static void DrawLightningFork(Graphics g, PointF a, PointF b, int depth, float jitter, int seed, Color color, float width)
    {
        var rng = new Random(seed);
        var pts = new List<PointF> { a, b };
        for (int d = 0; d < depth; d++)
        {
            var next = new List<PointF>();
            for (int i = 0; i < pts.Count - 1; i++)
            {
                PointF p1 = pts[i], p2 = pts[i + 1];
                next.Add(p1);
                float mx = (p1.X + p2.X) * 0.5f;
                float my = (p1.Y + p2.Y) * 0.5f;
                float dx = p2.X - p1.X, dy = p2.Y - p1.Y;
                float len = Math.Max(1f, (float)Math.Sqrt(dx * dx + dy * dy));
                float nx = -dy / len, ny = dx / len;
                float disp = ((float)rng.NextDouble() * 2f - 1f) * jitter;
                next.Add(new PointF(mx + nx * disp, my + ny * disp));
            }
            next.Add(pts[pts.Count - 1]);
            pts = next;
            jitter *= 0.54f;
        }
        using (var glowPen = new Pen(Color.FromArgb((int)(color.A * 0.45f), 255, 45, 92), width * 2.4f))
        using (var corePen = new Pen(color, width))
        {
            glowPen.LineJoin = LineJoin.Round;
            corePen.LineJoin = LineJoin.Round;
            g.DrawLines(glowPen, pts.ToArray());
            g.DrawLines(corePen, pts.ToArray());
        }
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies @("System.Drawing.dll")
[BossAssetGenerator]::GenerateAll($bossSrcPath, $bossOutRoot, $vfxOutRoot)
