param(
    [string]$EasySource = "C:\Users\LOQ\.gemini\antigravity\brain\fe30904a-bc45-436f-8f92-e6ed90993781\easy_difficulty_emblem_1796180739270.jpg",
    [string]$MediumSource = "C:\Users\LOQ\.gemini\antigravity\brain\fe30904a-bc45-436f-8f92-e6ed90993781\medium_difficulty_emblem_1796180742723.jpg",
    [string]$HardSource = "C:\Users\LOQ\.gemini\antigravity\brain\fe30904a-bc45-436f-8f92-e6ed90993781\hard_difficulty_crest_1796180741441.jpg",
    [string]$BannerSource = "C:\Users\LOQ\.gemini\antigravity\brain\fe30904a-bc45-436f-8f92-e6ed90993781\ascension_victory_banner_1796180750444.jpg"
)

Add-Type -AssemblyName System.Drawing

$csharp = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class DifficultyAssetBuilder
{
    private static Graphics CreateHQ(Bitmap bmp)
    {
        Graphics g = Graphics.FromImage(bmp);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.CompositingQuality = CompositingQuality.HighQuality;
        return g;
    }

    private static void DrawRadialGlow(Graphics g, float cx, float cy, float rx, float ry, Color center)
    {
        using (GraphicsPath gp = new GraphicsPath())
        {
            gp.AddEllipse(cx - rx, cy - ry, rx * 2f, ry * 2f);
            using (PathGradientBrush pgb = new PathGradientBrush(gp))
            {
                pgb.CenterColor = center;
                pgb.SurroundColors = new Color[] { Color.FromArgb(0, center.R, center.G, center.B) };
                g.FillPath(pgb, gp);
            }
        }
    }

    // Flood-fill remove exterior pure-black backdrop with soft edge feathering
    public static Bitmap ExtractTransparentCrest(string srcPath, int targetSize, int blackThreshold)
    {
        using (Bitmap raw = new Bitmap(srcPath))
        {
            int w = raw.Width;
            int h = raw.Height;
            bool[,] visited = new bool[w, h];
            bool[,] bg = new bool[w, h];
            Queue<Point> q = new Queue<Point>();

            // Seed all 4 borders
            for (int x = 0; x < w; x++)
            {
                q.Enqueue(new Point(x, 0));
                q.Enqueue(new Point(x, h - 1));
            }
            for (int y = 0; y < h; y++)
            {
                q.Enqueue(new Point(0, y));
                q.Enqueue(new Point(w - 1, y));
            }

            int[] dx = { 1, -1, 0, 0 };
            int[] dy = { 0, 0, 1, -1 };

            while (q.Count > 0)
            {
                Point p = q.Dequeue();
                int x = p.X, y = p.Y;
                if (x < 0 || x >= w || y < 0 || y >= h || visited[x, y]) continue;
                visited[x, y] = true;
                Color c = raw.GetPixel(x, y);
                int maxC = Math.Max(c.R, Math.Max(c.G, c.B));
                if (maxC <= blackThreshold)
                {
                    bg[x, y] = true;
                    for (int d = 0; d < 4; d++)
                    {
                        int nx = x + dx[d], ny = y + dy[d];
                        if (nx >= 0 && nx < w && ny >= 0 && ny < h && !visited[nx, ny])
                            q.Enqueue(new Point(nx, ny));
                    }
                }
            }

            // Compute tight bounding box of non-background pixels
            int minX = w, minY = h, maxX = 0, maxY = 0;
            Bitmap cut = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            for (int y = 0; y < h; y++)
            {
                for (int x = 0; x < w; x++)
                {
                    if (bg[x, y])
                    {
                        cut.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0));
                    }
                    else
                    {
                        Color c = raw.GetPixel(x, y);
                        // Soften immediate 1-2px fringe adjacent to background
                        int bgNeighbors = 0;
                        for (int oy = -1; oy <= 1; oy++)
                        {
                            for (int ox = -1; ox <= 1; ox++)
                            {
                                int nx = x + ox, ny = y + oy;
                                if (nx >= 0 && nx < w && ny >= 0 && ny < h && bg[nx, ny])
                                    bgNeighbors++;
                            }
                        }
                        int alpha = 255;
                        int lum = Math.Max(c.R, Math.Max(c.G, c.B));
                        if (bgNeighbors > 0 && lum < 52)
                        {
                            alpha = Math.Max(0, Math.Min(255, (lum - blackThreshold + 8) * 6));
                        }
                        cut.SetPixel(x, y, Color.FromArgb(alpha, c.R, c.G, c.B));
                        if (alpha > 20)
                        {
                            if (x < minX) minX = x;
                            if (x > maxX) maxX = x;
                            if (y < minY) minY = y;
                            if (y > maxY) maxY = y;
                        }
                    }
                }
            }

            int bw = Math.Max(1, maxX - minX + 1);
            int bh = Math.Max(1, maxY - minY + 1);
            int side = Math.Max(bw, bh);
            int pad = (int)(side * 0.06f);
            int box = side + pad * 2;

            Bitmap result = new Bitmap(targetSize, targetSize, PixelFormat.Format32bppArgb);
            using (Graphics g = CreateHQ(result))
            {
                g.Clear(Color.Transparent);
                float scale = (float)targetSize / (float)box;
                float drawW = bw * scale;
                float drawH = bh * scale;
                float drawX = (targetSize - drawW) * 0.5f;
                float drawY = (targetSize - drawH) * 0.5f;
                g.DrawImage(cut, new RectangleF(drawX, drawY, drawW, drawH), new RectangleF(minX, minY, bw, bh), GraphicsUnit.Pixel);
            }
            cut.Dispose();
            return result;
        }
    }

    public static void BuildCrest(string srcPath, string outPath, int size)
    {
        using (Bitmap bmp = ExtractTransparentCrest(srcPath, size, 16))
        {
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    // Craft INSANE crest in the same painted dark-gothic lineage:
    // Abyssal obsidian-amethyst dual-halo skull medallion with blazing void-violet & crimson-gold hellfire
    public static void BuildInsaneCrest(string hardSrcPath, string outPath, int size)
    {
        using (Bitmap baseHard = ExtractTransparentCrest(hardSrcPath, size, 16))
        using (Bitmap canvas = new Bitmap(size, size, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHQ(canvas))
        {
            g.Clear(Color.Transparent);
            float cx = size * 0.5f;
            float cy = size * 0.5f;

            // 1. Subtle deep abyssal violet-crimson aura
            DrawRadialGlow(g, cx, cy, size * 0.45f, size * 0.45f, Color.FromArgb(120, 172, 42, 248));
            DrawRadialGlow(g, cx, cy, size * 0.30f, size * 0.30f, Color.FromArgb(110, 255, 44, 148));

            // 2. Transform base painted gothic skull medallion into obsidian-amethyst & arcane magenta hellfire
            Bitmap transformed = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            for (int y = 0; y < size; y++)
            {
                for (int x = 0; x < size; x++)
                {
                    Color c = baseHard.GetPixel(x, y);
                    if (c.A == 0)
                    {
                        transformed.SetPixel(x, y, Color.Transparent);
                        continue;
                    }
                    int r = c.R, gr = c.G, b = c.B;
                    float redness = (r - Math.Max(gr, b)) / 255f;
                    int nr, ng, nb;
                    if (redness > 0.14f)
                    {
                        // Blazing arcane violet-magenta flames & eyes
                        nr = Math.Min(255, (int)(r * 0.96f + 24));
                        ng = Math.Min(255, (int)(gr * 0.46f + 14));
                        nb = Math.Min(255, (int)(r * 1.02f + 36));
                    }
                    else
                    {
                        float lum = (r * 0.30f + gr * 0.55f + b * 0.15f) / 255f;
                        float warmth = (r - b) / 255f;
                        if (warmth > 0.08f && lum < 0.72f)
                        {
                            // Warm bronze filigree -> deep gilded amethyst-obsidian trim
                            nr = Math.Min(255, (int)(r * 0.78f + 24));
                            ng = Math.Min(255, (int)(gr * 0.52f + 8));
                            nb = Math.Min(255, (int)(b * 0.72f + r * 0.58f + 22));
                        }
                        else
                        {
                            // Pale skull & steel -> cursed lunar-violet bone & darkened obsidian iron
                            nr = Math.Min(255, (int)(r * 0.90f + 12));
                            ng = Math.Min(255, (int)(gr * 0.80f + 4));
                            nb = Math.Min(255, (int)(b * 0.98f + 28));
                        }
                    }
                    transformed.SetPixel(x, y, Color.FromArgb(c.A, nr, ng, nb));
                }
            }

            // 3. Draw a rotated 45-degree darkened obsidian echo of the spiked rim behind for a 16-point abyssal star silhouette!
            using (Bitmap backRim = new Bitmap(size, size, PixelFormat.Format32bppArgb))
            {
                for (int y = 0; y < size; y++)
                {
                    for (int x = 0; x < size; x++)
                    {
                        Color c = transformed.GetPixel(x, y);
                        if (c.A == 0) continue;
                        float dx = x - cx;
                        float dy = y - cy;
                        float dist = (float)Math.Sqrt(dx * dx + dy * dy);
                        if (dist > size * 0.30f)
                        {
                            backRim.SetPixel(x, y, Color.FromArgb(
                                (int)(c.A * 0.92f),
                                Math.Min(255, (int)(c.R * 0.65f + 24)),
                                Math.Min(255, (int)(c.G * 0.42f + 8)),
                                Math.Min(255, (int)(c.B * 0.82f + 36))
                            ));
                        }
                    }
                }
                GraphicsState st = g.Save();
                g.TranslateTransform(cx, cy);
                g.RotateTransform(22.5f);
                g.ScaleTransform(0.98f, 0.98f);
                g.DrawImage(backRim, new RectangleF(-cx, -cy, size, size));
                g.Restore(st);
            }

            // 4. Composite main painted obsidian-amethyst skull medallion centered
            float medScale = 0.94f;
            float medSize = size * medScale;
            float medOff = (size - medSize) * 0.5f;
            g.DrawImage(transformed, new RectangleF(medOff, medOff, medSize, medSize));
            transformed.Dispose();

            // 5. Add subtle glowing arcane rune sparks around the eyes/horns for high-tier intensity
            float[,] sparks = {
                { 0.36f, 0.28f, 3.2f }, { 0.64f, 0.28f, 3.2f },
                { 0.26f, 0.46f, 2.5f }, { 0.74f, 0.46f, 2.5f },
                { 0.50f, 0.23f, 3.8f }, { 0.41f, 0.72f, 2.4f }, { 0.59f, 0.72f, 2.4f }
            };
            for (int i = 0; i < sparks.GetLength(0); i++)
            {
                float sx = sparks[i, 0] * size;
                float sy = sparks[i, 1] * size;
                float sr = sparks[i, 2];
                DrawRadialGlow(g, sx, sy, sr * 3.8f, sr * 3.8f, Color.FromArgb(180, 232, 88, 255));
                using (SolidBrush core = new SolidBrush(Color.FromArgb(240, 255, 224, 255)))
                {
                    g.FillEllipse(core, sx - sr * 0.55f, sy - sr * 0.55f, sr * 1.1f, sr * 1.1f);
                }
            }

            canvas.Save(outPath, ImageFormat.Png);
        }
    }

    // Crop & polish wide panoramic Ascension Banner (1120x280) with subtle gothic inner vignette
    public static void BuildAscensionBanner(string srcPath, string outPath, int outW, int outH)
    {
        using (Bitmap raw = new Bitmap(srcPath))
        using (Bitmap banner = new Bitmap(outW, outH, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHQ(banner))
        {
            g.Clear(Color.FromArgb(255, 12, 8, 16));
            // Crop a panoramic central-upper band capturing the archway, pillars, and light beam
            float targetAspect = (float)outW / (float)outH;
            int cropW = raw.Width;
            int cropH = (int)Math.Min(raw.Height, Math.Round(cropW / targetAspect));
            int cropY = (int)((raw.Height - cropH) * 0.36f);
            g.DrawImage(raw, new Rectangle(0, 0, outW, outH), new Rectangle(0, cropY, cropW, cropH), GraphicsUnit.Pixel);

            // Top/bottom dark gothic framing vignette for crisp UI text legibility
            using (LinearGradientBrush topGrad = new LinearGradientBrush(
                new Rectangle(0, 0, outW, outH / 3),
                Color.FromArgb(165, 10, 6, 16),
                Color.FromArgb(0, 10, 6, 16),
                90f))
            {
                g.FillRectangle(topGrad, 0, 0, outW, outH / 3);
            }
            using (LinearGradientBrush botGrad = new LinearGradientBrush(
                new Rectangle(0, outH - outH / 2, outW, outH / 2),
                Color.FromArgb(0, 10, 6, 16),
                Color.FromArgb(215, 10, 6, 16),
                90f))
            {
                g.FillRectangle(botGrad, 0, outH - outH / 2, outW, outH / 2);
            }
            using (Pen goldTrim = new Pen(Color.FromArgb(145, 224, 178, 104), 2f))
            {
                g.DrawRectangle(goldTrim, 1, 1, outW - 3, outH - 3);
            }

            banner.Save(outPath, ImageFormat.Png);
        }
    }

    // Generate crisp 128x128 Gothic Lock Seal (irreversible difficulty binding badge)
    public static void BuildLockSeal(string outPath)
    {
        using (Bitmap bmp = new Bitmap(128, 128, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHQ(bmp))
        {
            g.Clear(Color.Transparent);
            DrawRadialGlow(g, 64f, 64f, 56f, 56f, Color.FromArgb(115, 255, 72, 98));

            // Scalloped gothic iron wax-seal medallion
            PointF[] seal = new PointF[16];
            for (int i = 0; i < 16; i++)
            {
                double a = i * Math.PI / 8.0;
                float r = (i % 2 == 0) ? 50f : 43f;
                seal[i] = new PointF(64f + (float)Math.Cos(a) * r, 64f + (float)Math.Sin(a) * r);
            }
            using (LinearGradientBrush bg = new LinearGradientBrush(
                new RectangleF(14f, 14f, 100f, 100f),
                Color.FromArgb(255, 92, 28, 44),
                Color.FromArgb(255, 34, 14, 24),
                90f))
            {
                g.FillPolygon(bg, seal);
            }
            using (Pen rim = new Pen(Color.FromArgb(255, 232, 186, 134), 3f))
            {
                g.DrawPolygon(rim, seal);
            }

            // Inner dark iron ring
            using (SolidBrush innerBg = new SolidBrush(Color.FromArgb(255, 22, 12, 22)))
            {
                g.FillEllipse(innerBg, 28f, 28f, 72f, 72f);
            }
            using (Pen innerRim = new Pen(Color.FromArgb(220, 255, 92, 118), 2.5f))
            {
                g.DrawEllipse(innerRim, 28f, 28f, 72f, 72f);
            }

            // Padlock silhouette inside the seal
            using (Pen shackle = new Pen(Color.FromArgb(255, 228, 206, 198), 7f))
            {
                shackle.StartCap = LineCap.Round;
                shackle.EndCap = LineCap.Round;
                g.DrawArc(shackle, 48f, 38f, 32f, 34f, 180f, 180f);
            }
            PointF[] lockBody = new PointF[] {
                new PointF(42f, 58f), new PointF(86f, 58f),
                new PointF(89f, 64f), new PointF(86f, 88f),
                new PointF(80f, 92f), new PointF(48f, 92f),
                new PointF(42f, 88f), new PointF(39f, 64f),
            };
            using (LinearGradientBrush lb = new LinearGradientBrush(
                new RectangleF(39f, 58f, 50f, 35f),
                Color.FromArgb(255, 246, 204, 138),
                Color.FromArgb(255, 162, 108, 66),
                90f))
            {
                g.FillPolygon(lb, lockBody);
            }
            using (Pen lbEdge = new Pen(Color.FromArgb(255, 42, 20, 28), 2.2f))
            {
                g.DrawPolygon(lbEdge, lockBody);
            }
            // Keyhole
            using (SolidBrush kh = new SolidBrush(Color.FromArgb(255, 28, 12, 20)))
            {
                g.FillEllipse(kh, 59f, 67f, 10f, 10f);
                g.FillPolygon(kh, new PointF[] {
                    new PointF(61f, 74f), new PointF(67f, 74f),
                    new PointF(69f, 85f), new PointF(59f, 85f),
                });
            }

            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    // Generate crisp 128x128 Radiant Cleared Crown badge
    public static void BuildClearedCrown(string outPath)
    {
        using (Bitmap bmp = new Bitmap(128, 128, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHQ(bmp))
        {
            g.Clear(Color.Transparent);
            DrawRadialGlow(g, 64f, 66f, 56f, 52f, Color.FromArgb(145, 255, 206, 92));

            // Base dark shadow backing
            PointF[] crown = new PointF[] {
                new PointF(20f, 92f),
                new PointF(14f, 44f),
                new PointF(40f, 62f),
                new PointF(64f, 24f),
                new PointF(88f, 62f),
                new PointF(114f, 44f),
                new PointF(108f, 92f),
            };
            using (Pen shadow = new Pen(Color.FromArgb(220, 26, 12, 18), 10f))
            {
                shadow.LineJoin = LineJoin.Round;
                g.DrawPolygon(shadow, crown);
            }
            using (LinearGradientBrush gold = new LinearGradientBrush(
                new RectangleF(14f, 24f, 100f, 72f),
                Color.FromArgb(255, 255, 242, 174),
                Color.FromArgb(255, 204, 128, 36),
                90f))
            {
                g.FillPolygon(gold, crown);
            }
            using (Pen edge = new Pen(Color.FromArgb(255, 255, 246, 212), 2.5f))
            {
                edge.LineJoin = LineJoin.Round;
                g.DrawPolygon(edge, crown);
            }

            // Crown base band
            using (LinearGradientBrush band = new LinearGradientBrush(
                new RectangleF(18f, 84f, 92f, 18f),
                Color.FromArgb(255, 148, 36, 56),
                Color.FromArgb(255, 72, 16, 30),
                90f))
            {
                g.FillRectangle(band, 20f, 84f, 88f, 16f);
            }
            using (Pen bandRim = new Pen(Color.FromArgb(255, 255, 224, 144), 2.5f))
            {
                g.DrawRectangle(bandRim, 20f, 84f, 88f, 16f);
            }

            // Center ruby diamond + side sapphires
            PointF[] ruby = new PointF[] {
                new PointF(64f, 54f), new PointF(74f, 68f),
                new PointF(64f, 80f), new PointF(54f, 68f),
            };
            using (LinearGradientBrush rb = new LinearGradientBrush(
                new RectangleF(54f, 54f, 20f, 26f),
                Color.FromArgb(255, 255, 134, 152),
                Color.FromArgb(255, 176, 18, 48),
                90f))
            {
                g.FillPolygon(rb, ruby);
            }
            using (Pen re = new Pen(Color.FromArgb(255, 255, 236, 184), 2f))
            {
                g.DrawPolygon(re, ruby);
            }

            // Tip pearls
            float[,] tips = { { 14f, 44f }, { 64f, 24f }, { 114f, 44f } };
            using (SolidBrush pearl = new SolidBrush(Color.FromArgb(255, 255, 246, 214)))
            using (Pen pearlRim = new Pen(Color.FromArgb(255, 198, 128, 38), 2f))
            {
                for (int i = 0; i < 3; i++)
                {
                    float r = (i == 1) ? 7.5f : 5.5f;
                    g.FillEllipse(pearl, tips[i, 0] - r, tips[i, 1] - r, r * 2f, r * 2f);
                    g.DrawEllipse(pearlRim, tips[i, 0] - r, tips[i, 1] - r, r * 2f, r * 2f);
                }
            }

            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing

$outDir = Join-Path $PSScriptRoot "..\ASSETS\UI ASSETS\Difficulty"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

[DifficultyAssetBuilder]::BuildCrest($EasySource, (Join-Path $outDir "Difficulty — Easy.png"), 256)
[DifficultyAssetBuilder]::BuildCrest($MediumSource, (Join-Path $outDir "Difficulty — Medium.png"), 256)
[DifficultyAssetBuilder]::BuildCrest($HardSource, (Join-Path $outDir "Difficulty — Hard.png"), 256)
[DifficultyAssetBuilder]::BuildInsaneCrest($HardSource, (Join-Path $outDir "Difficulty — Insane.png"), 256)
[DifficultyAssetBuilder]::BuildAscensionBanner($BannerSource, (Join-Path $outDir "Banner — Difficulty Ascension.png"), 1120, 280)
[DifficultyAssetBuilder]::BuildLockSeal((Join-Path $outDir "Difficulty — Lock Seal.png"))
[DifficultyAssetBuilder]::BuildClearedCrown((Join-Path $outDir "Difficulty — Cleared Crown.png"))

Write-Host "Generated 7 difficulty assets in $outDir"
Get-ChildItem -Path $outDir -Filter "*.png" | Select-Object Name, Length
