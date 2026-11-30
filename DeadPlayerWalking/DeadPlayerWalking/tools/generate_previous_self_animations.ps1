$ErrorActionPreference = "Stop"

$projectRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking"
$masterSheetPath = Join-Path $projectRoot "ASSETS\PLAYER ASSETS\MASTER LIST PLAYER SPRITES .png"
$outRoot = Join-Path $projectRoot "ASSETS\ORDINARY ENEMY ASSETS\Previous Self"

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class PreviousSelfAnimator
{
    private const int CellSz = 128;

    public static void GenerateAll(string masterSheetPath, string outRoot)
    {
        Directory.CreateDirectory(outRoot);
        using (var src = new Bitmap(masterSheetPath))
        {
            string[] dirs = { "Down", "Left", "Right", "Up" };

            // WALK / MOVE (8 frames x 4 directions)
            int[] walkRows = { 62, 148, 232, 318 };
            for (int d = 0; d < 4; d++)
            {
                var frames = new List<Bitmap>();
                for (int f = 0; f < 8; f++)
                    frames.Add(BuildCorruptedFrame(src, 484 + f * 60, walkRows[d], 60, 82, d, f, 8, false));
                SavePack(outRoot, "move_" + dirs[d].ToLower(), "Previous Self — Move " + dirs[d] + " Sheet.png", frames);
            }

            // IDLE (4 frames x 4 directions)
            int[] idleRows = { 64, 148, 232, 318 };
            for (int d = 0; d < 4; d++)
            {
                var frames = new List<Bitmap>();
                for (int f = 0; f < 4; f++)
                    frames.Add(BuildCorruptedFrame(src, 94 + f * 62, idleRows[d], 62, 80, d, f, 4, false));
                SavePack(outRoot, "idle_" + dirs[d].ToLower(), "Previous Self — Idle " + dirs[d] + " Sheet.png", frames);
            }

            // ATTACK (6 frames x 4 directions)
            int[] atkRows = { 70, 154, 241, 323 };
            int[,] atkSpans = { {1060,1126}, {1130,1198}, {1200,1270}, {1272,1349}, {1350,1414}, {1415,1493} };
            for (int d = 0; d < 4; d++)
            {
                var frames = new List<Bitmap>();
                for (int f = 0; f < 6; f++)
                    frames.Add(BuildCorruptedFrame(src, atkSpans[f, 0], atkRows[d], atkSpans[f, 1] - atkSpans[f, 0], 74, d, f, 6, true));
                SavePack(outRoot, "attack_" + dirs[d].ToLower(), "Previous Self — Attack " + dirs[d] + " Sheet.png", frames);
            }
        }
        Console.WriteLine("PREVIOUS_SELF_4DIR_ANIMATIONS_GENERATED_OK");
    }

    private static Bitmap BuildCorruptedFrame(Bitmap src, int sx, int sy, int sw, int sh, int dirIdx, int frameIdx, int frameCount, bool isAttack)
    {
        // Extract and strip near-white matte background while applying obsidian-violet + crimson-rift corruption
        var sprite = new Bitmap(sw, sh, PixelFormat.Format32bppArgb);
        int minX = sw, minY = sh, maxX = -1, maxY = -1;
        for (int y = 0; y < sh; y++)
        {
            for (int x = 0; x < sw; x++)
            {
                int px = Math.Min(src.Width - 1, Math.Max(0, sx + x));
                int py = Math.Min(src.Height - 1, Math.Max(0, sy + y));
                Color c = src.GetPixel(px, py);
                if (c.A < 20) continue;
                // Strip white matte pixels from master sheet
                if (c.R > 236 && c.G > 236 && c.B > 236) continue;
                if (c.R > 218 && c.G > 218 && c.B > 218 && Math.Abs(c.R - c.G) < 8 && Math.Abs(c.G - c.B) < 8)
                {
                    int edgeA = Math.Max(0, (242 - c.R) * 8);
                    if (edgeA < 25) continue;
                    c = Color.FromArgb(edgeA, c.R, c.G, c.B);
                }

                // Shift armor/cloak to Previous Self corrupted palette: deep shadow slate-indigo + glowing crimson veins
                float lum = (c.R * 0.299f + c.G * 0.587f + c.B * 0.114f) / 255f;
                bool isRedCloak = (c.R > c.G + 18 && c.R > c.B + 12);
                int nr, ng, nb;
                if (isRedCloak)
                {
                    nr = Math.Min(255, (int)(c.R * 1.12f + 16));
                    ng = Math.Max(0, (int)(c.G * 0.48f));
                    nb = Math.Min(255, (int)(c.B * 0.85f + 22));
                }
                else
                {
                    nr = Math.Min(255, (int)(c.R * 0.68f + 12 * lum));
                    ng = Math.Min(255, (int)(c.G * 0.74f + 26 * lum));
                    nb = Math.Min(255, (int)(c.B * 0.96f + 42 * lum));
                }
                sprite.SetPixel(x, y, Color.FromArgb(c.A, nr, ng, nb));
                if (x < minX) minX = x; if (y < minY) minY = y;
                if (x > maxX) maxX = x; if (y > maxY) maxY = y;
            }
        }
        if (maxX < minX) { minX = 0; minY = 0; maxX = sw - 1; maxY = sh - 1; }
        int tw = maxX - minX + 1;
        int th = maxY - minY + 1;

        var cell = new Bitmap(CellSz, CellSz, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(cell))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;

            float scale = 1.24f;
            float dw = tw * scale;
            float dh = th * scale;
            if (dw > CellSz - 16) { float s = (CellSz - 16) / dw; dw *= s; dh *= s; }
            if (dh > CellSz - 18) { float s = (CellSz - 18) / dh; dw *= s; dh *= s; }
            float footY = 114f;
            float destX = (CellSz - dw) * 0.5f;
            float destY = footY - dh;

            double phase = (frameIdx / (double)frameCount) * Math.PI * 2.0;

            // Ground spectral shadow + swirling slate-cyan spirit wisps behind Previous Self
            DrawSoftGlow(g, CellSz * 0.5f, footY - 2f, 28f, 9f, Color.FromArgb(140, 20, 12, 34), Color.Transparent);
            DrawSoftGlow(g, CellSz * 0.5f, destY + dh * 0.45f, 38f, 44f, Color.FromArgb(88, 92, 138, 188), Color.Transparent);

            // Animated rising slate-cyan spectral smoke tendrils (signature Asset 09 look!)
            for (int w = 0; w < 4; w++)
            {
                float wx = destX + dw * (0.20f + w * 0.20f) + (float)Math.Sin(phase + w * 1.7) * 5f;
                float wyBase = destY + dh * (0.35f + (w % 2) * 0.25f);
                float wyTop = destY - 8f + (float)Math.Cos(phase + w * 1.3) * 5f;
                using (var gp = new GraphicsPath())
                {
                    gp.AddBezier(wx, wyBase, wx - 10f, (wyBase + wyTop) * 0.6f, wx + 10f, (wyBase + wyTop) * 0.35f, wx + (float)Math.Sin(phase + w) * 6f, wyTop);
                    using (var pen = new Pen(Color.FromArgb(125, 118, 168, 204), 4.2f))
                    {
                        pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                        g.DrawPath(pen, gp);
                    }
                    using (var core = new Pen(Color.FromArgb(155, 188, 232, 255), 1.6f))
                        g.DrawPath(core, gp);
                }
            }

            // Crisp nearest-neighbor corrupted character sprite
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(sprite, new RectangleF(destX, destY, dw, dh), new RectangleF(minX, minY, tw, th), GraphicsUnit.Pixel);

            // Signature glowing icy-cyan visor eyes (visible on Down=0, Left=1, Right=2)
            g.SmoothingMode = SmoothingMode.AntiAlias;
            float eyeY = destY + dh * 0.20f;
            if (dirIdx == 0)
            {
                DrawEyeGlow(g, CellSz * 0.5f - 4.2f, eyeY);
                DrawEyeGlow(g, CellSz * 0.5f + 4.2f, eyeY);
            }
            else if (dirIdx == 1)
            {
                DrawEyeGlow(g, CellSz * 0.5f - 7.5f, eyeY);
            }
            else if (dirIdx == 2)
            {
                DrawEyeGlow(g, CellSz * 0.5f + 7.5f, eyeY);
            }

            // Crimson rift-vein attack flare on strike frames
            if (isAttack && frameIdx >= 2 && frameIdx <= 4)
            {
                float fx = CellSz * 0.5f + (dirIdx == 1 ? -22f : (dirIdx == 2 ? 22f : 0f));
                float fy = destY + dh * (dirIdx == 3 ? 0.25f : 0.62f);
                DrawSoftGlow(g, fx, fy, 26f, 22f, Color.FromArgb(165, 255, 42, 82), Color.Transparent);
            }

            // Floating crimson & spectral embers
            var rng = new Random(5100 + dirIdx * 100 + frameIdx * 17);
            for (int e = 0; e < 5; e++)
            {
                float ex = destX + (float)rng.NextDouble() * dw;
                float ey = destY + (float)rng.NextDouble() * dh;
                using (var b = new SolidBrush(e % 2 == 0 ? Color.FromArgb(190, 255, 58, 92) : Color.FromArgb(180, 152, 224, 255)))
                    g.FillEllipse(b, ex - 1.5f, ey - 1.5f, 3f, 3f);
            }
        }
        sprite.Dispose();
        return cell;
    }

    private static void DrawEyeGlow(Graphics g, float x, float y)
    {
        DrawSoftGlow(g, x, y, 5.5f, 4.0f, Color.FromArgb(200, 96, 228, 255), Color.Transparent);
        using (var b = new SolidBrush(Color.FromArgb(250, 225, 252, 255)))
            g.FillEllipse(b, x - 1.6f, y - 1.1f, 3.2f, 2.2f);
    }

    private static void DrawSoftGlow(Graphics g, float cx, float cy, float rx, float ry, Color centerCol, Color edgeCol)
    {
        if (rx < 1f || ry < 1f) return;
        using (var gp = new GraphicsPath())
        {
            gp.AddEllipse(cx - rx, cy - ry, rx * 2f, ry * 2f);
            using (var pgb = new PathGradientBrush(gp))
            {
                pgb.CenterPoint = new PointF(cx, cy);
                pgb.CenterColor = centerCol;
                pgb.SurroundColors = new[] { edgeCol };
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
[PreviousSelfAnimator]::GenerateAll($masterSheetPath, $outRoot)
