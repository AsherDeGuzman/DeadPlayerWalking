# Mage & Tank Weapon + Character Animation Sheet Pipeline (Compiled C# + GDI+)
# 1) Extracts clean transparent RGBA PNGs for:
#    - Asset 17 — Arcane Staff.png
#    - Asset 18 — Vanguard Broadsword.png
#    - Asset 19 — Bastion Shield.png
#    - Mage — Base.png & Tank — Base.png
# 2) Generates smooth multi-frame 256x256 animation sheets for Mage and Tank:
#    - Idle (6f), Walk (8f), Basic Attack (8f), Skill Cast (10f), Shield Bash (10f for Tank),
#      Hurt (4f), Death (6f), Dodge (6f)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$csharpCode = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class MageTankAssetBuilder
{
    private static int Clamp(int v) { return v < 0 ? 0 : (v > 255 ? 255 : v); }
    private static double Clamp01(double v) { return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v); }
    private static double SmoothStep(double e0, double e1, double x)
    {
        double t = Clamp01((x - e0) / (e1 - e0));
        return t * t * (3.0 - 2.0 * t);
    }

    // Flood-fill exterior white background removal + soft edge feathering + tight crop
    public static Bitmap ExtractTransparentCrop(string srcPath, int whiteThresh, int padPx)
    {
        using (var raw = new Bitmap(srcPath))
        {
            int w = raw.Width, h = raw.Height;
            var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
                g.DrawImage(raw, 0, 0, w, h);

            var rect = new Rectangle(0, 0, w, h);
            var data = bmp.LockBits(rect, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            int bytes = Math.Abs(data.Stride) * h;
            byte[] buf = new byte[bytes];
            Marshal.Copy(data.Scan0, buf, 0, bytes);
            int stride = data.Stride;

            bool[] visited = new bool[w * h];
            bool[] isBg = new bool[w * h];
            var q = new Queue<int>();

            // Seed all border pixels that are near-white
            for (int x = 0; x < w; x++)
            {
                TryEnqueueBg(buf, stride, w, h, x, 0, whiteThresh, visited, isBg, q);
                TryEnqueueBg(buf, stride, w, h, x, h - 1, whiteThresh, visited, isBg, q);
            }
            for (int y = 0; y < h; y++)
            {
                TryEnqueueBg(buf, stride, w, h, 0, y, whiteThresh, visited, isBg, q);
                TryEnqueueBg(buf, stride, w, h, w - 1, y, whiteThresh, visited, isBg, q);
            }

            int[] dx = { 1, -1, 0, 0 };
            int[] dy = { 0, 0, 1, -1 };
            while (q.Count > 0)
            {
                int idx = q.Dequeue();
                int cx = idx % w;
                int cy = idx / w;
                for (int d = 0; d < 4; d++)
                {
                    int nx = cx + dx[d], ny = cy + dy[d];
                    if (nx >= 0 && nx < w && ny >= 0 && ny < h)
                        TryEnqueueBg(buf, stride, w, h, nx, ny, whiteThresh, visited, isBg, q);
                }
            }

            // Clear background pixels & softly de-fringe 1px anti-aliased white halo pixels adjacent to bg
            int minX = w, minY = h, maxX = -1, maxY = -1;
            for (int y = 0; y < h; y++)
            {
                for (int x = 0; x < w; x++)
                {
                    int idx = y * w + x;
                    int p = y * stride + x * 4;
                    if (isBg[idx])
                    {
                        buf[p + 3] = 0;
                    }
                    else
                    {
                        // Check if touching background and bright white-gray halo
                        bool nearBg = (x > 0 && isBg[idx - 1]) || (x < w - 1 && isBg[idx + 1]) ||
                                      (y > 0 && isBg[idx - w]) || (y < h - 1 && isBg[idx + w]);
                        int b = buf[p], gr = buf[p + 1], r = buf[p + 2];
                        int minC = Math.Min(r, Math.Min(gr, b));
                        int maxC = Math.Max(r, Math.Max(gr, b));
                        if (nearBg && minC > 195 && (maxC - minC) < 28)
                        {
                            double alphaF = Clamp01((248.0 - minC) / 53.0);
                            buf[p + 3] = (byte)Clamp((int)(alphaF * 255.0));
                        }
                        if (buf[p + 3] > 20)
                        {
                            if (x < minX) minX = x;
                            if (x > maxX) maxX = x;
                            if (y < minY) minY = y;
                            if (y > maxY) maxY = y;
                        }
                    }
                }
            }

            Marshal.Copy(buf, 0, data.Scan0, bytes);
            bmp.UnlockBits(data);

            if (maxX < minX || maxY < minY) return bmp;
            int cw = maxX - minX + 1;
            int ch = maxY - minY + 1;
            var cropped = new Bitmap(cw + padPx * 2, ch + padPx * 2, PixelFormat.Format32bppArgb);
            using (var g2 = Graphics.FromImage(cropped))
            {
                g2.SmoothingMode = SmoothingMode.HighQuality;
                g2.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g2.Clear(Color.Transparent);
                g2.DrawImage(bmp, new Rectangle(padPx, padPx, cw, ch), new Rectangle(minX, minY, cw, ch), GraphicsUnit.Pixel);
            }
            bmp.Dispose();
            return cropped;
        }
    }

    private static void TryEnqueueBg(byte[] buf, int stride, int w, int h, int x, int y, int thresh, bool[] visited, bool[] isBg, Queue<int> q)
    {
        int idx = y * w + x;
        if (visited[idx]) return;
        int p = y * stride + x * 4;
        int b = buf[p], g = buf[p + 1], r = buf[p + 2];
        int minC = Math.Min(r, Math.Min(g, b));
        int maxC = Math.Max(r, Math.Max(g, b));
        if (minC >= thresh && (maxC - minC) <= 32)
        {
            visited[idx] = true;
            isBg[idx] = true;
            q.Enqueue(idx);
        }
    }

    private static void DrawGlow(Graphics g, double cx, double cy, double rx, double ry, Color core, Color mid, int aCore, int aMid)
    {
        if (rx < 2.0 || ry < 2.0 || (aCore <= 2 && aMid <= 2)) return;
        using (var path = new GraphicsPath())
        {
            path.AddEllipse((float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            using (var br = new PathGradientBrush(path))
            {
                var cb = new ColorBlend(3);
                cb.Positions = new float[] { 0.0f, 0.55f, 1.0f };
                cb.Colors = new Color[] {
                    Color.FromArgb(0, mid.R, mid.G, mid.B),
                    Color.FromArgb(Clamp(aMid), mid.R, mid.G, mid.B),
                    Color.FromArgb(Clamp(aCore), core.R, core.G, core.B)
                };
                br.InterpolationColors = cb;
                g.FillEllipse(br, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            }
        }
    }

    private static void DrawArcSmear(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color c1, Color c2, int alpha)
    {
        if (alpha <= 2 || thick < 2.0) return;
        DrawArcPass(g, cx, cy, rad, thick * 1.65, startDeg - 5, sweepDeg + 10, Color.FromArgb(Clamp((int)(alpha * 0.35)), c1.R, c1.G, c1.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.05, thick, startDeg, sweepDeg, Color.FromArgb(Clamp((int)(alpha * 0.88)), c1.R, c1.G, c1.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.18, thick * 0.55, startDeg + 6, sweepDeg - 12, Color.FromArgb(alpha, c2.R, c2.G, c2.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.28, thick * 0.24, startDeg + 12, sweepDeg - 24, Color.FromArgb(alpha, 255, 252, 244));
    }

    private static void DrawArcPass(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color col)
    {
        int steps = 24;
        var pts = new PointF[(steps + 1) * 2];
        for (int i = 0; i <= steps; i++)
        {
            double u = i / (double)steps;
            double ang = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            double taper = Math.Pow(Math.Sin(u * Math.PI), 0.72) * (0.72 + 0.38 * u);
            double rO = rad + thick * 0.45 * taper;
            double rI = Math.Max(2.0, rad - thick * 0.75 * taper);
            pts[i] = new PointF((float)(cx + Math.Cos(ang) * rO), (float)(cy + Math.Sin(ang) * rO));
            pts[(steps + 1) * 2 - 1 - i] = new PointF((float)(cx + Math.Cos(ang) * rI), (float)(cy + Math.Sin(ang) * rI));
        }
        using (var br = new SolidBrush(col)) g.FillPolygon(br, pts);
    }

    private static void DrawMagicCircle(Graphics g, double cx, double cy, double rx, double ry, double rot, Color c1, Color c2, int alpha)
    {
        if (alpha <= 2 || rx < 6.0) return;
        DrawGlow(g, cx, cy, rx * 1.15, ry * 1.15, c2, c1, (int)(alpha * 0.48), (int)(alpha * 0.28));
        using (var pGlow = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.42)), c1.R, c1.G, c1.B), 8.0f))
        using (var pMain = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.92)), c2.R, c2.G, c2.B), 2.4f))
        using (var pHot  = new Pen(Color.FromArgb(alpha, 255, 250, 255), 1.2f))
        {
            g.DrawEllipse(pGlow, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pMain, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pHot,  (float)(cx - rx * 0.82), (float)(cy - ry * 0.82), (float)(rx * 1.64), (float)(ry * 1.64));
            for (int i = 0; i < 6; i++)
            {
                double a1 = rot + i * Math.PI / 3.0;
                double a2 = rot + ((i + 2) % 6) * Math.PI / 3.0;
                var pa = new PointF((float)(cx + Math.Cos(a1) * rx * 0.82), (float)(cy + Math.Sin(a1) * ry * 0.82));
                var pb = new PointF((float)(cx + Math.Cos(a2) * rx * 0.82), (float)(cy + Math.Sin(a2) * ry * 0.82));
                g.DrawLine(pMain, pa, pb);
            }
        }
    }

    private static void DrawSpriteTransformed(Graphics g, Bitmap sprite, double cx, double cy, double targetH, double rotDeg, double scaleX, double scaleY, double pivotFracX, double pivotFracY, float alpha = 1.0f, bool tintFlash = false)
    {
        double baseScale = targetH / (double)sprite.Height;
        double dw = sprite.Width * baseScale * scaleX;
        double dh = sprite.Height * baseScale * scaleY;
        var st = g.Save();
        g.TranslateTransform((float)cx, (float)cy);
        g.RotateTransform((float)rotDeg);
        var dest = new RectangleF((float)(-dw * pivotFracX), (float)(-dh * pivotFracY), (float)dw, (float)dh);
        if (alpha < 0.99f || tintFlash)
        {
            var cm = new ColorMatrix();
            cm.Matrix00 = tintFlash ? 1.45f : 1.0f;
            cm.Matrix11 = tintFlash ? 1.15f : 1.0f;
            cm.Matrix22 = tintFlash ? 1.15f : 1.0f;
            cm.Matrix33 = alpha;
            if (tintFlash) { cm.Matrix40 = 0.25f; cm.Matrix41 = 0.12f; cm.Matrix42 = 0.12f; }
            using (var ia = new ImageAttributes())
            {
                ia.SetColorMatrix(cm);
                var pts = new PointF[] {
                    new PointF(dest.Left, dest.Top),
                    new PointF(dest.Right, dest.Top),
                    new PointF(dest.Left, dest.Bottom)
                };
                g.DrawImage(sprite, pts, new RectangleF(0, 0, sprite.Width, sprite.Height), GraphicsUnit.Pixel, ia);
            }
        }
        else
        {
            g.DrawImage(sprite, dest);
        }
        g.Restore(st);
    }

    public static void BuildMageSheets(Bitmap mageBase, Bitmap staff, string outDir)
    {
        Directory.CreateDirectory(outDir);
        Color vio = Color.FromArgb(255, 168, 86, 255);
        Color cyn = Color.FromArgb(255, 118, 236, 255);
        Color wht = Color.FromArgb(255, 250, 245, 255);

        // 1) Idle (6f)
        RenderStrip(Path.Combine(outDir, "Mage — Idle Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double bob = Math.Sin(t * Math.PI * 2.0) * 3.5;
            double sx = 1.0 - Math.Sin(t * Math.PI * 2.0) * 0.025;
            double sy = 1.0 + Math.Sin(t * Math.PI * 2.0) * 0.028;
            DrawGlow(g, cx, cy + 56, 48, 18, Color.FromArgb(255, 110, 56, 210), vio, 75, 30);
            DrawSpriteTransformed(g, mageBase, cx - 4, cy + 4 + bob, 146, 0, sx, sy, 0.5, 0.5);
            // Arcane Staff held upright in right hand with pulsing crystal orb!
            double stX = cx + 38, stY = cy + 6 + bob * 1.3;
            double stRot = 10.0 + Math.Sin(t * Math.PI * 2.0) * 3.0;
            DrawSpriteTransformed(g, staff, stX, stY, 138, stRot, 1.0, 1.0, 0.5, 0.52);
            double orbX = stX + Math.Sin(stRot * Math.PI / 180.0) * 52.0;
            double orbY = stY - Math.Cos(stRot * Math.PI / 180.0) * 52.0;
            double pulse = 0.7 + 0.3 * Math.Sin(t * Math.PI * 2.0);
            DrawGlow(g, orbX, orbY, 24 * pulse, 24 * pulse, wht, cyn, (int)(175 * pulse), (int)(110 * pulse));
        });

        // 2) Walk (8f)
        RenderStrip(Path.Combine(outDir, "Mage — Walk Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double stride = Math.Sin(t * Math.PI * 2.0);
            double bounce = Math.Abs(stride) * 6.5;
            double lean = 3.5 + stride * 4.5;
            DrawGlow(g, cx, cy + 58, 52, 18, vio, cyn, 65, 25);
            DrawSpriteTransformed(g, mageBase, cx - 4 + stride * 2.0, cy + 5 - bounce, 146, lean, 1.03 - Math.Abs(stride) * 0.03, 0.97 + Math.Abs(stride) * 0.04, 0.5, 0.5);
            double stX = cx + 36 + stride * 8.0, stY = cy + 4 - bounce * 1.1;
            double stRot = 18.0 + stride * 12.0;
            DrawSpriteTransformed(g, staff, stX, stY, 138, stRot, 1.0, 1.0, 0.5, 0.52);
            double orbX = stX + Math.Sin(stRot * Math.PI / 180.0) * 52.0;
            double orbY = stY - Math.Cos(stRot * Math.PI / 180.0) * 52.0;
            DrawGlow(g, orbX, orbY, 22, 22, wht, cyn, 165, 95);
        });

        // 3) Basic Attack (8f) — thrust Arcane Staff forward & unleash glowing arcane bolt ring!
        RenderStrip(Path.Combine(outDir, "Mage — Basic Attack Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double wind = t < 0.35 ? SmoothStep(0.0, 0.35, t) : 1.0 - SmoothStep(0.35, 0.60, t);
            double thrust = t >= 0.28 && t < 0.72 ? Math.Sin(((t - 0.28) / 0.44) * Math.PI) : 0.0;
            double bodyX = cx - 22 - wind * 8.0 + thrust * 12.0;
            double bodyRot = -7.0 * wind + 9.0 * thrust;
            DrawGlow(g, bodyX, cy + 56, 52, 18, vio, cyn, 105, 42);
            DrawSpriteTransformed(g, mageBase, bodyX, cy + 4 - thrust * 4.0, 146, bodyRot, 1.0 + thrust * 0.07, 1.0 - thrust * 0.05, 0.5, 0.5);

            // Staff swings from raised-back (-22 deg) to angled forward cast (+56 deg), fully inside frame!
            double stRot = -20.0 * wind + 56.0 * thrust + 10.0 * (1.0 - wind - thrust);
            double stX = bodyX + 36.0 - wind * 10.0 + thrust * 18.0;
            double stY = cy + 4.0 - wind * 10.0 - thrust * 4.0;
            DrawSpriteTransformed(g, staff, stX, stY, 138, stRot, 1.0, 1.0, 0.5, 0.54);

            double orbX = stX + Math.Sin(stRot * Math.PI / 180.0) * 56.0;
            double orbY = stY - Math.Cos(stRot * Math.PI / 180.0) * 56.0;
            double castP = Math.Max(wind * 0.5, thrust);
            DrawGlow(g, orbX, orbY, 18 + castP * 28, 18 + castP * 28, wht, cyn, (int)(160 + castP * 95), (int)(100 + castP * 115));
            if (thrust > 0.15)
            {
                DrawMagicCircle(g, orbX + 6, orbY, 12 + thrust * 14, 22 + thrust * 18, t * 5.0, vio, cyn, (int)(thrust * 235));
                DrawArcSmear(g, orbX - 10, orbY, 28 + thrust * 18, 14 * thrust + 3, -58, 116, vio, cyn, (int)(thrust * 230));
            }
        });

        // 4) Skill Cast (10f) — levitates, lifts Arcane Staff high overhead, rotating arcane sigil erupts!
        RenderStrip(Path.Combine(outDir, "Mage — Skill Cast Sheet.png"), 10, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double rise = Math.Sin(t * Math.PI);
            double climax = t >= 0.42 && t <= 0.85 ? Math.Sin(((t - 0.42) / 0.43) * Math.PI) : 0.0;
            // Ground arcane rune circle expanding beneath the levitating mage
            DrawMagicCircle(g, cx, cy + 56, 46 + rise * 48, 22 + rise * 20, t * 4.2, vio, cyn, (int)(rise * 235));
            DrawGlow(g, cx, cy + 8 - rise * 14, 62 * rise + 16, 62 * rise + 16, cyn, vio, (int)(rise * 110), (int)(rise * 60));

            double bodyY = cy + 2 - rise * 16.0;
            DrawSpriteTransformed(g, mageBase, cx - 10, bodyY, 146, -5.0 * rise + climax * 9.0, 1.0 + climax * 0.07, 1.0 + rise * 0.05, 0.5, 0.5);

            // Staff lifted high overhead then channeled forward on release!
            double stX = cx + 26 + climax * 14.0;
            double stY = bodyY - 20.0 * rise + climax * 14.0;
            double stRot = -14.0 * rise + climax * 42.0;
            DrawSpriteTransformed(g, staff, stX, stY, 140, stRot, 1.0, 1.0, 0.5, 0.52);
            double orbX = stX + Math.Sin(stRot * Math.PI / 180.0) * 56.0;
            double orbY = stY - Math.Cos(stRot * Math.PI / 180.0) * 56.0;
            DrawGlow(g, orbX, orbY, 22 + rise * 32, 22 + rise * 32, wht, cyn, 250, (int)(155 + climax * 85));
            if (climax > 0.08)
            {
                DrawArcSmear(g, cx, bodyY, 64 + climax * 24, 12 * climax + 3, t * 400, 130, vio, cyn, (int)(climax * 225));
                DrawArcSmear(g, cx, bodyY, 64 + climax * 24, 12 * climax + 3, t * 400 + 180, 130, cyn, vio, (int)(climax * 205));
            }
        });

        // 5) Hurt (4f)
        RenderStrip(Path.Combine(outDir, "Mage — Hurt Sheet.png"), 4, 256, 256, (g, f, n, cx, cy) => {
            double p = Math.Sin((f / (double)(n - 1)) * Math.PI);
            DrawSpriteTransformed(g, mageBase, cx - 10 * p, cy + 4, 146, -16 * p, 1.0, 1.0, 0.5, 0.5, 1.0f, f <= 1);
            DrawSpriteTransformed(g, staff, cx + 30 - 12 * p, cy + 10, 136, -14 * p, 1.0, 1.0, 0.5, 0.5, 1.0f, f <= 1);
        });

        // 6) Death (6f)
        RenderStrip(Path.Combine(outDir, "Mage — Death Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            float a = (float)(1.0 - t * 0.35);
            DrawSpriteTransformed(g, mageBase, cx - t * 18, cy + 6 + t * 36, 146, -t * 84.0, 1.0, 1.0 - t * 0.12, 0.5, 0.5, a);
            DrawSpriteTransformed(g, staff, cx + 26 + t * 24, cy + 16 + t * 44, 134, 14.0 + t * 72.0, 1.0, 1.0, 0.5, 0.5, a);
        });

        // 7) Dodge (6f) — Astral phase-dash blur
        RenderStrip(Path.Combine(outDir, "Mage — Dodge Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double p = Math.Sin(t * Math.PI);
            DrawSpriteTransformed(g, mageBase, cx - 24 * p, cy + 2, 146, 16 * p, 1.08, 0.94, 0.5, 0.5, (float)(0.35 * p));
            DrawGlow(g, cx, cy, 54 * p + 12, 46 * p + 12, cyn, vio, (int)(160 * p), (int)(90 * p));
            DrawSpriteTransformed(g, mageBase, cx + 10 * p, cy - 4 * p, 146, 14 * p, 1.08, 0.94, 0.5, 0.5, (float)(1.0 - 0.32 * p));
            DrawSpriteTransformed(g, staff, cx + 42 + 12 * p, cy, 138, 36 * p + 12, 1.0, 1.0, 0.5, 0.52, (float)(1.0 - 0.25 * p));
        });
    }

    public static void BuildTankSheets(Bitmap tankBase, Bitmap sword, Bitmap shield, string outDir)
    {
        Directory.CreateDirectory(outDir);
        Color gld = Color.FromArgb(255, 255, 176, 52);
        Color hot = Color.FromArgb(255, 255, 240, 176);
        Color crm = Color.FromArgb(255, 255, 102, 42);

        // NOTE: Tank Broadsword image has hilt at TOP and blade pointing DOWN.
        // Rotating by -145..+45 flips it upright/forward cleanly around the hilt grip (pivotY ~ 0.22).

        // 1) Idle (6f) — Sword in right hand (back/right) + Heavy Bastion Tower Shield braced in front-left!
        RenderStrip(Path.Combine(outDir, "Tank — Idle Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double bob = Math.Sin(t * Math.PI * 2.0) * 2.8;
            double sx = 1.0 - Math.Sin(t * Math.PI * 2.0) * 0.02;
            double sy = 1.0 + Math.Sin(t * Math.PI * 2.0) * 0.025;
            // Broadsword held ready at right side (pointing upward-right)
            DrawSpriteTransformed(g, sword, cx + 36, cy + 10 + bob, 118, -142.0 + Math.Sin(t * Math.PI * 2.0) * 3.0, 1.0, 1.0, 0.5, 0.22);
            // Tank Knight body
            DrawSpriteTransformed(g, tankBase, cx, cy + 4 + bob, 152, 0, sx, sy, 0.5, 0.5);
            // Heavy Bastion Tower Shield held prominently on front-left arm!
            DrawSpriteTransformed(g, shield, cx - 32, cy + 16 + bob * 1.2, 86, -6.0 + Math.Sin(t * Math.PI * 2.0) * 2.0, 0.92, 1.0, 0.5, 0.5);
        });

        // 2) Walk (8f) — Heavy armored vanguard march with shield & broadsword counter-rhythm
        RenderStrip(Path.Combine(outDir, "Tank — Walk Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double stride = Math.Sin(t * Math.PI * 2.0);
            double bounce = Math.Abs(stride) * 5.8;
            double lean = 3.0 + stride * 3.8;
            DrawSpriteTransformed(g, sword, cx + 38 + stride * 7.0, cy + 12 - bounce, 118, -138.0 + stride * 14.0, 1.0, 1.0, 0.5, 0.22);
            DrawSpriteTransformed(g, tankBase, cx + stride * 2.0, cy + 5 - bounce, 152, lean, 1.02, 0.98 + Math.Abs(stride) * 0.03, 0.5, 0.5);
            DrawSpriteTransformed(g, shield, cx - 30 - stride * 5.0, cy + 16 - bounce * 0.85, 86, -5.0 - stride * 5.0, 0.92, 1.0, 0.5, 0.5);
        });

        // 3) Basic Attack (8f) — Braces Tower Shield + Wide Sweeping Heavy Broadsword Cleave!
        RenderStrip(Path.Combine(outDir, "Tank — Basic Attack Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double wind = t < 0.30 ? SmoothStep(0.0, 0.30, t) : 1.0 - SmoothStep(0.30, 0.48, t);
            double swing = t >= 0.28 && t <= 0.78 ? SmoothStep(0.28, 0.56, t) * (1.0 - SmoothStep(0.62, 0.88, t) * 0.35) : (t > 0.78 ? (1.0 - t) / 0.22 * 0.65 : 0.0);
            double slashFlash = t >= 0.32 && t <= 0.76 ? Math.Sin(((t - 0.32) / 0.44) * Math.PI) : 0.0;

            double bodyX = cx - 6 * wind + 14 * swing;
            double bodyRot = -9.0 * wind + 12.0 * swing;

            // Body first, then sweeping broadsword & braced shield in front during strike!
            DrawSpriteTransformed(g, tankBase, bodyX, cy + 4 - swing * 3.0, 152, bodyRot, 1.0 + slashFlash * 0.07, 1.0 - slashFlash * 0.05, 0.5, 0.5);
            // Shield braced tight to guard torso
            DrawSpriteTransformed(g, shield, bodyX - 34 + wind * 6, cy + 14 + swing * 4, 88, -10.0 - swing * 8.0, 0.90, 1.0, 0.5, 0.5);

            // Broadsword swings from cocked overhead (-210 deg) in a massive arc down-forward (-25 deg)!
            double swRot = -142.0 - 72.0 * wind + 128.0 * swing;
            double swX = bodyX + 26.0 - wind * 16.0 + swing * 24.0;
            double swY = cy + 6.0 - wind * 18.0 + swing * 8.0;
            if (slashFlash > 0.08)
            {
                DrawArcSmear(g, bodyX + 16, cy + 2, 74 + slashFlash * 18, 28 * slashFlash + 5, -105 + swing * 48, 175, gld, hot, (int)(slashFlash * 245));
            }
            DrawSpriteTransformed(g, sword, swX, swY, 126, swRot, 1.0, 1.0, 0.5, 0.22);
            if (slashFlash > 0.2)
            {
                DrawGlow(g, bodyX + 56, cy + 4, 34 * slashFlash, 34 * slashFlash, hot, gld, (int)(slashFlash * 210), (int)(slashFlash * 115));
            }
        });

        // 4) Skill Cast (10f) — Raises blazing Broadsword + plants golden Bastion Shield → Crushing Judgment Slam!
        RenderStrip(Path.Combine(outDir, "Tank — Skill Cast Sheet.png"), 10, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double lift = t < 0.45 ? SmoothStep(0.0, 0.45, t) : 1.0 - SmoothStep(0.45, 0.62, t);
            double slam = t >= 0.48 ? Math.Sin(Clamp01((t - 0.48) / 0.52) * Math.PI) : 0.0;
            double bodyY = cy + 4 - lift * 16.0 + slam * 8.0;

            if (slam > 0.08)
            {
                DrawMagicCircle(g, cx + 10, cy + 56, 48 + slam * 60, 24 + slam * 26, t * 2.5, crm, gld, (int)(slam * 245));
                DrawGlow(g, cx + 12, cy + 32, 82 * slam, 56 * slam, hot, gld, (int)(slam * 210), (int)(slam * 125));
            }
            DrawSpriteTransformed(g, tankBase, cx, bodyY, 152, -10.0 * lift + 14.0 * slam, 1.0 + slam * 0.10, 1.0 - slam * 0.08, 0.5, 0.5);

            // Blazing Broadsword raised skyward then slammed forward!
            double swRot = -155.0 - 35.0 * lift + 150.0 * slam;
            double swX = cx + 28 + slam * 22.0;
            double swY = bodyY - 22.0 * lift + slam * 18.0;
            DrawGlow(g, swX + Math.Sin((swRot + 180) * Math.PI / 180.0) * 38, swY - Math.Cos((swRot + 180) * Math.PI / 180.0) * 38, 24 + (lift + slam) * 24, 24 + (lift + slam) * 24, hot, gld, 220, 130);
            DrawSpriteTransformed(g, sword, swX, swY, 130, swRot, 1.0, 1.0, 0.5, 0.22);

            // Bastion Shield glows gold and slams forward alongside!
            double shX = cx - 28 + slam * 18.0;
            double shY = bodyY + 14.0 - lift * 8.0 + slam * 10.0;
            DrawGlow(g, shX, shY, 38 + (lift + slam) * 20, 44 + (lift + slam) * 20, hot, gld, (int)((lift + slam) * 140), (int)((lift + slam) * 75));
            DrawSpriteTransformed(g, shield, shX, shY, 90, -8.0 + slam * 12.0, 0.94, 1.0, 0.5, 0.5);
            if (slam > 0.1)
            {
                DrawArcSmear(g, cx + 14, cy + 12, 72 + slam * 26, 26 * slam + 5, -90, 180, crm, hot, (int)(slam * 245));
            }
        });

        // 5) Shield Bash / Bulwark Charge Skill (10f) — Hunkers behind giant glowing Bastion Shield & rams forward!
        RenderStrip(Path.Combine(outDir, "Tank — Shield Bash Sheet.png"), 10, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double charge = Math.Sin(t * Math.PI);
            double impact = t >= 0.35 && t <= 0.85 ? Math.Sin(((t - 0.35) / 0.50) * Math.PI) : 0.0;
            double bodyX = cx - 10 + charge * 26.0;

            // Broadsword held poised behind while shield takes front center stage
            DrawSpriteTransformed(g, sword, bodyX - 28, cy + 8, 118, -165.0 - charge * 18.0, 1.0, 1.0, 0.5, 0.22);
            DrawSpriteTransformed(g, tankBase, bodyX, cy + 6, 152, 12.0 * charge, 1.04 + impact * 0.06, 0.96 - impact * 0.04, 0.5, 0.5);

            // Giant Bastion Tower Shield thrust forward + blazing golden bulwark shock-arc!
            double shX = bodyX + 30.0 + impact * 14.0;
            double shY = cy + 10.0;
            DrawGlow(g, shX + 8, shY, 44 + impact * 34, 54 + impact * 38, hot, gld, (int)(120 + impact * 130), (int)(75 + impact * 110));
            DrawSpriteTransformed(g, shield, shX, shY, 98 + impact * 10.0, 8.0 * charge, 1.0, 1.0, 0.5, 0.5);
            if (impact > 0.08)
            {
                DrawArcSmear(g, shX - 6, shY, 44 + impact * 34, 24 * impact + 5, -76, 152, gld, hot, (int)(impact * 250));
                DrawArcSmear(g, shX - 24, shY, 34 + impact * 24, 14 * impact + 3, -64, 128, crm, gld, (int)(impact * 200));
            }
        });

        // 6) Hurt (4f) — Braces behind shield with metallic sparks
        RenderStrip(Path.Combine(outDir, "Tank — Hurt Sheet.png"), 4, 256, 256, (g, f, n, cx, cy) => {
            double p = Math.Sin((f / (double)(n - 1)) * Math.PI);
            DrawSpriteTransformed(g, sword, cx + 32 - 8 * p, cy + 12, 118, -148.0, 1.0, 1.0, 0.5, 0.22, 1.0f, f <= 1);
            DrawSpriteTransformed(g, tankBase, cx - 8 * p, cy + 5, 152, -12 * p, 1.0, 1.0, 0.5, 0.5, 1.0f, f <= 1);
            DrawSpriteTransformed(g, shield, cx - 12 - 6 * p, cy + 12, 92, -14 * p, 0.96, 1.0, 0.5, 0.5, 1.0f, f <= 1);
        });

        // 7) Death (6f)
        RenderStrip(Path.Combine(outDir, "Tank — Death Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            float a = (float)(1.0 - t * 0.30);
            DrawSpriteTransformed(g, sword, cx + 28 + t * 26, cy + 16 + t * 44, 116, -140.0 + t * 90.0, 1.0, 1.0, 0.5, 0.22, a);
            DrawSpriteTransformed(g, tankBase, cx - t * 14, cy + 6 + t * 38, 152, -t * 82.0, 1.0, 1.0 - t * 0.14, 0.5, 0.5, a);
            DrawSpriteTransformed(g, shield, cx - 26 - t * 18, cy + 20 + t * 42, 86, -12.0 - t * 65.0, 0.92, 0.95, 0.5, 0.5, a);
        });

        // 8) Dodge (6f) — Shield-tuck dash lunge
        RenderStrip(Path.Combine(outDir, "Tank — Dodge Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double p = Math.Sin(t * Math.PI);
            DrawSpriteTransformed(g, sword, cx + 24, cy + 14, 116, -155.0 - 25.0 * p, 1.0, 1.0, 0.5, 0.22);
            DrawSpriteTransformed(g, tankBase, cx + 10 * p, cy + 8, 152, 16.0 * p, 1.06, 0.92, 0.5, 0.5);
            DrawSpriteTransformed(g, shield, cx + 20 * p - 14, cy + 14, 92, 10.0 * p, 0.98, 0.96, 0.5, 0.5);
            if (p > 0.2) DrawGlow(g, cx - 26, cy + 44, 34 * p, 18 * p, hot, gld, (int)(135 * p), (int)(75 * p));
        });
    }

    private delegate void FrameDrawer(Graphics g, int frame, int total, double cx, double cy);

    private static void RenderStrip(string outPath, int frames, int fw, int fh, FrameDrawer drawFrame)
    {
        using (var bmp = new Bitmap(fw * frames, fh, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.Clear(Color.Transparent);
            for (int f = 0; f < frames; f++)
            {
                int ox = f * fw;
                g.SetClip(new Rectangle(ox, 0, fw, fh));
                drawFrame(g, f, frames, ox + fw * 0.5, fh * 0.5);
                g.ResetClip();
            }
            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies System.Drawing

$brainDir = 'C:\Users\Mark\.gemini\antigravity\brain\fa6528a5-df70-4d50-81d9-1a2ba238ac63'
$projRoot = 'C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking'
$weaponDir = Join-Path $projRoot 'ASSETS\WEAPON ASSETS'
$mageDir   = Join-Path $projRoot 'ASSETS\PLAYER ASSETS\Mage'
$tankDir   = Join-Path $projRoot 'ASSETS\PLAYER ASSETS\Tank'
New-Item -ItemType Directory -Path $mageDir -Force | Out-Null
New-Item -ItemType Directory -Path $tankDir -Force | Out-Null

$staffBmp  = [MageTankAssetBuilder]::ExtractTransparentCrop((Join-Path $brainDir 'arcane_staff_sprite_1796103293786.jpg'), 232, 10)
$swordBmp  = [MageTankAssetBuilder]::ExtractTransparentCrop((Join-Path $brainDir 'heavy_vanguard_broadsword_1796103316776.jpg'), 232, 10)
$shieldBmp = [MageTankAssetBuilder]::ExtractTransparentCrop((Join-Path $brainDir 'heavy_bastion_tower_kite_shield_1796103299153.jpg'), 232, 10)
$mageBmp   = [MageTankAssetBuilder]::ExtractTransparentCrop((Join-Path $brainDir 'battle_mage_sprite_1796103301827.jpg'), 234, 8)
$tankBmp   = [MageTankAssetBuilder]::ExtractTransparentCrop((Join-Path $brainDir 'vanguard_tank_knight_sprite_v2_1796103315915.jpg'), 234, 8)

$staffBmp.Save((Join-Path $weaponDir 'Asset 17 — Arcane Staff.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$swordBmp.Save((Join-Path $weaponDir 'Asset 18 — Vanguard Broadsword.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$shieldBmp.Save((Join-Path $weaponDir 'Asset 19 — Bastion Shield.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$mageBmp.Save((Join-Path $mageDir 'Mage — Base.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$tankBmp.Save((Join-Path $tankDir 'Tank — Base.png'), [System.Drawing.Imaging.ImageFormat]::Png)

[MageTankAssetBuilder]::BuildMageSheets($mageBmp, $staffBmp, $mageDir)
[MageTankAssetBuilder]::BuildTankSheets($tankBmp, $swordBmp, $shieldBmp, $tankDir)

$staffBmp.Dispose(); $swordBmp.Dispose(); $shieldBmp.Dispose(); $mageBmp.Dispose(); $tankBmp.Dispose()

Write-Output 'MAGE_TANK_ASSETS_AND_SHEETS_OK'
