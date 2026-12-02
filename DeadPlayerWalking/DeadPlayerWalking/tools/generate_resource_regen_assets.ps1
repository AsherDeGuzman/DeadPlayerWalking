param(
    [string]$SourceSheet = "C:\Users\Mark\.gemini\antigravity\brain\aeeb8fb7-93a8-44bd-a443-0d81a6c5f3d8\resource_regen_icons_sheet_1796188049743.jpg",
    [string]$OutDir = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\UI ASSETS\Upgrades"
)

$ErrorActionPreference = "Stop"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class ResourceRegenAssetSlicer
{
    public static void ProcessSheet(string sourcePath, string outDir)
    {
        Directory.CreateDirectory(outDir);
        using (var src = new Bitmap(sourcePath))
        {
            int halfW = src.Width / 2;
            int halfH = src.Height / 2;
            var quads = new[]
            {
                new { Name = "Upgrade Icon — Mana Regen.png", X = 0, Y = 0, W = halfW, H = halfH },
                new { Name = "Upgrade Icon — Stamina Regen.png", X = halfW, Y = 0, W = src.Width - halfW, H = halfH },
                new { Name = "Upgrade Icon — Ammo Energy Regen.png", X = 0, Y = halfH, W = halfW, H = src.Height - halfH },
                new { Name = "Upgrade Icon — Vigor Regen.png", X = halfW, Y = halfH, W = src.Width - halfW, H = src.Height - halfH },
            };

            var icons = new List<Bitmap>();
            foreach (var q in quads)
            {
                var icon = ExtractIconWithFloodFillTransparency(src, q.X, q.Y, q.W, q.H, 512);
                icon.Save(Path.Combine(outDir, q.Name), ImageFormat.Png);
                icons.Add(icon);
            }

            // Universal fallback icon (arcane crystal)
            icons[0].Save(Path.Combine(outDir, "Upgrade Icon — Resource Regen.png"), ImageFormat.Png);

            // Combined 2x2 transparent 1024x1024 atlas sheet
            using (var sheet = new Bitmap(1024, 1024, PixelFormat.Format32bppArgb))
            using (var g = Graphics.FromImage(sheet))
            {
                g.Clear(Color.Transparent);
                g.CompositingQuality = CompositingQuality.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(icons[0], 0, 0, 512, 512);
                g.DrawImage(icons[1], 512, 0, 512, 512);
                g.DrawImage(icons[2], 0, 512, 512, 512);
                g.DrawImage(icons[3], 512, 512, 512, 512);
                sheet.Save(Path.Combine(outDir, "Resource Regen Upgrade Sheet.png"), ImageFormat.Png);
            }

            foreach (var bmp in icons) bmp.Dispose();
        }
        Console.WriteLine("RESOURCE_REGEN_ASSETS_OK");
    }

    private static Bitmap ExtractIconWithFloodFillTransparency(Bitmap src, int ox, int oy, int w, int h, int targetSize)
    {
        var cell = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(cell))
        {
            g.DrawImage(src, new Rectangle(0, 0, w, h), new Rectangle(ox, oy, w, h), GraphicsUnit.Pixel);
        }

        var visited = new bool[w, h];
        var isBg = new bool[w, h];
        var queue = new Queue<Point>();

        Func<Color, bool> isNearWhite = c =>
        {
            int minC = Math.Min(c.R, Math.Min(c.G, c.B));
            int maxC = Math.Max(c.R, Math.Max(c.G, c.B));
            return minC >= 225 && (maxC - minC) <= 28;
        };

        for (int x = 0; x < w; x++)
        {
            if (isNearWhite(cell.GetPixel(x, 0))) { visited[x, 0] = true; queue.Enqueue(new Point(x, 0)); }
            if (isNearWhite(cell.GetPixel(x, h - 1))) { visited[x, h - 1] = true; queue.Enqueue(new Point(x, h - 1)); }
        }
        for (int y = 0; y < h; y++)
        {
            if (!visited[0, y] && isNearWhite(cell.GetPixel(0, y))) { visited[0, y] = true; queue.Enqueue(new Point(0, y)); }
            if (!visited[w - 1, y] && isNearWhite(cell.GetPixel(w - 1, y))) { visited[w - 1, y] = true; queue.Enqueue(new Point(w - 1, y)); }
        }

        int[] dx = { -1, 1, 0, 0 };
        int[] dy = { 0, 0, -1, 1 };
        while (queue.Count > 0)
        {
            var p = queue.Dequeue();
            isBg[p.X, p.Y] = true;
            for (int d = 0; d < 4; d++)
            {
                int nx = p.X + dx[d], ny = p.Y + dy[d];
                if (nx >= 0 && nx < w && ny >= 0 && ny < h && !visited[nx, ny])
                {
                    visited[nx, ny] = true;
                    if (isNearWhite(cell.GetPixel(nx, ny)))
                    {
                        queue.Enqueue(new Point(nx, ny));
                    }
                }
            }
        }

        // Apply transparency and soft edge feathering on 1px boundary next to bg
        int minX = w, minY = h, maxX = 0, maxY = 0;
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                if (isBg[x, y])
                {
                    cell.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0));
                }
                else
                {
                    Color c = cell.GetPixel(x, y);
                    bool touchesBg = false;
                    for (int d = 0; d < 4; d++)
                    {
                        int nx = x + dx[d], ny = y + dy[d];
                        if (nx >= 0 && nx < w && ny >= 0 && ny < h && isBg[nx, ny])
                        {
                            touchesBg = true;
                            break;
                        }
                    }
                    if (touchesBg)
                    {
                        int lum = (c.R + c.G + c.B) / 3;
                        if (lum > 180)
                        {
                            int alpha = Math.Max(0, Math.Min(255, (255 - lum) * 3));
                            cell.SetPixel(x, y, Color.FromArgb(alpha, c.R, c.G, c.B));
                            if (alpha < 20) continue;
                        }
                    }
                    if (x < minX) minX = x;
                    if (y < minY) minY = y;
                    if (x > maxX) maxX = x;
                    if (y > maxY) maxY = y;
                }
            }
        }

        var result = new Bitmap(targetSize, targetSize, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(result))
        {
            g.Clear(Color.Transparent);
            g.CompositingQuality = CompositingQuality.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;

            int cropW = Math.Max(1, maxX - minX + 1);
            int cropH = Math.Max(1, maxY - minY + 1);
            int pad = 18;
            float avail = targetSize - pad * 2;
            float scale = Math.Min(avail / cropW, avail / cropH);
            float drawW = cropW * scale;
            float drawH = cropH * scale;
            float drawX = (targetSize - drawW) * 0.5f;
            float drawY = (targetSize - drawH) * 0.5f;

            g.DrawImage(cell, new RectangleF(drawX, drawY, drawW, drawH), new RectangleF(minX, minY, cropW, cropH), GraphicsUnit.Pixel);
        }
        cell.Dispose();
        return result;
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies @("System.Drawing.dll")
[ResourceRegenAssetSlicer]::ProcessSheet($SourceSheet, $OutDir)
