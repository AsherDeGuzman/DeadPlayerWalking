$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$soulOutRoot = Join-Path $projectRoot "ASSETS\PICKUPS AND GAMEPLAY ASSETS\Soul Currency"
$iconOutRoot = Join-Path $projectRoot "ASSETS\SKILL ASSETS\Skill Upgrade Icons"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class SoulAndUpgradeAssetGenerator
{
    private const int SoulSz = 128;

    public static void GenerateAll(string soulOutRoot, string iconOutRoot)
    {
        Directory.CreateDirectory(soulOutRoot);
        Directory.CreateDirectory(iconOutRoot);

        GenerateSoulDropPack(soulOutRoot);
        GenerateSoulIdlePack(soulOutRoot);
        GenerateSoulPickupPack(soulOutRoot);
        GenerateSoulHudEmblem(Path.Combine(soulOutRoot, "Soul — HUD Emblem.png"));

        GenerateSkillUpgradeIcons(iconOutRoot);

        Console.WriteLine("SOUL_AND_UPGRADE_ASSETS_GENERATED_OK");
    }

    private static void SavePack(string rootDir, string subFolder, string sheetName, List<Bitmap> frames)
    {
        string subDir = Path.Combine(rootDir, subFolder);
        Directory.CreateDirectory(subDir);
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
                frames[i].Save(Path.Combine(subDir, string.Format("frame_{0:D2}.png", i + 1)), ImageFormat.Png);
            }
            sheet.Save(Path.Combine(rootDir, sheetName), ImageFormat.Png);
        }
        foreach (var f in frames) f.Dispose();
    }

    // 1. SOUL DROP FROM MOB (8 frames: rupturing out of slain enemy, helical rise, settling into glowing orb)
    private static void GenerateSoulDropPack(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float rise = (float)Math.Sin(t * Math.PI * 0.85) * 44f + (1f - t) * 4f;
            float cx = 64f + (float)Math.Sin(t * Math.PI * 2.2) * (12f * (1f - t));
            float cy = 96f - rise * (1f - t * 0.25f) - t * 28f;
            var bmp = new Bitmap(SoulSz, SoulSz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;

                // Ground release ripple on frames 0..4
                if (i <= 4)
                {
                    float rt = i / 4.0f;
                    float ra = 1f - rt * 0.82f;
                    float rw = 18f + rt * 56f;
                    float rh = 8f + rt * 22f;
                    DrawSoftGlow(g, 64f, 102f, rw * 0.7f, rh * 0.9f, Color.FromArgb((int)(160 * ra), 88, 175, 255), Color.Transparent);
                    using (var pen = new Pen(Color.FromArgb((int)(220 * ra), 156, 228, 255), 3.0f * ra))
                        g.DrawEllipse(pen, 64f - rw * 0.5f, 102f - rh * 0.5f, rw, rh);
                }

                // Ethereal tether tail connecting origin (64, 102) to rising soul orb
                if (i >= 1 && i <= 6)
                {
                    float tailAlpha = 1f - (i - 1) / 6.0f;
                    using (var gp = new GraphicsPath())
                    {
                        gp.AddBezier(64f, 102f, 64f - 18f * tailAlpha, (102f + cy) * 0.55f, cx + 14f * tailAlpha, (102f + cy) * 0.45f, cx, cy + 8f);
                        using (var pGlow = new Pen(Color.FromArgb((int)(145 * tailAlpha), 108, 148, 255), 11f * tailAlpha))
                        using (var pCore = new Pen(Color.FromArgb((int)(220 * tailAlpha), 198, 244, 255), 3.8f * tailAlpha))
                        {
                            pGlow.StartCap = LineCap.Round; pGlow.EndCap = LineCap.Round;
                            pCore.StartCap = LineCap.Round; pCore.EndCap = LineCap.Round;
                            g.DrawPath(pGlow, gp);
                            g.DrawPath(pCore, gp);
                        }
                    }
                }

                // Glowing Soul Flame body growing smoothly from burst to full orb
                float scale = 0.55f + 0.45f * (float)Math.Sin(Math.Min(1f, t * 1.25f) * Math.PI * 0.5f);
                DrawSoulFlameOrb(g, cx, cy, 24f * scale, i * 0.8f, 1.0f);

                // Released spirit sparks
                var rng = new Random(4100 + i * 29);
                for (int s = 0; s < 8; s++)
                {
                    float sx = cx + ((float)rng.NextDouble() * 2f - 1f) * (24f + t * 18f);
                    float sy = cy + ((float)rng.NextDouble() * 2f - 1f) * 26f + 6f;
                    DrawDiamond(g, sx, sy, 2.2f + (float)rng.NextDouble() * 2.4f, Color.FromArgb(190, 175, 240, 255));
                }
            }
            frames.Add(bmp);
        }
        SavePack(outRoot, "drop_frames", "Soul — Drop Animation Sheet.png", frames);
    }

    // 2. SOUL IDLE LOOP (8 seamless looping frames hovering with orbiting wisps)
    private static void GenerateSoulIdlePack(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 8.0f;
            double ang = t * Math.PI * 2.0;
            float bob = (float)Math.Sin(ang) * 5.0f;
            float cx = 64f, cy = 66f + bob;
            var bmp = new Bitmap(SoulSz, SoulSz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;

                // Subtle back orbiting wisp
                float ox1 = cx + (float)Math.Cos(ang) * 26f;
                float oy1 = cy + (float)Math.Sin(ang) * 11f;
                if (Math.Sin(ang) < 0)
                    DrawWispDot(g, ox1, oy1, 5.0f);

                DrawSoulFlameOrb(g, cx, cy, 24f, t * 6.283f, 0.92f + 0.12f * (float)Math.Sin(ang));

                // Front orbiting wisps
                if (Math.Sin(ang) >= 0)
                    DrawWispDot(g, ox1, oy1, 5.4f);
                double ang2 = ang + Math.PI;
                float ox2 = cx + (float)Math.Cos(ang2) * 24f;
                float oy2 = cy + (float)Math.Sin(ang2) * 10f - 4f;
                DrawWispDot(g, ox2, oy2, 4.4f);
            }
            frames.Add(bmp);
        }
        SavePack(outRoot, "idle_frames", "Soul — Idle Loop Sheet.png", frames);
    }

    // 3. SOUL PICKUP ABSORPTION (8 frames: spiraling absorption + radiant azure-violet shockwave + star burst)
    private static void GenerateSoulPickupPack(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7.0f;
            float env = (float)Math.Sin(Math.Min(1.0, t * 1.06) * Math.PI);
            float cx = 64f, cy = 64f;
            var bmp = new Bitmap(SoulSz, SoulSz, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;

                // Expanding ethereal absorption halo
                float ringR = 14f + t * 44f;
                float ringFade = 1f - t * 0.85f;
                DrawSoftGlow(g, cx, cy, ringR * 1.15f, ringR * 1.15f, Color.FromArgb((int)(185 * ringFade), 108, 172, 255), Color.Transparent);
                using (var p1 = new Pen(Color.FromArgb((int)(235 * ringFade), 132, 218, 255), 5.5f * ringFade))
                    g.DrawEllipse(p1, cx - ringR, cy - ringR, ringR * 2f, ringR * 2f);
                using (var p2 = new Pen(Color.FromArgb((int)(240 * ringFade), 224, 248, 255), 2.2f * ringFade))
                    g.DrawEllipse(p2, cx - ringR * 0.78f, cy - ringR * 0.78f, ringR * 1.56f, ringR * 1.56f);

                // Dual spiraling soul ribbons converging into core on frames 0..4
                if (i <= 5)
                {
                    float st = i / 5.0f;
                    for (int arm = 0; arm < 3; arm++)
                    {
                        var pts = new PointF[12];
                        for (int k = 0; k < 12; k++)
                        {
                            float u = k / 11f;
                            double a = arm * (Math.PI * 2.0 / 3.0) + u * 2.6 + st * 3.8;
                            float r = (1f - u) * (46f * (1f - st * 0.55f));
                            pts[k] = new PointF(cx + (float)Math.Cos(a) * r, cy + (float)Math.Sin(a) * r);
                        }
                        using (var pen = new Pen(Color.FromArgb((int)(210 * (1f - st * 0.6f)), 146, 224, 255), 3.2f * (1f - st * 0.4f)))
                            g.DrawCurve(pen, pts);
                    }
                }

                // Bright central absorption flash
                if (i <= 4)
                {
                    DrawStarburst(g, cx, cy, 34f * (1f - i * 0.12f), 8, Color.FromArgb((int)(245 * env), 236, 252, 255), Color.FromArgb((int)(210 * env), 96, 178, 255));
                }

                // Rising radiant soul motes
                var rng = new Random(4700 + i * 37);
                for (int m = 0; m < 14; m++)
                {
                    double a = rng.NextDouble() * Math.PI * 2.0;
                    float dist = 12f + t * (34f + (float)rng.NextDouble() * 24f);
                    float mx = cx + (float)Math.Cos(a) * dist;
                    float my = cy + (float)Math.Sin(a) * dist - t * 14f;
                    DrawDiamond(g, mx, my, (2.2f + (float)rng.NextDouble() * 3.2f) * ringFade,
                        m % 2 == 0 ? Color.FromArgb((int)(235 * ringFade), 215, 246, 255) : Color.FromArgb((int)(220 * ringFade), 148, 132, 255));
                }
            }
            frames.Add(bmp);
        }
        SavePack(outRoot, "pickup_frames", "Soul — Pickup Animation Sheet.png", frames);
    }

    // 4. SOUL HUD EMBLEM (96x96 matching Hud Scrap Emblem gothic octagonal medallion!)
    private static void GenerateSoulHudEmblem(string outPath)
    {
        const int sz = 96;
        using (var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            float m = 8f, c = 20f;
            var oct = new[] {
                new PointF(m + c, m), new PointF(sz - m - c, m),
                new PointF(sz - m, m + c), new PointF(sz - m, sz - m - c),
                new PointF(sz - m - c, sz - m), new PointF(m + c, sz - m),
                new PointF(m, sz - m - c), new PointF(m, m + c)
            };
            using (var bg = new LinearGradientBrush(new PointF(0, 0), new PointF(0, sz), Color.FromArgb(245, 18, 20, 36), Color.FromArgb(245, 10, 12, 24)))
                g.FillPolygon(bg, oct);
            using (var rim = new Pen(Color.FromArgb(255, 118, 168, 224), 3.5f))
                g.DrawPolygon(rim, oct);
            using (var outer = new Pen(Color.FromArgb(255, 28, 36, 58), 1.5f))
                g.DrawPolygon(outer, oct);

            DrawSoulFlameOrb(g, 48f, 52f, 20f, 0.5f, 1.0f);
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    // 5. SIX SKILL MASTERY UPGRADE ICONS (256x256 soul-infused dark gothic icons)
    private static void GenerateSkillUpgradeIcons(string outRoot)
    {
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Rending Dash.png"),
            Color.FromArgb(255, 42, 12, 24), Color.FromArgb(255, 255, 58, 92), Color.FromArgb(255, 124, 212, 255), "rending_dash");
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Spinning Blade.png"),
            Color.FromArgb(255, 36, 14, 34), Color.FromArgb(255, 255, 118, 86), Color.FromArgb(255, 142, 198, 255), "spinning_blade");
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Ground Impact.png"),
            Color.FromArgb(255, 40, 20, 14), Color.FromArgb(255, 255, 158, 68), Color.FromArgb(255, 132, 206, 255), "ground_impact");
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Phantom Vault.png"),
            Color.FromArgb(255, 10, 34, 38), Color.FromArgb(255, 86, 248, 214), Color.FromArgb(255, 148, 224, 255), "phantom_vault");
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Volley.png"),
            Color.FromArgb(255, 14, 26, 40), Color.FromArgb(255, 120, 232, 255), Color.FromArgb(255, 182, 152, 255), "volley");
        GenerateSingleUpgradeIcon(Path.Combine(outRoot, "Upgrade Icon — Shadow Shot.png"),
            Color.FromArgb(255, 26, 10, 36), Color.FromArgb(255, 220, 62, 148), Color.FromArgb(255, 132, 204, 255), "shadow_shot");
    }

    private static void GenerateSingleUpgradeIcon(string path, Color bgTop, Color mainCol, Color soulCol, string kind)
    {
        const int sz = 256;
        using (var bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            using (var bg = new LinearGradientBrush(new PointF(0, 0), new PointF(sz, sz), bgTop, Color.FromArgb(255, 10, 8, 16)))
                g.FillRectangle(bg, 14, 14, sz - 28, sz - 28);
            DrawSoftGlow(g, 128f, 128f, 108f, 108f, Color.FromArgb(115, mainCol), Color.Transparent);
            DrawSoftGlow(g, 192f, 64f, 64f, 64f, Color.FromArgb(85, soulCol), Color.Transparent);

            switch (kind)
            {
                case "rending_dash":
                    DrawSlashCut(g, new PointF(42f, 196f), new PointF(214f, 54f), 26f, mainCol, Color.White);
                    DrawSlashCut(g, new PointF(52f, 66f), new PointF(208f, 198f), 22f, soulCol, Color.White);
                    DrawStarburst(g, 134f, 128f, 44f, 8, Color.White, mainCol);
                    break;
                case "spinning_blade":
                    using (var p1 = new Pen(mainCol, 16f)) g.DrawArc(p1, 46, 46, 164, 164, -30, 155);
                    using (var p2 = new Pen(soulCol, 14f)) g.DrawArc(p2, 46, 46, 164, 164, 150, 155);
                    using (var p3 = new Pen(Color.White, 5f)) { g.DrawArc(p3, 54, 54, 148, 148, -20, 135); g.DrawArc(p3, 54, 54, 148, 148, 160, 135); }
                    DrawStarburst(g, 128f, 128f, 34f, 6, Color.White, soulCol);
                    break;
                case "ground_impact":
                    using (var gp = new GraphicsPath()) {
                        gp.AddPolygon(new[] { new PointF(112, 42), new PointF(144, 42), new PointF(138, 178), new PointF(128, 206), new PointF(118, 178) });
                        using (var b = new LinearGradientBrush(new PointF(112, 42), new PointF(144, 206), Color.White, mainCol)) g.FillPath(b, gp);
                    }
                    using (var guard = new Pen(Color.FromArgb(255, 224, 192, 142), 10f)) g.DrawLine(guard, 88, 72, 168, 72);
                    using (var shock = new Pen(soulCol, 8f)) g.DrawEllipse(shock, 44, 164, 168, 52);
                    using (var shock2 = new Pen(mainCol, 4f)) g.DrawEllipse(shock2, 66, 174, 124, 34);
                    break;
                case "phantom_vault":
                    using (var ring = new Pen(soulCol, 7f)) g.DrawEllipse(ring, 38, 56, 60, 144);
                    DrawSlashCut(g, new PointF(68, 128), new PointF(220, 74), 16f, mainCol, Color.White);
                    DrawSlashCut(g, new PointF(62, 128), new PointF(226, 128), 20f, soulCol, Color.White);
                    DrawSlashCut(g, new PointF(68, 128), new PointF(220, 182), 16f, mainCol, Color.White);
                    DrawStarburst(g, 188, 128, 36, 8, Color.White, mainCol);
                    break;
                case "volley":
                    for (int a = 0; a < 5; a++)
                    {
                        float sx = 54f + a * 34f, sy = 44f + (a % 2) * 18f;
                        DrawSlashCut(g, new PointF(sx, sy), new PointF(sx + 56f, sy + 126f), 11f, a % 2 == 0 ? mainCol : soulCol, Color.White);
                    }
                    break;
                case "shadow_shot":
                    DrawSoftGlow(g, 128f, 128f, 76f, 76f, Color.FromArgb(200, 180, 26, 118), Color.Transparent);
                    using (var b = new SolidBrush(Color.FromArgb(255, 16, 6, 26))) g.FillEllipse(b, 86, 86, 84, 84);
                    using (var rim = new Pen(mainCol, 6f)) g.DrawEllipse(rim, 86, 86, 84, 84);
                    DrawSlashCut(g, new PointF(34, 168), new PointF(224, 88), 22f, soulCol, Color.White);
                    DrawStarburst(g, 198, 98, 36, 8, Color.White, mainCol);
                    break;
            }

            // Soul Ascension Chevron badge in top-right corner
            var chev = new[] { new PointF(196, 56), new PointF(214, 34), new PointF(232, 56) };
            using (var pGlow = new Pen(Color.FromArgb(165, soulCol), 8f))
            using (var pCore = new Pen(Color.FromArgb(245, 232, 250, 255), 3.5f))
            {
                pGlow.LineJoin = LineJoin.Round; pCore.LineJoin = LineJoin.Round;
                g.DrawLines(pGlow, chev);
                g.DrawLines(pCore, chev);
            }

            // Gothic metal border with soul-azure inner trim
            using (var dark = new Pen(Color.FromArgb(255, 12, 10, 18), 16f)) g.DrawRectangle(dark, 8, 8, sz - 16, sz - 16);
            using (var outer = new Pen(Color.FromArgb(255, 146, 174, 214), 5f)) g.DrawRectangle(outer, 12, 12, sz - 24, sz - 24);
            using (var inner = new Pen(Color.FromArgb(185, soulCol), 2f)) g.DrawRectangle(inner, 18, 18, sz - 36, sz - 36);
            int[] pts = { 16, sz - 16 };
            foreach (int x in pts)
                foreach (int y in pts)
                    using (var b = new SolidBrush(Color.FromArgb(255, 208, 234, 255)))
                        g.FillEllipse(b, x - 5, y - 5, 10, 10);

            bmp.Save(path, ImageFormat.Png);
        }
    }

    // ==================== SOUL & VFX DRAWING HELPERS ====================
    private static void DrawSoulFlameOrb(Graphics g, float cx, float cy, float radius, float phase, float intensity)
    {
        float sway = (float)Math.Sin(phase) * 3.5f;
        DrawSoftGlow(g, cx, cy, radius * 2.2f, radius * 2.3f, Color.FromArgb((int)(135 * intensity), 82, 138, 255), Color.Transparent);
        DrawSoftGlow(g, cx, cy, radius * 1.45f, radius * 1.55f, Color.FromArgb((int)(175 * intensity), 96, 212, 255), Color.Transparent);

        // Outer teardrop ethereal flame silhouette
        using (var gp = new GraphicsPath())
        {
            gp.AddBezier(cx, cy + radius * 0.92f, cx - radius * 1.08f, cy + radius * 0.65f, cx - radius * 0.85f, cy - radius * 0.45f, cx + sway, cy - radius * 1.48f);
            gp.AddBezier(cx + sway, cy - radius * 1.48f, cx + radius * 0.85f, cy - radius * 0.45f, cx + radius * 1.08f, cy + radius * 0.65f, cx, cy + radius * 0.92f);
            using (var br = new LinearGradientBrush(new PointF(cx, cy - radius * 1.5f), new PointF(cx, cy + radius),
                Color.FromArgb(235, 152, 128, 255), Color.FromArgb(245, 76, 218, 255)))
                g.FillPath(br, gp);
        }
        // Bright cyan-white spirit core
        using (var gp2 = new GraphicsPath())
        {
            float r2 = radius * 0.58f;
            gp2.AddBezier(cx, cy + r2 * 0.82f, cx - r2 * 0.95f, cy + r2 * 0.55f, cx - r2 * 0.72f, cy - r2 * 0.35f, cx + sway * 0.5f, cy - r2 * 1.25f);
            gp2.AddBezier(cx + sway * 0.5f, cy - r2 * 1.25f, cx + r2 * 0.72f, cy - r2 * 0.35f, cx + r2 * 0.95f, cy + r2 * 0.55f, cx, cy + r2 * 0.82f);
            using (var b = new SolidBrush(Color.FromArgb(245, 232, 252, 255)))
                g.FillPath(b, gp2);
        }
    }

    private static void DrawWispDot(Graphics g, float x, float y, float r)
    {
        DrawSoftGlow(g, x, y, r * 2.2f, r * 2.2f, Color.FromArgb(185, 114, 206, 255), Color.Transparent);
        using (var b = new SolidBrush(Color.FromArgb(245, 228, 250, 255)))
            g.FillEllipse(b, x - r * 0.65f, y - r * 0.65f, r * 1.3f, r * 1.3f);
    }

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

    private static void DrawSlashCut(Graphics g, PointF a, PointF b, float width, Color outerCol, Color coreCol)
    {
        float dx = b.X - a.X, dy = b.Y - a.Y;
        float len = Math.Max(1f, (float)Math.Sqrt(dx * dx + dy * dy));
        float nx = -dy / len, ny = dx / len;
        PointF mid = new PointF((a.X + b.X) * 0.5f, (a.Y + b.Y) * 0.5f);
        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(new[] { a, new PointF(mid.X + nx * width * 0.55f, mid.Y + ny * width * 0.55f), b, new PointF(mid.X - nx * width * 0.55f, mid.Y - ny * width * 0.55f) });
            using (var br = new SolidBrush(outerCol)) g.FillPath(br, gp);
        }
        using (var gp = new GraphicsPath())
        {
            gp.AddPolygon(new[] { a, new PointF(mid.X + nx * width * 0.22f, mid.Y + ny * width * 0.22f), b, new PointF(mid.X - nx * width * 0.22f, mid.Y - ny * width * 0.22f) });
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
            float px = (float)-Math.Sin(a) * 3.2f, py = (float)Math.Cos(a) * 3.2f;
            using (var gp = new GraphicsPath())
            {
                gp.AddPolygon(new[] { new PointF(cx - px, cy - py), new PointF(cx + (float)Math.Cos(a) * len, cy + (float)Math.Sin(a) * len), new PointF(cx + px, cy + py) });
                using (var b = new SolidBrush(coreColor)) g.FillPath(b, gp);
            }
        }
    }

    private static void DrawDiamond(Graphics g, float cx, float cy, float r, Color col)
    {
        using (var b = new SolidBrush(col))
            g.FillPolygon(b, new[] { new PointF(cx, cy - r), new PointF(cx + r * 0.7f, cy), new PointF(cx, cy + r), new PointF(cx - r * 0.7f, cy) });
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies @("System.Drawing.dll")
[SoulAndUpgradeAssetGenerator]::GenerateAll($soulOutRoot, $iconOutRoot)
