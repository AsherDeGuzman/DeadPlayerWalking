$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$srcKnightPath = Join-Path $projectRoot "ASSETS\BOSS ASSETS\Asset 24 — Floor 5 boss animations.png"
$outRoot = Join-Path $projectRoot "ASSETS\ORDINARY ENEMY ASSETS\Floor 10 Unique Mobs"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class Floor10UniqueMobGenerator
{
    private const int Cell = 224;

    public static void GenerateAll(string srcPath, string outRoot)
    {
        string templarRoot = Path.Combine(outRoot, "Abyssal Templar");
        string reaperRoot = Path.Combine(outRoot, "Soul Reaper");
        Directory.CreateDirectory(templarRoot);
        Directory.CreateDirectory(reaperRoot);

        using (var src = new Bitmap(srcPath))
        {
            GenerateAbyssalTemplar(src, templarRoot);
            GenerateSoulReaper(src, reaperRoot);
        }

        Console.WriteLine("FLOOR10_UNIQUE_MOBS_GENERATED_OK");
    }

    // ==================== UNIQUE MOB 1: ABYSSAL TEMPLAR (Molten Gold & Obsidian Greatsword Elite) ====================
    private static void GenerateAbyssalTemplar(Bitmap src, string root)
    {
        int[,] idleBoxes = {
            {34,12,210,208}, {222,12,400,208}, {414,12,592,208},
            {602,12,776,208}, {776,12,952,208}, {956,12,1134,208}
        };
        int[,] walkBoxes = {
            {24,224,204,410}, {214,224,394,410}, {392,224,572,410}, {574,224,756,410},
            {756,224,936,410}, {938,224,1118,410}, {1120,224,1300,410}, {1300,224,1492,410}
        };
        int[,] atkBoxes = {
            {52,412,270,600}, {310,412,550,600}, {566,412,840,600},
            {842,412,1062,600}, {1082,412,1274,600}, {1292,412,1504,600}
        };
        int[,] hurtBoxes = {
            {286,782,424,904}, {462,782,600,904}, {634,782,768,904}, {462,782,600,904}
        };
        int[,] deathBoxes = {
            {216,906,368,1012}, {396,906,548,1012}, {584,906,790,1012},
            {832,906,1054,1012}, {1118,906,1338,1012}, {1118,906,1338,1012}
        };

        SavePack(root, "idle", "Abyssal Templar — Idle Sheet.png", BuildMobAnim(src, idleBoxes, "templar", "idle"));
        SavePack(root, "walk", "Abyssal Templar — Walk Sheet.png", BuildMobAnim(src, walkBoxes, "templar", "walk"));
        SavePack(root, "attack", "Abyssal Templar — Attack Sheet.png", BuildMobAnim(src, atkBoxes, "templar", "attack"));
        SavePack(root, "hurt", "Abyssal Templar — Hurt Sheet.png", BuildMobAnim(src, hurtBoxes, "templar", "hurt"));
        SavePack(root, "death", "Abyssal Templar — Death Sheet.png", BuildMobAnim(src, deathBoxes, "templar", "death"));
    }

    // ==================== UNIQUE MOB 2: SOUL REAPER (Spectral Cyan-Violet Floating Harbinger) ====================
    private static void GenerateSoulReaper(Bitmap src, string root)
    {
        int[,] idleBoxes = {
            {34,12,210,208}, {222,12,400,208}, {414,12,592,208},
            {602,12,776,208}, {776,12,952,208}, {1146,12,1334,208}
        };
        int[,] walkBoxes = {
            {24,224,204,410}, {214,224,394,410}, {392,224,572,410}, {574,224,756,410},
            {756,224,936,410}, {938,224,1118,410}, {1120,224,1300,410}, {1300,224,1492,410}
        };
        // Row 3: dedicated dark-orb conjuring & soul-beam spellcast sequence!
        int[,] castBoxes = {
            {78,612,228,778}, {278,612,436,778}, {454,612,626,778},
            {672,612,882,778}, {896,612,1184,778}, {1276,612,1434,778}
        };
        int[,] hurtBoxes = {
            {286,782,424,904}, {462,782,600,904}, {634,782,768,904}, {462,782,600,904}
        };
        int[,] deathBoxes = {
            {216,906,368,1012}, {396,906,548,1012}, {584,906,790,1012},
            {832,906,1054,1012}, {1118,906,1338,1012}, {1118,906,1338,1012}
        };

        SavePack(root, "idle", "Soul Reaper — Idle Sheet.png", BuildMobAnim(src, idleBoxes, "reaper", "idle"));
        SavePack(root, "walk", "Soul Reaper — Walk Sheet.png", BuildMobAnim(src, walkBoxes, "reaper", "walk"));
        SavePack(root, "attack", "Soul Reaper — Attack Sheet.png", BuildMobAnim(src, castBoxes, "reaper", "attack"));
        SavePack(root, "hurt", "Soul Reaper — Hurt Sheet.png", BuildMobAnim(src, hurtBoxes, "reaper", "hurt"));
        SavePack(root, "death", "Soul Reaper — Death Sheet.png", BuildMobAnim(src, deathBoxes, "reaper", "death"));
    }

    private static List<Bitmap> BuildMobAnim(Bitmap src, int[,] boxes, string mobKind, string anim)
    {
        int count = boxes.GetLength(0);
        var frames = new List<Bitmap>();
        for (int i = 0; i < count; i++)
        {
            int x0 = boxes[i, 0], y0 = boxes[i, 1], x1 = boxes[i, 2], y1 = boxes[i, 3];
            int w = Math.Max(1, x1 - x0 + 1), h = Math.Max(1, y1 - y0 + 1);
            var transformed = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            int minX = w, minY = h, maxX = -1, maxY = -1;

            for (int y = 0; y < h; y++)
            {
                for (int x = 0; x < w; x++)
                {
                    int px = Math.Min(src.Width - 1, Math.Max(0, x0 + x));
                    int py = Math.Min(src.Height - 1, Math.Max(0, y0 + y));
                    Color c = src.GetPixel(px, py);
                    if (c.A < 22) continue;

                    bool isEnergyRed = (c.R > c.G + 28 && c.R > c.B + 18);
                    float lum = (c.R * 0.299f + c.G * 0.587f + c.B * 0.114f) / 255f;
                    int nr, ng, nb, na = c.A;

                    if (mobKind == "templar")
                    {
                        // Molten Gold / Solar Ember & Blackened Bronze Templar Palette
                        if (isEnergyRed)
                        {
                            nr = Math.Min(255, (int)(c.R * 1.06f + 18));
                            ng = Math.Min(255, (int)(c.R * 0.68f + c.G * 0.45f));
                            nb = Math.Min(255, (int)(c.B * 0.35f + 14));
                        }
                        else
                        {
                            nr = Math.Min(255, (int)(c.R * 1.04f + 16 * lum));
                            ng = Math.Min(255, (int)(c.G * 0.92f + 10 * lum));
                            nb = Math.Max(0, (int)(c.B * 0.72f));
                        }
                    }
                    else
                    {
                        // Spectral Soul Reaper: Ethereal Cyan-Blue + Deep Violet Wraith Shroud
                        if (isEnergyRed)
                        {
                            nr = Math.Min(255, (int)(c.B * 0.65f + 56 * lum));
                            ng = Math.Min(255, (int)(c.R * 0.88f + 26));
                            nb = Math.Min(255, (int)(c.R * 1.08f + 40));
                        }
                        else
                        {
                            nr = Math.Min(255, (int)(c.R * 0.68f + 22 * lum));
                            ng = Math.Min(255, (int)(c.G * 0.78f + 28 * lum));
                            nb = Math.Min(255, (int)(c.B * 1.18f + 54 * lum));
                        }
                        // Ghostly floating mist fade on lower 20% of legs for Soul Reaper (except death)
                        if (anim != "death" && y > h * 0.80f)
                        {
                            float fade = 1f - ((y - h * 0.80f) / (h * 0.22f));
                            na = Math.Max(0, (int)(na * Math.Max(0.12f, fade)));
                        }
                    }

                    if (anim == "death" && i == count - 1) na = (int)(na * 0.52f);
                    if (na < 18) continue;
                    transformed.SetPixel(x, y, Color.FromArgb(na, nr, ng, nb));
                    if (x < minX) minX = x; if (y < minY) minY = y;
                    if (x > maxX) maxX = x; if (y > maxY) maxY = y;
                }
            }
            if (maxX < minX) { minX = 0; minY = 0; maxX = w - 1; maxY = h - 1; }
            int tw = maxX - minX + 1, th = maxY - minY + 1;

            var cell = new Bitmap(Cell, Cell, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(cell))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.AntiAlias;

                double phase = (i / (double)count) * Math.PI * 2.0;
                float hoverY = (mobKind == "reaper" && anim != "death") ? (-12f + (float)Math.Sin(phase) * 5.5f) : 0f;
                float scale = (anim == "hurt" || anim == "death") ? 1.15f : 1.02f;
                float dw = tw * scale, dh = th * scale;
                if (dw > Cell - 14) { float s = (Cell - 14) / dw; dw *= s; dh *= s; }
                if (dh > Cell - 16) { float s = (Cell - 16) / dh; dw *= s; dh *= s; }

                float footY = 206f + hoverY;
                float destX = (Cell - dw) * 0.5f;
                float destY = footY - dh;

                // Ground shadow & aura halo
                if (mobKind == "templar")
                {
                    DrawSoftGlow(g, Cell * 0.5f, 206f, 52f, 15f, Color.FromArgb(145, 22, 10, 4), Color.Transparent);
                    DrawSoftGlow(g, Cell * 0.5f, destY + dh * 0.45f, 64f, 70f, Color.FromArgb(95, 255, 148, 36), Color.Transparent);
                    // Burning solar-iron crown halo behind helm
                    if (anim != "death")
                    {
                        float hx = Cell * 0.5f, hy = destY + 26f;
                        using (var hp = new Pen(Color.FromArgb(175, 255, 186, 74), 2.4f))
                            g.DrawArc(hp, hx - 26f, hy - 22f, 52f, 44f, 195, 150);
                    }
                }
                else
                {
                    DrawSoftGlow(g, Cell * 0.5f, 206f, 48f, 13f, Color.FromArgb(135, 36, 18, 72), Color.Transparent);
                    DrawSoftGlow(g, Cell * 0.5f, destY + dh * 0.48f, 68f, 72f, Color.FromArgb(105, 88, 198, 255), Color.Transparent);
                    // Back orbiting spectral soul orb
                    if (anim != "death" && Math.Sin(phase) < 0)
                    {
                        float ox = Cell * 0.5f + (float)Math.Cos(phase) * 58f;
                        float oy = destY + dh * 0.42f + (float)Math.Sin(phase) * 18f;
                        DrawOrb(g, ox, oy, 7f, Color.FromArgb(210, 114, 228, 255));
                    }
                }

                // Draw crisp pixel-art sprite
                g.InterpolationMode = InterpolationMode.NearestNeighbor;
                g.PixelOffsetMode = PixelOffsetMode.Half;
                g.DrawImage(transformed, new RectangleF(destX, destY, dw, dh), new RectangleF(minX, minY, tw, th), GraphicsUnit.Pixel);

                g.SmoothingMode = SmoothingMode.AntiAlias;
                if (mobKind == "reaper" && anim != "death" && Math.Sin(phase) >= 0)
                {
                    float ox = Cell * 0.5f + (float)Math.Cos(phase) * 58f;
                    float oy = destY + dh * 0.42f + (float)Math.Sin(phase) * 18f;
                    DrawOrb(g, ox, oy, 7.5f, Color.FromArgb(225, 114, 228, 255));
                }

                // Attack energy enhancement
                if (anim == "attack" && i >= 2 && i <= 4)
                {
                    if (mobKind == "templar")
                        DrawSoftGlow(g, destX + dw * 0.72f, destY + dh * 0.48f, 48f, 48f, Color.FromArgb(175, 255, 194, 72), Color.Transparent);
                    else
                        DrawOrb(g, destX + dw * 0.78f, destY + dh * 0.48f, 16f, Color.FromArgb(230, 128, 232, 255));
                }

                // Ambient floating sparks
                var rng = new Random((mobKind == "templar" ? 8100 : 9100) + i * 23);
                for (int s = 0; s < 10; s++)
                {
                    float sx = destX + (float)rng.NextDouble() * dw;
                    float sy = destY + (float)rng.NextDouble() * dh;
                    float r = 1.4f + (float)rng.NextDouble() * 2.4f;
                    Color sc = mobKind == "templar"
                        ? Color.FromArgb(205, 255, 168 + rng.Next(75), 62)
                        : Color.FromArgb(205, 124 + rng.Next(95), 218 + rng.Next(35), 255);
                    using (var b = new SolidBrush(sc)) g.FillEllipse(b, sx - r, sy - r, r * 2f, r * 2f);
                }
            }
            transformed.Dispose();
            frames.Add(cell);
        }
        return frames;
    }

    private static void DrawOrb(Graphics g, float x, float y, float r, Color col)
    {
        DrawSoftGlow(g, x, y, r * 2.2f, r * 2.2f, col, Color.Transparent);
        using (var b = new SolidBrush(Color.FromArgb(245, 234, 252, 255)))
            g.FillEllipse(b, x - r * 0.55f, y - r * 0.55f, r * 1.1f, r * 1.1f);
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
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies @("System.Drawing.dll")
[Floor10UniqueMobGenerator]::GenerateAll($srcKnightPath, $outRoot)
