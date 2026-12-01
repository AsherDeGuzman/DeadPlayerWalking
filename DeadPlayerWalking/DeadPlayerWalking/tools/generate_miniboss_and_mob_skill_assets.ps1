$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$miniBossRoot = Join-Path $projectRoot "ASSETS\BOSS ASSETS\MiniBosses"
$miniBossVfxRoot = Join-Path $projectRoot "ASSETS\VISUAL EFFECTS ASSETS\MiniBoss Skills"
$mobVfxRoot = Join-Path $projectRoot "ASSETS\VISUAL EFFECTS ASSETS\Mob Skills"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class MiniBossAndMobSkillAssetGenerator
{
    private const int BossCell = 256;

    private struct BossSpec
    {
        public string Folder;
        public string Style; // "melee", "ranged", "mage"
        public bool Floating;
        public Color Primary;
        public Color Secondary;
        public int Seed;
    }

    public static void GenerateAll(string miniBossRoot, string miniBossVfxRoot, string mobVfxRoot)
    {
        Directory.CreateDirectory(miniBossRoot);
        Directory.CreateDirectory(miniBossVfxRoot);
        Directory.CreateDirectory(mobVfxRoot);

        var specs = new BossSpec[]
        {
            new BossSpec { Folder = "Floor01_OssuaryGaoler", Style = "melee", Floating = false, Primary = Color.FromArgb(255, 168, 56), Secondary = Color.FromArgb(255, 224, 152), Seed = 101 },
            new BossSpec { Folder = "Floor02_CryptMarksman", Style = "ranged", Floating = false, Primary = Color.FromArgb(255, 122, 48), Secondary = Color.FromArgb(132, 188, 255), Seed = 202 },
            new BossSpec { Folder = "Floor03_BoneCantor", Style = "mage", Floating = true, Primary = Color.FromArgb(68, 232, 148), Secondary = Color.FromArgb(228, 240, 212), Seed = 303 },
            new BossSpec { Folder = "Floor04_IronJuggernaut", Style = "melee", Floating = false, Primary = Color.FromArgb(255, 108, 36), Secondary = Color.FromArgb(255, 206, 108), Seed = 404 },
            new BossSpec { Folder = "Floor05_FrostMatriarch", Style = "mage", Floating = true, Primary = Color.FromArgb(108, 218, 255), Secondary = Color.FromArgb(220, 246, 255), Seed = 505 },
            new BossSpec { Folder = "Floor06_PlagueHarvester", Style = "ranged", Floating = false, Primary = Color.FromArgb(106, 236, 92), Secondary = Color.FromArgb(182, 255, 156), Seed = 606 },
            new BossSpec { Folder = "Floor07_CrimsonArchon", Style = "mage", Floating = true, Primary = Color.FromArgb(255, 48, 86), Secondary = Color.FromArgb(255, 182, 92), Seed = 707 },
            new BossSpec { Folder = "Floor08_GraveHunter", Style = "ranged", Floating = false, Primary = Color.FromArgb(206, 82, 255), Secondary = Color.FromArgb(255, 92, 156), Seed = 808 },
            new BossSpec { Folder = "Floor09_ChainWarden", Style = "melee", Floating = false, Primary = Color.FromArgb(255, 74, 48), Secondary = Color.FromArgb(255, 198, 96), Seed = 909 },
        };

        foreach (var spec in specs)
        {
            string dir = Path.Combine(miniBossRoot, spec.Folder);
            Directory.CreateDirectory(dir);
            string rawPath = Path.Combine(dir, "portrait_raw.png");
            if (!File.Exists(rawPath) && spec.Folder == "Floor08_GraveHunter")
            {
                string archerSrc = Path.Combine(Path.GetDirectoryName(Path.GetDirectoryName(miniBossRoot)), @"ORDINARY ENEMY ASSETS\Asset 21 — Dungeon archer.png");
                SynthesizeGraveHuntressPortrait(archerSrc, rawPath);
            }
            if (!File.Exists(rawPath))
            {
                Console.WriteLine("MISSING_RAW: " + rawPath);
                continue;
            }
            GenerateBossAnimationSet(dir, rawPath, spec);
        }

        // 10 Mini-Boss Skill VFX Sheets
        GenerateSummonPortalVfx(miniBossVfxRoot);
        GenerateShockwaveSlamVfx(miniBossVfxRoot);
        GenerateHeavyCleaveVfx(miniBossVfxRoot);
        GenerateArmoredChargeVfx(miniBossVfxRoot);
        GenerateFrostNovaVfx(miniBossVfxRoot);
        GenerateNecroEruptionVfx(miniBossVfxRoot);
        GenerateVenomPoolVfx(miniBossVfxRoot);
        GenerateCrimsonMeteorVfx(miniBossVfxRoot);
        GeneratePhantomBlinkVfx(miniBossVfxRoot);
        GenerateSniperRailVfx(miniBossVfxRoot);

        // 2 Regular Mob Skill VFX Sheets
        GenerateMobLeapImpactVfx(mobVfxRoot);
        GenerateMobChargedArrowVfx(mobVfxRoot);

        Console.WriteLine("MINIBOSS_AND_MOB_ASSETS_OK");
    }

    private static void SynthesizeGraveHuntressPortrait(string archerSrcPath, string outPath)
    {
        var canvas = new Bitmap(512, 512, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(canvas))
        {
            g.Clear(Color.White);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            if (File.Exists(archerSrcPath))
            {
                using (var rawSrc = new Bitmap(archerSrcPath))
                using (var src = RemoveSolidBackground(rawSrc))
                using (var styled = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb))
                {
                    // Restyle into a regal deep-plum, obsidian & crimson-violet Grave Huntress pixel-art sprite
                    for (int y = 0; y < src.Height; y++)
                    {
                        for (int x = 0; x < src.Width; x++)
                        {
                            Color c = src.GetPixel(x, y);
                            if (c.A < 22) continue;
                            float lum = (c.R * 0.299f + c.G * 0.587f + c.B * 0.114f) / 255f;
                            bool isReddish = c.R > c.G + 20;
                            int nr, ng, nb;
                            if (isReddish)
                            {
                                nr = Math.Min(255, (int)(c.R * 1.12f + 24));
                                ng = Math.Max(0, (int)(c.G * 0.42f + 12));
                                nb = Math.Min(255, (int)(c.R * 0.72f + 48));
                            }
                            else
                            {
                                nr = Math.Min(255, (int)(c.R * 0.78f + 32 * lum));
                                ng = Math.Min(255, (int)(c.G * 0.52f + 14 * lum));
                                nb = Math.Min(255, (int)(c.B * 0.96f + 56 * lum));
                            }
                            styled.SetPixel(x, y, Color.FromArgb(c.A, nr, ng, nb));
                        }
                    }

                    // Scale cleanly to fill 512x512 with generous whitespace margin (matching the other 8 portraits)
                    float s = Math.Min(380f / styled.Width, 420f / styled.Height);
                    float dw = styled.Width * s;
                    float dh = styled.Height * s;
                    float dx = (512f - dw) * 0.5f;
                    float dy = 468f - dh;

                    // Subtle dark-violet spectral afterimage silhouette offset slightly behind
                    using (var ghost = TransformSpritePixels(styled, Color.FromArgb(185, 58, 224), 0.78f, 0f, Color.Magenta, 88))
                    {
                        g.InterpolationMode = InterpolationMode.NearestNeighbor;
                        g.DrawImage(ghost, dx - 18f, dy - 6f, dw, dh);
                    }

                    // Crisp main pixel-art huntress sprite
                    g.InterpolationMode = InterpolationMode.NearestNeighbor;
                    g.PixelOffsetMode = PixelOffsetMode.Half;
                    g.DrawImage(styled, dx, dy, dw, dh);
                }
            }
        }
        canvas.Save(outPath, ImageFormat.Png);
        canvas.Dispose();
    }

    private static Bitmap RemoveSolidBackground(Bitmap src)
    {
        int w = src.Width;
        int h = src.Height;
        var dst = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(dst))
        {
            g.DrawImage(src, 0, 0, w, h);
        }

        // Sample average background from corners
        Color[] corners = {
            dst.GetPixel(1, 1),
            dst.GetPixel(w - 2, 1),
            dst.GetPixel(1, h - 2),
            dst.GetPixel(w - 2, h - 2)
        };
        int bgR = (corners[0].R + corners[1].R + corners[2].R + corners[3].R) / 4;
        int bgG = (corners[0].G + corners[1].G + corners[2].G + corners[3].G) / 4;
        int bgB = (corners[0].B + corners[1].B + corners[2].B + corners[3].B) / 4;

        bool[,] visited = new bool[w, h];
        bool[,] bgMask = new bool[w, h];
        var queue = new Queue<Point>();

        Action<int, int> enqueueIfBg = (x, y) =>
        {
            if (x < 0 || x >= w || y < 0 || y >= h || visited[x, y]) return;
            Color c = dst.GetPixel(x, y);
            if (c.A < 15)
            {
                visited[x, y] = true;
                bgMask[x, y] = true;
                queue.Enqueue(new Point(x, y));
                return;
            }
            int dr = c.R - bgR;
            int dg = c.G - bgG;
            int db = c.B - bgB;
            int distSq = dr * dr + dg * dg + db * db;
            int sat = Math.Max(c.R, Math.Max(c.G, c.B)) - Math.Min(c.R, Math.Min(c.G, c.B));
            if (distSq <= 56 * 56 && sat <= 36)
            {
                visited[x, y] = true;
                bgMask[x, y] = true;
                queue.Enqueue(new Point(x, y));
            }
        };

        for (int x = 0; x < w; x++) { enqueueIfBg(x, 0); enqueueIfBg(x, h - 1); }
        for (int y = 0; y < h; y++) { enqueueIfBg(0, y); enqueueIfBg(w - 1, y); }

        int[] dx = { 1, -1, 0, 0 };
        int[] dy = { 0, 0, 1, -1 };
        while (queue.Count > 0)
        {
            Point p = queue.Dequeue();
            for (int k = 0; k < 4; k++)
            {
                enqueueIfBg(p.X + dx[k], p.Y + dy[k]);
            }
        }

        // Clear background mask and soften 1px white halo fringe
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                if (bgMask[x, y])
                {
                    dst.SetPixel(x, y, Color.Transparent);
                }
            }
        }

        // Defringe border pixels adjacent to transparent background
        for (int y = 1; y < h - 1; y++)
        {
            for (int x = 1; x < w - 1; x++)
            {
                if (bgMask[x, y]) continue;
                bool touchesBg = bgMask[x - 1, y] || bgMask[x + 1, y] || bgMask[x, y - 1] || bgMask[x, y + 1];
                if (!touchesBg) continue;
                Color c = dst.GetPixel(x, y);
                int dr = c.R - bgR;
                int dg = c.G - bgG;
                int db = c.B - bgB;
                int dist = (int)Math.Sqrt(dr * dr + dg * dg + db * db);
                int sat = Math.Max(c.R, Math.Max(c.G, c.B)) - Math.Min(c.R, Math.Min(c.G, c.B));
                if (dist < 95 && sat < 45)
                {
                    int newA = Math.Max(0, (int)(c.A * ((dist - 40f) / 60f)));
                    dst.SetPixel(x, y, Color.FromArgb(Math.Min(255, newA), Math.Max(0, c.R - 35), Math.Max(0, c.G - 35), Math.Max(0, c.B - 35)));
                }
            }
        }

        // Trim tightly to visible bounding box
        int minX = w, minY = h, maxX = -1, maxY = -1;
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                if (dst.GetPixel(x, y).A > 28)
                {
                    if (x < minX) minX = x;
                    if (y < minY) minY = y;
                    if (x > maxX) maxX = x;
                    if (y > maxY) maxY = y;
                }
            }
        }
        if (maxX < minX) return dst;
        int tw = maxX - minX + 1;
        int th = maxY - minY + 1;
        var trimmed = new Bitmap(tw, th, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(trimmed))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.DrawImage(dst, new Rectangle(0, 0, tw, th), new Rectangle(minX, minY, tw, th), GraphicsUnit.Pixel);
        }
        dst.Dispose();
        return trimmed;
    }

    private static Bitmap RenderCharacterFrame(
        Bitmap sprite,
        BossSpec spec,
        float scaleX,
        float scaleY,
        float offsetX,
        float offsetY,
        float rotDeg,
        float glowStrength,
        Color? flashOverlay,
        float flashAmount,
        float dissolveProgress,
        int frameSeed,
        string effectKind,
        float effectT
    )
    {
        var cell = new Bitmap(BossCell, BossCell, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(cell))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            float maxTargetH = 196f;
            float maxTargetW = 196f;
            float baseScale = Math.Min(maxTargetW / sprite.Width, maxTargetH / sprite.Height);
            float drawW = sprite.Width * baseScale * scaleX;
            float drawH = sprite.Height * baseScale * scaleY;

            float footY = (spec.Floating ? 222f : 238f) + offsetY;
            float cx = BossCell * 0.5f + offsetX;
            float cy = footY - drawH * 0.5f;

            // Ground shadow and themed aura behind boss
            if (dissolveProgress < 0.85f)
            {
                float alphaFade = 1f - dissolveProgress;
                DrawSoftGlow(g, cx, 236f, 66f, 18f, Color.FromArgb((int)(125 * alphaFade), 12, 8, 18), Color.Transparent);
                DrawSoftGlow(g, cx, cy, 88f, 94f, Color.FromArgb((int)(78 * glowStrength * alphaFade), spec.Primary), Color.Transparent);
            }

            // Mage orbiting arcane runes behind body
            if (spec.Floating && dissolveProgress < 0.5f)
            {
                double ang = frameSeed * 0.78;
                if (Math.Sin(ang) < 0)
                {
                    float rx = cx + (float)Math.Cos(ang) * 74f;
                    float ry = cy + (float)Math.Sin(ang) * 20f;
                    DrawEnergyOrb(g, rx, ry, 8.5f, spec.Primary, spec.Secondary);
                }
            }

            // Prepare sprite (optionally tinted or dissolved)
            using (var working = TransformSpritePixels(sprite, flashOverlay, flashAmount, dissolveProgress, spec.Primary, frameSeed))
            {
                var state = g.Save();
                g.TranslateTransform(cx, footY);
                g.RotateTransform(rotDeg);
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(working, new RectangleF(-drawW * 0.5f, -drawH, drawW, drawH));
                g.Restore(state);
            }

            // Front orbiting rune for mages
            if (spec.Floating && dissolveProgress < 0.5f)
            {
                double ang = frameSeed * 0.78;
                if (Math.Sin(ang) >= 0)
                {
                    float rx = cx + (float)Math.Cos(ang) * 74f;
                    float ry = cy + (float)Math.Sin(ang) * 20f;
                    DrawEnergyOrb(g, rx, ry, 9.5f, spec.Primary, spec.Secondary);
                }
            }

            // Attack / cast overlay VFX directly on frame
            if (effectKind == "charge")
            {
                float r = 10f + effectT * 26f;
                DrawEnergyOrb(g, cx + 44f, cy - 8f, r, spec.Primary, spec.Secondary);
                using (var p = new Pen(Color.FromArgb((int)(200 * effectT), spec.Secondary), 2.5f))
                {
                    g.DrawEllipse(p, cx + 44f - r * 1.4f, cy - 8f - r * 1.4f, r * 2.8f, r * 2.8f);
                }
            }
            else if (effectKind == "melee_slash")
            {
                DrawCrescentArc(g, cx + 14f, cy, 86f + effectT * 22f, -110f + effectT * 42f, 165f, 18f - effectT * 6f,
                    Color.FromArgb((int)(225 * (1f - effectT * 0.25f)), spec.Primary),
                    Color.FromArgb((int)(240 * (1f - effectT * 0.30f)), spec.Secondary));
            }
            else if (effectKind == "ranged_flash")
            {
                float fx = cx + 56f;
                float fy = cy - 6f;
                DrawSoftGlow(g, fx, fy, 42f + effectT * 26f, 24f + effectT * 14f, Color.FromArgb((int)(220 * (1f - effectT * 0.4f)), spec.Primary), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(240 * (1f - effectT * 0.3f)), spec.Secondary), 4f))
                {
                    g.DrawLine(p, fx - 12f, fy, fx + 44f + effectT * 22f, fy);
                }
            }
            else if (effectKind == "mage_cast")
            {
                DrawSoftGlow(g, cx + 28f, cy - 28f, 52f + effectT * 30f, 52f + effectT * 30f, Color.FromArgb((int)(210 * (1f - effectT * 0.35f)), spec.Primary), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(230 * (1f - effectT * 0.3f)), spec.Secondary), 3f))
                {
                    float rr = 22f + effectT * 44f;
                    g.DrawEllipse(p, cx + 28f - rr, cy - 28f - rr, rr * 2f, rr * 2f);
                }
            }

            // Ambient sparks / embers
            var rng = new Random(spec.Seed * 31 + frameSeed * 17);
            int sparkCount = dissolveProgress > 0.05f ? (int)(26 * (1f - dissolveProgress * 0.4f)) : (int)(8 * glowStrength);
            for (int s = 0; s < sparkCount; s++)
            {
                float sx = cx + ((float)rng.NextDouble() - 0.5f) * (drawW + 30f);
                float sy = cy + ((float)rng.NextDouble() - 0.5f) * (drawH + 20f) - dissolveProgress * 46f;
                float r = 1.4f + (float)rng.NextDouble() * 2.6f;
                Color col = (s % 2 == 0) ? spec.Primary : spec.Secondary;
                int a = Math.Min(255, (int)((130 + rng.Next(115)) * (1f - dissolveProgress * 0.5f)));
                using (var b = new SolidBrush(Color.FromArgb(a, col)))
                    g.FillEllipse(b, sx - r, sy - r, r * 2f, r * 2f);
            }
        }
        return cell;
    }

    private static Bitmap TransformSpritePixels(Bitmap src, Color? flashColor, float flashAmount, float dissolveProgress, Color dissolveTint, int seed)
    {
        if (flashAmount <= 0.01f && dissolveProgress <= 0.01f)
            return new Bitmap(src);

        int w = src.Width;
        int h = src.Height;
        var dst = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                Color c = src.GetPixel(x, y);
                if (c.A < 15) continue;

                int r = c.R, g = c.G, b = c.B, a = c.A;
                if (flashColor.HasValue && flashAmount > 0.01f)
                {
                    Color fc = flashColor.Value;
                    r = (int)(r + (fc.R - r) * flashAmount);
                    g = (int)(g + (fc.G - g) * flashAmount);
                    b = (int)(b + (fc.B - b) * flashAmount);
                }
                if (dissolveProgress > 0.01f)
                {
                    int hash = ((x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)) & 255;
                    float threshold = (hash / 255f) * 0.65f + (1f - (float)y / h) * 0.35f;
                    if (threshold < dissolveProgress) continue;
                    if (threshold < dissolveProgress + 0.14f)
                    {
                        r = dissolveTint.R;
                        g = dissolveTint.G;
                        b = dissolveTint.B;
                    }
                    a = (int)(a * Math.Max(0f, 1f - dissolveProgress * 0.72f));
                }
                dst.SetPixel(x, y, Color.FromArgb(Math.Max(0, Math.Min(255, a)), Math.Max(0, Math.Min(255, r)), Math.Max(0, Math.Min(255, g)), Math.Max(0, Math.Min(255, b))));
            }
        }
        return dst;
    }

    private static void GenerateBossAnimationSet(string dir, string rawPath, BossSpec spec)
    {
        using (var raw = new Bitmap(rawPath))
        using (var clean = RemoveSolidBackground(raw))
        {
            // Clean normalized portrait
            using (var portrait = RenderCharacterFrame(clean, spec, 1f, 1f, 0f, 0f, 0f, 0.75f, null, 0f, 0f, 1, "", 0f))
            {
                portrait.Save(Path.Combine(dir, "portrait.png"), ImageFormat.Png);
            }

            // 1. IDLE (6 frames)
            var idle = new List<Bitmap>();
            for (int i = 0; i < 6; i++)
            {
                double phase = i * Math.PI * 2.0 / 6.0;
                float s = (float)Math.Sin(phase);
                float sx = 1f - s * 0.022f;
                float sy = 1f + s * 0.028f;
                float oy = spec.Floating ? (s * 7.5f - 6f) : 0f;
                idle.Add(RenderCharacterFrame(clean, spec, sx, sy, 0f, oy, s * 1.1f, 0.75f + 0.25f * Math.Abs(s), null, 0f, 0f, 10 + i, "", 0f));
            }
            SaveStrip(Path.Combine(dir, "idle_sheet.png"), idle);

            // 2. WALK (8 frames)
            var walk = new List<Bitmap>();
            for (int i = 0; i < 8; i++)
            {
                double phase = i * Math.PI * 2.0 / 8.0;
                float sinP = (float)Math.Sin(phase);
                float bounce = Math.Abs(sinP);
                float oy = spec.Floating ? (sinP * 6.5f - 8f) : (-bounce * 8.5f);
                float rot = spec.Floating ? (4.5f + sinP * 2.0f) : (sinP * 5.2f);
                float sx = 1f + bounce * 0.03f;
                float sy = 1f - bounce * 0.025f;
                walk.Add(RenderCharacterFrame(clean, spec, sx, sy, sinP * 3.5f, oy, rot, 0.85f, null, 0f, 0f, 20 + i, "", 0f));
            }
            SaveStrip(Path.Combine(dir, "walk_sheet.png"), walk);

            // 3. ATTACK / SKILL CAST (8 frames)
            var atk = new List<Bitmap>();
            for (int i = 0; i < 8; i++)
            {
                float ox = 0f, oy = 0f, rot = 0f, sx = 1f, sy = 1f, glow = 0.9f;
                string fx = "";
                float fxT = 0f;
                if (i <= 2)
                {
                    float t = i / 2f;
                    ox = -12f * t;
                    oy = spec.Floating ? -10f : 3f * t;
                    rot = -8f * t;
                    sx = 1f - 0.04f * t;
                    sy = 1f + 0.05f * t;
                    glow = 1.0f + t * 0.55f;
                    fx = "charge";
                    fxT = t;
                }
                else if (i <= 5)
                {
                    float t = (i - 3) / 2f;
                    ox = 18f - t * 6f;
                    oy = spec.Floating ? -14f : -4f * (1f - t);
                    rot = 11f - t * 5f;
                    sx = 1.08f - t * 0.04f;
                    sy = 0.95f + t * 0.03f;
                    glow = 1.6f;
                    fx = spec.Style == "melee" ? "melee_slash" : (spec.Style == "ranged" ? "ranged_flash" : "mage_cast");
                    fxT = t;
                }
                else
                {
                    float t = (i - 6) / 2f;
                    ox = 8f * (1f - t);
                    rot = 4f * (1f - t);
                    glow = 1.1f - t * 0.3f;
                }
                atk.Add(RenderCharacterFrame(clean, spec, sx, sy, ox, oy, rot, glow, spec.Secondary, (i == 3 ? 0.22f : 0f), 0f, 30 + i, fx, fxT));
            }
            SaveStrip(Path.Combine(dir, "attack_sheet.png"), atk);

            // 4. HURT (4 frames)
            var hurt = new List<Bitmap>();
            for (int i = 0; i < 4; i++)
            {
                float t = i / 3f;
                float ox = -14f * (1f - t * 0.65f);
                float rot = -9f * (1f - t * 0.6f);
                float flash = (i < 2) ? 0.68f : 0.25f;
                hurt.Add(RenderCharacterFrame(clean, spec, 0.96f, 1.04f, ox, 0f, rot, 0.6f, Color.FromArgb(255, 245, 232), flash, 0f, 40 + i, "", 0f));
            }
            SaveStrip(Path.Combine(dir, "hurt_sheet.png"), hurt);

            // 5. DEATH (6 frames)
            var death = new List<Bitmap>();
            for (int i = 0; i < 6; i++)
            {
                float t = i / 5f;
                float dissolve = 0.12f + t * 0.85f;
                float oy = t * 18f;
                float rot = -18f * t;
                death.Add(RenderCharacterFrame(clean, spec, 1f + t * 0.08f, 1f - t * 0.16f, 0f, oy, rot, 1.2f * (1f - t * 0.5f), spec.Primary, t * 0.45f, dissolve, 50 + i, "", 0f));
            }
            SaveStrip(Path.Combine(dir, "death_sheet.png"), death);
        }
    }

    // ==================== MINI-BOSS SKILL VFX SHEETS ====================

    private static void GenerateSummonPortalVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 128f, cy = 178f;
                float open = (float)Math.Sin(t * Math.PI);
                float rx = 26f + open * 72f;
                float ry = rx * 0.42f;
                // Runic ground glow
                DrawSoftGlow(g, cx, cy, rx * 1.3f, ry * 1.4f, Color.FromArgb((int)(200 * open), 148, 255, 212), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(240 * open), 235, 255, 245), 3.2f))
                    g.DrawEllipse(p, cx - rx, cy - ry, rx * 2f, ry * 2f);
                using (var p2 = new Pen(Color.FromArgb((int)(190 * open), 98, 232, 188), 2f))
                    g.DrawEllipse(p2, cx - rx * 0.68f, cy - ry * 0.68f, rx * 1.36f, ry * 1.36f);
                // Rising beacon pillar
                float pillarW = 18f + open * 46f;
                float pillarH = 60f + open * 155f;
                using (var brush = new LinearGradientBrush(new PointF(cx, cy), new PointF(cx, cy - pillarH),
                    Color.FromArgb((int)(205 * open), 186, 255, 232), Color.Transparent))
                {
                    g.FillRectangle(brush, cx - pillarW * 0.5f, cy - pillarH, pillarW, pillarH);
                }
                // Rising rune motes
                var rng = new Random(1100 + i * 19);
                for (int k = 0; k < 14; k++)
                {
                    float mx = cx + ((float)rng.NextDouble() - 0.5f) * rx * 1.5f;
                    float my = cy - (float)rng.NextDouble() * pillarH;
                    float mr = 2f + (float)rng.NextDouble() * 3.5f;
                    using (var b = new SolidBrush(Color.FromArgb((int)(230 * open), 235, 255, 250)))
                        g.FillEllipse(b, mx - mr, my - mr, mr * 2f, mr * 2f);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Summon Portal VFX Sheet.png"), frames);
    }

    private static void GenerateShockwaveSlamVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(320, 320, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 160f, cy = 160f;
                float fade = 1f - t * 0.85f;
                float r = 24f + t * 124f;
                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 1.15f, Color.FromArgb((int)(185 * fade), 255, 138, 48), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(245 * fade), 255, 196, 98), 11f * (1f - t * 0.65f)))
                    g.DrawEllipse(p, cx - r, cy - r, r * 2f, r * 2f);
                using (var p2 = new Pen(Color.FromArgb((int)(225 * fade), 255, 245, 224), 4f * (1f - t * 0.5f)))
                    g.DrawEllipse(p2, cx - r * 0.82f, cy - r * 0.82f, r * 1.64f, r * 1.64f);
                // Radial fracture cracks
                for (int k = 0; k < 10; k++)
                {
                    float ang = k * (float)(Math.PI * 2.0 / 10.0) + 0.15f;
                    float r0 = 14f + t * 22f;
                    float r1 = r * 0.96f;
                    using (var cp = new Pen(Color.FromArgb((int)(210 * fade), 255, 118, 44), 3.2f * (1f - t * 0.5f)))
                        g.DrawLine(cp, cx + (float)Math.Cos(ang) * r0, cy + (float)Math.Sin(ang) * r0,
                            cx + (float)Math.Cos(ang) * r1, cy + (float)Math.Sin(ang) * r1);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Shockwave Slam VFX Sheet.png"), frames);
    }

    private static void GenerateHeavyCleaveVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(384, 320, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float fade = (float)Math.Sin(Math.Min(1f, t * 1.15f) * Math.PI);
                DrawCrescentArc(g, 130f, 160f, 108f + t * 56f, -88f + t * 22f, 176f, 34f * (1f - t * 0.45f),
                    Color.FromArgb((int)(235 * fade), 255, 112, 54),
                    Color.FromArgb((int)(250 * fade), 255, 240, 200));
                DrawCrescentArc(g, 130f, 160f, 84f + t * 44f, -72f + t * 24f, 144f, 16f * (1f - t * 0.45f),
                    Color.FromArgb((int)(200 * fade), 255, 62, 74),
                    Color.FromArgb((int)(235 * fade), 255, 248, 232));
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Heavy Cleave VFX Sheet.png"), frames);
    }

    private static void GenerateArmoredChargeVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(320, 224, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float fade = 1f - t * 0.7f;
                float frontX = 185f + t * 92f;
                DrawSoftGlow(g, frontX - 28f, 112f, 88f, 68f, Color.FromArgb((int)(195 * fade), 255, 122, 42), Color.Transparent);
                for (int s = 0; s < 9; s++)
                {
                    float y = 34f + s * 19.5f;
                    float len = 70f + (s % 3) * 34f;
                    using (var p = new Pen(Color.FromArgb((int)(220 * fade), s % 2 == 0 ? Color.FromArgb(255, 224, 140) : Color.FromArgb(255, 108, 42)), 4.5f - (s % 2) * 1.5f))
                        g.DrawLine(p, frontX - len, y, frontX, y + (112f - y) * 0.14f);
                }
                using (var p = new Pen(Color.FromArgb((int)(245 * fade), 255, 244, 210), 8f * (1f - t * 0.5f)))
                    g.DrawArc(p, frontX - 74f, 36f, 96f, 152f, -68f, 136f);
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Armored Charge VFX Sheet.png"), frames);
    }

    private static void GenerateFrostNovaVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(320, 320, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 160f, cy = 160f;
                float fade = 1f - t * 0.82f;
                float r = 20f + t * 128f;
                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 1.15f, Color.FromArgb((int)(195 * fade), 94, 216, 255), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(240 * fade), 182, 242, 255), 8f * (1f - t * 0.5f)))
                    g.DrawEllipse(p, cx - r, cy - r, r * 2f, r * 2f);
                for (int k = 0; k < 8; k++)
                {
                    float ang = k * (float)(Math.PI / 4.0) + t * 0.25f;
                    PointF[] shard = {
                        new PointF(cx + (float)Math.Cos(ang) * (r * 0.35f), cy + (float)Math.Sin(ang) * (r * 0.35f)),
                        new PointF(cx + (float)Math.Cos(ang + 0.12f) * (r * 0.72f), cy + (float)Math.Sin(ang + 0.12f) * (r * 0.72f)),
                        new PointF(cx + (float)Math.Cos(ang) * (r * 1.06f), cy + (float)Math.Sin(ang) * (r * 1.06f)),
                        new PointF(cx + (float)Math.Cos(ang - 0.12f) * (r * 0.72f), cy + (float)Math.Sin(ang - 0.12f) * (r * 0.72f)),
                    };
                    using (var b = new SolidBrush(Color.FromArgb((int)(225 * fade), 218, 248, 255)))
                        g.FillPolygon(b, shard);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Frost Nova VFX Sheet.png"), frames);
    }

    private static void GenerateNecroEruptionVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(288, 288, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 144f, cy = 196f;
                float pulse = (float)Math.Sin(t * Math.PI);
                float r = 24f + t * 92f;
                DrawSoftGlow(g, cx, cy, r * 1.2f, r * 0.65f, Color.FromArgb((int)(210 * pulse), 58, 232, 136), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(235 * pulse), 124, 255, 178), 5f))
                    g.DrawEllipse(p, cx - r, cy - r * 0.45f, r * 2f, r * 0.9f);
                // Erupting bone spikes
                float[] sxOffsets = { -46f, -20f, 0f, 22f, 48f };
                float[] heights = { 82f, 118f, 152f, 114f, 80f };
                for (int k = 0; k < sxOffsets.Length; k++)
                {
                    float h = heights[k] * pulse;
                    float bx = cx + sxOffsets[k];
                    PointF[] spike = {
                        new PointF(bx - 12f, cy),
                        new PointF(bx + (sxOffsets[k] * 0.14f), cy - h),
                        new PointF(bx + 12f, cy),
                    };
                    using (var b = new SolidBrush(Color.FromArgb((int)(245 * pulse), 232, 238, 214)))
                        g.FillPolygon(b, spike);
                    using (var ep = new Pen(Color.FromArgb((int)(220 * pulse), 64, 224, 138), 2.2f))
                        g.DrawPolygon(ep, spike);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Necro Eruption VFX Sheet.png"), frames);
    }

    private static void GenerateVenomPoolVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(288, 288, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 144f, cy = 154f;
                float fade = 1f - t * 0.76f;
                float r = 28f + t * 98f;
                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 0.85f, Color.FromArgb((int)(210 * fade), 86, 236, 72), Color.Transparent);
                using (var b = new SolidBrush(Color.FromArgb((int)(145 * fade), 62, 198, 56)))
                    g.FillEllipse(b, cx - r * 0.88f, cy - r * 0.62f, r * 1.76f, r * 1.24f);
                using (var p = new Pen(Color.FromArgb((int)(240 * fade), 188, 255, 136), 5f * (1f - t * 0.4f)))
                    g.DrawEllipse(p, cx - r, cy - r * 0.7f, r * 2f, r * 1.4f);
                var rng = new Random(6600 + i * 29);
                for (int k = 0; k < 14; k++)
                {
                    float ang = (float)(rng.NextDouble() * Math.PI * 2.0);
                    float dist = (float)rng.NextDouble() * r * 0.85f;
                    float bx = cx + (float)Math.Cos(ang) * dist;
                    float by = cy + (float)Math.Sin(ang) * dist * 0.65f - t * 38f;
                    float br = 4f + (float)rng.NextDouble() * 8f;
                    using (var bp = new Pen(Color.FromArgb((int)(230 * fade), 205, 255, 165), 2.2f))
                        g.DrawEllipse(bp, bx - br, by - br, br * 2f, br * 2f);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Venom Pool VFX Sheet.png"), frames);
    }

    private static void GenerateCrimsonMeteorVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(288, 320, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 144f, cy = 228f;
                float fade = 1f - Math.Max(0f, t - 0.45f) * 1.55f;
                if (t < 0.45f)
                {
                    float dropT = t / 0.45f;
                    float my = 24f + dropT * (cy - 24f);
                    DrawSoftGlow(g, cx, my, 46f, 68f, Color.FromArgb(230, 255, 58, 72), Color.Transparent);
                    DrawEnergyOrb(g, cx, my, 24f, Color.FromArgb(255, 68, 52), Color.FromArgb(255, 238, 176));
                }
                else
                {
                    float blastT = (t - 0.45f) / 0.55f;
                    float r = 28f + blastT * 102f;
                    DrawSoftGlow(g, cx, cy, r * 1.2f, r * 0.9f, Color.FromArgb((int)(225 * fade), 255, 42, 74), Color.Transparent);
                    using (var brush = new LinearGradientBrush(new PointF(cx, cy), new PointF(cx, cy - 180f),
                        Color.FromArgb((int)(220 * fade), 255, 118, 74), Color.Transparent))
                    {
                        float pw = (1f - blastT * 0.5f) * 84f;
                        g.FillRectangle(brush, cx - pw * 0.5f, cy - 180f, pw, 180f);
                    }
                    using (var p = new Pen(Color.FromArgb((int)(245 * fade), 255, 218, 138), 7f * (1f - blastT * 0.5f)))
                        g.DrawEllipse(p, cx - r, cy - r * 0.55f, r * 2f, r * 1.1f);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Crimson Meteor VFX Sheet.png"), frames);
    }

    private static void GeneratePhantomBlinkVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 128f, cy = 128f;
                float fade = 1f - t * 0.85f;
                float r = 18f + t * 98f;
                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 1.15f, Color.FromArgb((int)(210 * fade), 192, 68, 255), Color.Transparent);
                for (int k = 0; k < 6; k++)
                {
                    float ang = k * (float)(Math.PI / 3.0) + t * 1.6f;
                    float dx = cx + (float)Math.Cos(ang) * r * 0.72f;
                    float dy = cy + (float)Math.Sin(ang) * r * 0.72f;
                    PointF[] diamond = {
                        new PointF(dx, dy - 14f * fade),
                        new PointF(dx + 10f * fade, dy),
                        new PointF(dx, dy + 14f * fade),
                        new PointF(dx - 10f * fade, dy),
                    };
                    using (var b = new SolidBrush(Color.FromArgb((int)(235 * fade), 245, 168, 255)))
                        g.FillPolygon(b, diamond);
                }
                using (var p = new Pen(Color.FromArgb((int)(235 * fade), 255, 108, 194), 5f * fade))
                    g.DrawEllipse(p, cx - r, cy - r, r * 2f, r * 2f);
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Phantom Blink VFX Sheet.png"), frames);
    }

    private static void GenerateSniperRailVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(384, 160, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float fade = 1f - t * 0.82f;
                float cy = 80f;
                float beamH = 26f * (1f - t * 0.68f);
                DrawSoftGlow(g, 192f, cy, 185f, 44f * fade, Color.FromArgb((int)(195 * fade), 255, 92, 128), Color.Transparent);
                using (var b = new SolidBrush(Color.FromArgb((int)(215 * fade), 255, 84, 118)))
                    g.FillRectangle(b, 16f, cy - beamH * 0.5f, 352f, beamH);
                using (var b2 = new SolidBrush(Color.FromArgb((int)(248 * fade), 255, 245, 224)))
                    g.FillRectangle(b2, 16f, cy - beamH * 0.22f, 352f, beamH * 0.44f);
                // Muzzle shock ring
                float rx = 28f + t * 52f;
                using (var p = new Pen(Color.FromArgb((int)(235 * fade), 255, 232, 174), 4f * fade))
                    g.DrawEllipse(p, 48f - rx * 0.35f, cy - rx * 0.85f, rx * 0.7f, rx * 1.7f);
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Sniper Rail VFX Sheet.png"), frames);
    }

    // ==================== REGULAR MOB SKILL VFX SHEETS ====================

    private static void GenerateMobLeapImpactVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float cx = 128f, cy = 128f;
                float fade = 1f - t * 0.86f;
                float r = 18f + t * 92f;
                DrawSoftGlow(g, cx, cy, r * 1.15f, r * 0.9f, Color.FromArgb((int)(195 * fade), 255, 134, 58), Color.Transparent);
                using (var p = new Pen(Color.FromArgb((int)(240 * fade), 255, 198, 112), 8f * (1f - t * 0.6f)))
                    g.DrawEllipse(p, cx - r, cy - r * 0.72f, r * 2f, r * 1.44f);
                for (int k = 0; k < 8; k++)
                {
                    float ang = k * (float)(Math.PI / 4.0) + 0.2f;
                    float px = cx + (float)Math.Cos(ang) * r * 0.86f;
                    float py = cy + (float)Math.Sin(ang) * r * 0.62f;
                    float puff = (10f + t * 14f) * fade;
                    using (var b = new SolidBrush(Color.FromArgb((int)(185 * fade), 235, 196, 152)))
                        g.FillEllipse(b, px - puff, py - puff, puff * 2f, puff * 2f);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Mob Leap Impact VFX Sheet.png"), frames);
    }

    private static void GenerateMobChargedArrowVfx(string outRoot)
    {
        var frames = new List<Bitmap>();
        for (int i = 0; i < 8; i++)
        {
            float t = i / 7f;
            var bmp = new Bitmap(256, 160, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                float fade = 1f - t * 0.85f;
                float cy = 80f;
                DrawSoftGlow(g, 118f + t * 44f, cy, 86f, 44f * fade, Color.FromArgb((int)(210 * fade), 255, 86, 68), Color.Transparent);
                float ringR = 14f + t * 48f;
                using (var p = new Pen(Color.FromArgb((int)(240 * fade), 255, 224, 138), 5f * fade))
                    g.DrawEllipse(p, 76f - ringR * 0.35f, cy - ringR, ringR * 0.7f, ringR * 2f);
                using (var p2 = new Pen(Color.FromArgb((int)(245 * fade), 255, 246, 214), 6f * fade))
                    g.DrawLine(p2, 56f, cy, 176f + t * 64f, cy);
                using (var p3 = new Pen(Color.FromArgb((int)(210 * fade), 255, 92, 78), 3f * fade))
                {
                    g.DrawLine(p3, 72f, cy - 16f, 168f + t * 52f, cy - 6f);
                    g.DrawLine(p3, 72f, cy + 16f, 168f + t * 52f, cy + 6f);
                }
            }
            frames.Add(bmp);
        }
        SaveStrip(Path.Combine(outRoot, "Mob Charged Arrow VFX Sheet.png"), frames);
    }

    // ==================== HELPERS ====================

    private static void SaveStrip(string path, List<Bitmap> frames)
    {
        int fw = frames[0].Width;
        int fh = frames[0].Height;
        using (var sheet = new Bitmap(fw * frames.Count, fh, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(sheet))
        {
            g.Clear(Color.Transparent);
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            for (int i = 0; i < frames.Count; i++)
            {
                g.DrawImage(frames[i], i * fw, 0, fw, fh);
            }
            sheet.Save(path, ImageFormat.Png);
        }
        foreach (var f in frames) f.Dispose();
    }

    private static void DrawSoftGlow(Graphics g, float cx, float cy, float rx, float ry, Color centerColor, Color edgeColor)
    {
        if (rx < 1f || ry < 1f || centerColor.A <= 1) return;
        using (var path = new GraphicsPath())
        {
            path.AddEllipse(cx - rx, cy - ry, rx * 2f, ry * 2f);
            using (var pgb = new PathGradientBrush(path))
            {
                pgb.CenterColor = centerColor;
                pgb.SurroundColors = new Color[] { edgeColor };
                g.FillPath(pgb, path);
            }
        }
    }

    private static void DrawEnergyOrb(Graphics g, float cx, float cy, float r, Color outer, Color core)
    {
        DrawSoftGlow(g, cx, cy, r * 2.2f, r * 2.2f, Color.FromArgb(185, outer), Color.Transparent);
        using (var b = new SolidBrush(Color.FromArgb(240, core)))
            g.FillEllipse(b, cx - r * 0.55f, cy - r * 0.55f, r * 1.1f, r * 1.1f);
    }

    private static void DrawCrescentArc(Graphics g, float cx, float cy, float radius, float startAngle, float sweepAngle, float thickness, Color outerColor, Color innerColor)
    {
        if (thickness < 1f || radius < 4f) return;
        using (var outerPen = new Pen(outerColor, thickness) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            g.DrawArc(outerPen, cx - radius, cy - radius, radius * 2f, radius * 2f, startAngle, sweepAngle);
        using (var innerPen = new Pen(innerColor, Math.Max(1.5f, thickness * 0.42f)) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            g.DrawArc(innerPen, cx - radius, cy - radius, radius * 2f, radius * 2f, startAngle + 8f, Math.Max(8f, sweepAngle - 16f));
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[MiniBossAndMobSkillAssetGenerator]::GenerateAll($miniBossRoot, $miniBossVfxRoot, $mobVfxRoot)
