# Tank Shield Blocking Assets & Animation Pipeline (Compiled C# + GDI+)
# Generates pixel-consistent 256x256 animation strips, world VFX strips, and HUD/button assets
# directly from the workspace's existing Tank Base, Vanguard Broadsword, and Bastion Shield sprites:
#   1) ASSETS/PLAYER ASSETS/Tank/Tank — Block Start Sheet.png     (4 frames, 256x256)
#   2) ASSETS/PLAYER ASSETS/Tank/Tank — Block Hold Sheet.png      (6 frames, 256x256)
#   3) ASSETS/PLAYER ASSETS/Tank/Tank — Block Walk Sheet.png      (8 frames, 256x256)
#   4) ASSETS/PLAYER ASSETS/Tank/Tank — Block Impact Sheet.png    (6 frames, 256x256)
#   5) ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Block Impact VFX Sheet.png   (8 frames, 256x256)
#   6) ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Perfect Parry VFX Sheet.png  (10 frames, 256x256)
#   7) ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Guard Break VFX Sheet.png    (8 frames, 256x256)
#   8) ASSETS/UI ASSETS/HUD/Hud Block Button.png                  (256x256)
#   9) ASSETS/UI ASSETS/HUD/Hud Shield Stamina Icon.png           (64x64)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$csharpCode = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class TankBlockAssetGenerator
{
    private static int Clamp(int v) { return v < 0 ? 0 : (v > 255 ? 255 : v); }
    private static double Clamp01(double v) { return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v); }
    private static double SmoothStep(double e0, double e1, double x)
    {
        double t = Clamp01((x - e0) / (e1 - e0));
        return t * t * (3.0 - 2.0 * t);
    }
    private static double Lerp(double a, double b, double t) { return a + (b - a) * t; }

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

    private static void DrawArcPass(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color col)
    {
        int steps = 28;
        var pts = new PointF[(steps + 1) * 2];
        for (int i = 0; i <= steps; i++)
        {
            double u = i / (double)steps;
            double ang = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            double taper = Math.Pow(Math.Sin(u * Math.PI), 0.72) * (0.76 + 0.34 * u);
            double rO = rad + thick * 0.48 * taper;
            double rI = Math.Max(2.0, rad - thick * 0.72 * taper);
            pts[i] = new PointF((float)(cx + Math.Cos(ang) * rO), (float)(cy + Math.Sin(ang) * rO));
            pts[(steps + 1) * 2 - 1 - i] = new PointF((float)(cx + Math.Cos(ang) * rI), (float)(cy + Math.Sin(ang) * rI));
        }
        using (var br = new SolidBrush(col)) g.FillPolygon(br, pts);
    }

    private static void DrawArcSmear(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color c1, Color c2, int alpha)
    {
        if (alpha <= 2 || thick < 1.8) return;
        DrawArcPass(g, cx, cy, rad, thick * 1.75, startDeg - 6, sweepDeg + 12, Color.FromArgb(Clamp((int)(alpha * 0.32)), c1.R, c1.G, c1.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.04, thick, startDeg, sweepDeg, Color.FromArgb(Clamp((int)(alpha * 0.88)), c1.R, c1.G, c1.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.16, thick * 0.52, startDeg + 6, sweepDeg - 12, Color.FromArgb(Clamp(alpha), c2.R, c2.G, c2.B));
        DrawArcPass(g, cx, cy, rad + thick * 0.25, thick * 0.22, startDeg + 12, sweepDeg - 24, Color.FromArgb(Clamp(alpha), 255, 253, 245));
    }

    private static void DrawHexBarrierArc(Graphics g, double cx, double cy, double rx, double ry, double rotDeg, Color outerCol, Color coreCol, int alpha, float lineWidth)
    {
        if (alpha <= 3) return;
        var st = g.Save();
        g.TranslateTransform((float)cx, (float)cy);
        g.RotateTransform((float)rotDeg);

        // Shield-shaped curved barrier ribs
        using (var pGlow = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.38)), outerCol.R, outerCol.G, outerCol.B), lineWidth * 3.0f))
        using (var pMid  = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.85)), outerCol.R, outerCol.G, outerCol.B), lineWidth * 1.35f))
        using (var pHot  = new Pen(Color.FromArgb(Clamp(alpha), coreCol.R, coreCol.G, coreCol.B), lineWidth * 0.65f))
        {
            pGlow.StartCap = LineCap.Round; pGlow.EndCap = LineCap.Round;
            pMid.StartCap  = LineCap.Round; pMid.EndCap  = LineCap.Round;
            pHot.StartCap  = LineCap.Round; pHot.EndCap  = LineCap.Round;

            RectangleF rect = new RectangleF((float)-rx, (float)-ry, (float)(rx * 2.0), (float)(ry * 2.0));
            g.DrawArc(pGlow, rect, -72f, 144f);
            g.DrawArc(pMid,  rect, -68f, 136f);
            g.DrawArc(pHot,  rect, -58f, 116f);

            // Inner geometric energy facets along the arc
            int segs = 5;
            PointF[] facets = new PointF[segs + 1];
            for (int i = 0; i <= segs; i++)
            {
                double ang = (-60.0 + i * (120.0 / segs)) * Math.PI / 180.0;
                facets[i] = new PointF((float)(Math.Cos(ang) * rx * 0.86), (float)(Math.Sin(ang) * ry * 0.86));
            }
            using (var pFacet = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.65)), coreCol.R, coreCol.G, coreCol.B), Math.Max(1.0f, lineWidth * 0.55f)))
            {
                g.DrawLines(pFacet, facets);
            }
        }
        g.Restore(st);
    }

    private static void DrawSparkBurst(Graphics g, double cx, double cy, double progress, double maxLen, int count, Color c1, Color c2, int alpha, double spreadStartDeg, double spreadSpanDeg)
    {
        if (alpha <= 3) return;
        for (int i = 0; i < count; i++)
        {
            double frac = count > 1 ? i / (double)(count - 1) : 0.5;
            double jitter = Math.Sin(i * 17.3 + 2.1) * 8.0;
            double ang = (spreadStartDeg + frac * spreadSpanDeg + jitter) * Math.PI / 180.0;
            double lenScale = 0.65 + 0.50 * Math.Abs(Math.Sin(i * 9.7 + 1.3));
            double r0 = 8.0 + progress * maxLen * 0.48 * lenScale;
            double r1 = r0 + (1.0 - progress * 0.45) * maxLen * 0.58 * lenScale;
            var p0 = new PointF((float)(cx + Math.Cos(ang) * r0), (float)(cy + Math.Sin(ang) * r0));
            var p1 = new PointF((float)(cx + Math.Cos(ang) * r1), (float)(cy + Math.Sin(ang) * r1));
            float w = (float)Math.Max(1.2, (1.0 - progress * 0.6) * 4.2);
            using (var penGlow = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.45)), c1.R, c1.G, c1.B), w * 2.2f))
            using (var penCore = new Pen(Color.FromArgb(Clamp(alpha), c2.R, c2.G, c2.B), w))
            {
                penGlow.StartCap = LineCap.Round; penGlow.EndCap = LineCap.Round;
                penCore.StartCap = LineCap.Round; penCore.EndCap = LineCap.Round;
                g.DrawLine(penGlow, p0, p1);
                g.DrawLine(penCore, p0, p1);
            }
        }
    }

    private static void DrawStarFlash(Graphics g, double cx, double cy, double rLong, double rShort, double rotDeg, Color col, int alpha)
    {
        if (alpha <= 3 || rLong < 2.0) return;
        int ptsCount = 8;
        PointF[] pts = new PointF[ptsCount];
        for (int i = 0; i < ptsCount; i++)
        {
            double ang = (rotDeg + i * 45.0) * Math.PI / 180.0;
            double r = (i % 2 == 0) ? rLong : rShort;
            pts[i] = new PointF((float)(cx + Math.Cos(ang) * r), (float)(cy + Math.Sin(ang) * r));
        }
        using (var br = new SolidBrush(Color.FromArgb(Clamp(alpha), col.R, col.G, col.B)))
        {
            g.FillPolygon(br, pts);
        }
    }

    private static void DrawSpriteTransformed(Graphics g, Bitmap sprite, double cx, double cy, double targetH, double rotDeg, double scaleX, double scaleY, double pivotFracX, double pivotFracY, float alpha = 1.0f, float goldFlash = 0.0f)
    {
        double baseScale = targetH / (double)sprite.Height;
        double dw = sprite.Width * baseScale * scaleX;
        double dh = sprite.Height * baseScale * scaleY;
        var st = g.Save();
        g.TranslateTransform((float)cx, (float)cy);
        g.RotateTransform((float)rotDeg);
        var dest = new RectangleF((float)(-dw * pivotFracX), (float)(-dh * pivotFracY), (float)dw, (float)dh);
        if (alpha < 0.99f || goldFlash > 0.01f)
        {
            var cm = new ColorMatrix();
            cm.Matrix00 = 1.0f + goldFlash * 0.55f;
            cm.Matrix11 = 1.0f + goldFlash * 0.45f;
            cm.Matrix22 = 1.0f + goldFlash * 0.22f;
            cm.Matrix33 = alpha;
            if (goldFlash > 0.01f)
            {
                cm.Matrix40 = goldFlash * 0.26f;
                cm.Matrix41 = goldFlash * 0.20f;
                cm.Matrix42 = goldFlash * 0.08f;
            }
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

    private delegate void FrameDrawer(Graphics g, int frame, int total, double cx, double cy);

    private static void RenderStrip(string outPath, int frames, int fw, int fh, FrameDrawer drawFrame)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(outPath));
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

    public static void BuildTankBlockSheets(Bitmap tankBase, Bitmap sword, Bitmap shield, string tankDir, string vfxDir, string uiHudDir)
    {
        Color gld  = Color.FromArgb(255, 255, 184, 58);
        Color amb  = Color.FromArgb(255, 255, 134, 40);
        Color hot  = Color.FromArgb(255, 255, 244, 188);
        Color wht  = Color.FromArgb(255, 255, 252, 240);
        Color crm  = Color.FromArgb(255, 255, 76, 84);
        Color cyan = Color.FromArgb(255, 136, 234, 255);

        // =========================================================================
        // 1) Tank — Block Start Sheet.png (4f, 256x256)
        // Smooth transition from idle into locked heavy tower-shield guard stance
        // =========================================================================
        RenderStrip(Path.Combine(tankDir, "Tank — Block Start Sheet.png"), 4, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double ease = SmoothStep(0.0, 1.0, t);
            double lockPop = Math.Sin(t * Math.PI);

            // Ground brace aura
            DrawGlow(g, cx + 6 * ease, cy + 56, 44 + ease * 18, 16 + ease * 6, hot, gld, (int)(ease * 95), (int)(ease * 48));

            // Sword retracts behind back/shoulder as shield takes front stage
            double swX = Lerp(cx + 36, cx - 22, ease);
            double swY = Lerp(cy + 10, cy + 8, ease);
            double swRot = Lerp(-142.0, -168.0, ease);
            DrawSpriteTransformed(g, sword, swX, swY, 114, swRot, 1.0, 1.0, 0.5, 0.22);

            // Knight hunkers slightly lower & wider into braced stance
            double bodyX = Lerp(cx, cx - 8.0, ease);
            double bodyY = Lerp(cy + 4.0, cy + 9.0, ease);
            double bodyRot = Lerp(0.0, 7.5, ease);
            DrawSpriteTransformed(g, tankBase, bodyX, bodyY, 152, bodyRot, 1.0 + ease * 0.04, 1.0 - ease * 0.05, 0.5, 0.5);

            // Bastion Shield sweeps swiftly from left side to centered-front heavy guard!
            double shX = Lerp(cx - 32.0, cx + 24.0, ease);
            double shY = Lerp(cy + 16.0, cy + 12.0, ease) - lockPop * 4.0;
            double shH = Lerp(86.0, 102.0, ease) + lockPop * 4.0;
            double shRot = Lerp(-6.0, 4.0, ease);

            // Activation golden barrier glow behind & around shield
            DrawGlow(g, shX + 6, shY, 36 + ease * 24, 46 + ease * 24, hot, gld, (int)(ease * 165), (int)(ease * 95));
            DrawSpriteTransformed(g, shield, shX, shY, shH, shRot, Lerp(0.92, 1.02, ease), 1.0, 0.5, 0.5, 1.0f, (float)(lockPop * 0.35));

            // Activation barrier crest rim
            if (ease > 0.2)
            {
                DrawHexBarrierArc(g, shX + 4, shY, 34 + ease * 14, 52 + ease * 12, 0.0, gld, hot, (int)(ease * 220), 2.8f);
                if (lockPop > 0.3)
                    DrawStarFlash(g, shX + 12, shY - 6, 18 * lockPop, 5 * lockPop, 22.0, wht, (int)(lockPop * 210));
            }
        });

        // =========================================================================
        // 2) Tank — Block Hold Sheet.png (6f, 256x256, loop)
        // Steady rock-solid braced tower shield guard with pulsing golden Aegis rim
        // =========================================================================
        RenderStrip(Path.Combine(tankDir, "Tank — Block Hold Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double breath = Math.Sin(t * Math.PI * 2.0);
            double pulse = 0.72 + 0.28 * Math.Sin(t * Math.PI * 2.0 + 0.6);

            // Grounded bulwark golden footing aura
            DrawGlow(g, cx + 6, cy + 56, 58, 20, hot, gld, (int)(92 * pulse), (int)(45 * pulse));

            // Broadsword held poised behind shield shoulder
            DrawSpriteTransformed(g, sword, cx - 22, cy + 8 + breath * 1.4, 114, -168.0 + breath * 1.5, 1.0, 1.0, 0.5, 0.22);

            // Hunkered Tank body braced forward
            DrawSpriteTransformed(g, tankBase, cx - 8.0, cy + 9.0 + breath * 1.6, 152, 7.5, 1.04 - breath * 0.012, 0.95 + breath * 0.015, 0.5, 0.5);

            // Raised Giant Bastion Tower Shield locked in front
            double shX = cx + 24.0;
            double shY = cy + 12.0 + breath * 1.8;
            DrawGlow(g, shX + 6, shY, 48 * pulse + 10, 60 * pulse + 10, hot, gld, (int)(135 * pulse), (int)(72 * pulse));
            DrawSpriteTransformed(g, shield, shX, shY, 102.0, 4.0 + breath * 1.0, 1.02, 1.0, 0.5, 0.5, 1.0f, (float)(0.08 * pulse));

            // Shimmering Aegis guard barrier arc in front of the shield
            DrawHexBarrierArc(g, shX + 5, shY, 46, 62, 0.0, gld, hot, (int)(155 + 60 * pulse), 2.4f);
            // Subtle crest gem glint
            DrawStarFlash(g, shX + 2, shY + 6, 9 * pulse, 2.5 * pulse, t * 90.0, wht, (int)(145 * pulse));
        });

        // =========================================================================
        // 3) Tank — Block Walk Sheet.png (8f, 256x256, loop)
        // Heavy armored shielded march (advancing slowly behind raised tower shield)
        // =========================================================================
        RenderStrip(Path.Combine(tankDir, "Tank — Block Walk Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)n;
            double stride = Math.Sin(t * Math.PI * 2.0);
            double stepBob = Math.Abs(stride) * 4.2;
            double pulse = 0.78 + 0.22 * Math.Cos(t * Math.PI * 2.0);

            DrawGlow(g, cx + 6, cy + 57, 56, 18, hot, gld, 80, 38);

            // Sword braced tight behind
            DrawSpriteTransformed(g, sword, cx - 22 - stride * 3.0, cy + 8 - stepBob * 0.7, 114, -168.0 - stride * 4.0, 1.0, 1.0, 0.5, 0.22);

            // Heavy crouched march
            DrawSpriteTransformed(g, tankBase, cx - 8.0 + stride * 2.5, cy + 9.5 - stepBob, 152, 8.5 + stride * 2.8, 1.04, 0.94 + Math.Abs(stride) * 0.025, 0.5, 0.5);

            // Tower Shield held unwaveringly forward with subtle heavy carry rhythm
            double shX = cx + 25.0 + stride * 2.0;
            double shY = cy + 12.0 - stepBob * 0.65;
            DrawGlow(g, shX + 6, shY, 48, 58, hot, gld, (int)(120 * pulse), (int)(62 * pulse));
            DrawSpriteTransformed(g, shield, shX, shY, 102.0, 5.0 + stride * 2.2, 1.02, 1.0, 0.5, 0.5, 1.0f, 0.06f);
            DrawHexBarrierArc(g, shX + 5, shY, 46, 61, 0.0, gld, hot, (int)(165 * pulse), 2.3f);
        });

        // =========================================================================
        // 4) Tank — Block Impact Sheet.png (6f, 256x256, non-loop)
        // Absorbs enemy strike on the Bastion Shield with golden shockwave & sparks!
        // =========================================================================
        RenderStrip(Path.Combine(tankDir, "Tank — Block Impact Sheet.png"), 6, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double recoil = Math.Sin(Clamp01(t / 0.72) * Math.PI) * (1.0 - t * 0.35);
            double flash = Math.Pow(1.0 - t, 1.5);
            double ringP = SmoothStep(0.0, 0.85, t);

            // Ground shock footing flash
            DrawGlow(g, cx + 4, cy + 56, 62 + ringP * 20, 22 + ringP * 8, wht, gld, (int)(flash * 190), (int)(flash * 105));

            // Sword jolts slightly backward on absorption
            DrawSpriteTransformed(g, sword, cx - 22 - recoil * 9.0, cy + 8 + recoil * 2.0, 114, -168.0 - recoil * 12.0, 1.0, 1.0, 0.5, 0.22);

            // Knight braces hard against recoil
            DrawSpriteTransformed(g, tankBase, cx - 8.0 - recoil * 11.0, cy + 9.0 + recoil * 3.0, 152, 7.5 - recoil * 11.0, 1.04 - recoil * 0.04, 0.95 + recoil * 0.04, 0.5, 0.5, 1.0f, (float)(flash * 0.35));

            // Bastion Shield takes the blow head-on, flaring blazing gold!
            double shX = cx + 24.0 - recoil * 9.0;
            double shY = cy + 12.0 + recoil * 1.5;
            DrawGlow(g, shX + 10, shY, 46 + ringP * 38, 56 + ringP * 42, wht, gld, (int)(225 * flash + 60), (int)(145 * flash + 35));
            DrawSpriteTransformed(g, shield, shX, shY, 104.0 + flash * 8.0, 4.0 - recoil * 10.0, 1.02 + flash * 0.06, 1.0 - flash * 0.03, 0.5, 0.5, 1.0f, (float)(flash * 0.75));

            // Expanding golden deflection shock-arcs & sparks off front of shield
            DrawArcSmear(g, shX - 6, shY, 40 + ringP * 38, 22 * (1.0 - t * 0.55) + 4, -76, 152, amb, hot, (int)((1.0 - t * 0.72) * 250));
            DrawHexBarrierArc(g, shX + 8, shY, 42 + ringP * 30, 58 + ringP * 26, 0.0, gld, wht, (int)((1.0 - t * 0.75) * 245), 3.6f);
            DrawSparkBurst(g, shX + 18, shY, t, 54.0, 9, gld, wht, (int)((1.0 - t * 0.80) * 245), -78.0, 156.0);
            if (flash > 0.25)
                DrawStarFlash(g, shX + 18, shY, 34 * flash, 9 * flash, t * 45.0, wht, (int)(flash * 255));
        });

        // =========================================================================
        // 5) Tank Shield Block Impact VFX Sheet.png (8f, 256x256)
        // World-space directional golden bulwark deflection burst
        // =========================================================================
        RenderStrip(Path.Combine(vfxDir, "Tank Shield Block Impact VFX Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double ease = SmoothStep(0.0, 0.85, t);
            double fade = t < 0.22 ? SmoothStep(0.0, 0.22, t) : (1.0 - SmoothStep(0.28, 1.0, t));
            double flash = Math.Pow(1.0 - t, 1.7);

            // Core deflection luminescence
            DrawGlow(g, cx + 10, cy, 28 + ease * 64, 42 + ease * 68, wht, gld, (int)(flash * 240), (int)(fade * 165));

            // Curved golden barrier wall ripple facing forward (+X)
            DrawHexBarrierArc(g, cx - 10 + ease * 14, cy, 34 + ease * 58, 56 + ease * 56, 0.0, gld, hot, (int)(fade * 250), (float)(4.8 - ease * 2.6));
            DrawArcSmear(g, cx - 18, cy, 42 + ease * 64, 24 * (1.0 - t * 0.6) + 3, -78, 156, amb, hot, (int)(fade * 245));
            DrawArcSmear(g, cx - 26, cy, 28 + ease * 46, 14 * (1.0 - t * 0.65) + 2, -62, 124, gld, wht, (int)(fade * 215));

            // Flying metallic golden sparks
            DrawSparkBurst(g, cx + 8, cy, t, 86.0, 12, amb, wht, (int)(fade * 250), -85.0, 170.0);

            // Crisp star flash at contact center
            if (flash > 0.12)
            {
                DrawStarFlash(g, cx + 14, cy, 52 * flash + 8, 12 * flash + 2, 15.0 + t * 50.0, wht, (int)(flash * 255));
                DrawStarFlash(g, cx + 14, cy, 38 * flash + 6, 8 * flash + 2, 60.0 + t * 50.0, hot, (int)(flash * 225));
            }
        });

        // =========================================================================
        // 6) Tank Shield Perfect Parry VFX Sheet.png (10f, 256x256)
        // Radiant 360-degree golden Aegis counter-shockwave + rune starburst
        // =========================================================================
        RenderStrip(Path.Combine(vfxDir, "Tank Shield Perfect Parry VFX Sheet.png"), 10, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double ease = SmoothStep(0.0, 0.90, t);
            double fade = t < 0.18 ? SmoothStep(0.0, 0.18, t) : (1.0 - SmoothStep(0.32, 1.0, t));
            double flash = Math.Pow(1.0 - t, 1.5);

            // Radiant golden-white core flash
            DrawGlow(g, cx, cy, 36 + ease * 88, 36 + ease * 88, wht, gld, (int)(flash * 250), (int)(fade * 175));

            // Expanding concentric Aegis shock rings
            double rOuter = 24.0 + ease * 94.0;
            double rInner = 16.0 + ease * 68.0;
            using (var pGlow = new Pen(Color.FromArgb(Clamp((int)(fade * 115)), amb.R, amb.G, amb.B), (float)(14.0 * (1.0 - t * 0.55) + 2.0)))
            using (var pMain = new Pen(Color.FromArgb(Clamp((int)(fade * 245)), gld.R, gld.G, gld.B), (float)(5.2 * (1.0 - t * 0.5) + 1.4)))
            using (var pHot  = new Pen(Color.FromArgb(Clamp((int)(fade * 255)), wht.R, wht.G, wht.B), (float)(2.4 * (1.0 - t * 0.4) + 0.8)))
            {
                g.DrawEllipse(pGlow, (float)(cx - rOuter), (float)(cy - rOuter), (float)(rOuter * 2), (float)(rOuter * 2));
                g.DrawEllipse(pMain, (float)(cx - rOuter), (float)(cy - rOuter), (float)(rOuter * 2), (float)(rOuter * 2));
                g.DrawEllipse(pHot,  (float)(cx - rInner), (float)(cy - rInner), (float)(rInner * 2), (float)(rInner * 2));
            }

            // Rotating octagonal golden citadel sigil
            int sides = 8;
            PointF[] oct = new PointF[sides];
            double rSigil = 22.0 + ease * 74.0;
            double rot = t * 1.1;
            for (int i = 0; i < sides; i++)
            {
                double a = rot + i * (Math.PI * 2.0 / sides);
                oct[i] = new PointF((float)(cx + Math.Cos(a) * rSigil), (float)(cy + Math.Sin(a) * rSigil));
            }
            using (var pOct = new Pen(Color.FromArgb(Clamp((int)(fade * 215)), hot.R, hot.G, hot.B), 2.4f))
            {
                g.DrawPolygon(pOct, oct);
            }

            // Twin sweeping parry arcs & 360 spark rays
            DrawArcSmear(g, cx, cy, 34 + ease * 62, 20 * (1.0 - t * 0.5) + 3, -90 + t * 90, 150, gld, wht, (int)(fade * 230));
            DrawArcSmear(g, cx, cy, 34 + ease * 62, 20 * (1.0 - t * 0.5) + 3, 90 + t * 90, 150, cyan, wht, (int)(fade * 175));
            DrawSparkBurst(g, cx, cy, t, 102.0, 16, gld, wht, (int)(fade * 245), 0.0, 360.0);

            if (flash > 0.1)
            {
                DrawStarFlash(g, cx, cy, 78 * flash + 10, 14 * flash + 2, t * 40.0, wht, (int)(flash * 255));
            }
        });

        // =========================================================================
        // 7) Tank Shield Guard Break VFX Sheet.png (8f, 256x256)
        // Shattering crimson-amber barrier shards when Guard Stamina breaks
        // =========================================================================
        RenderStrip(Path.Combine(vfxDir, "Tank Shield Guard Break VFX Sheet.png"), 8, 256, 256, (g, f, n, cx, cy) => {
            double t = f / (double)(n - 1);
            double ease = SmoothStep(0.0, 0.9, t);
            double fade = 1.0 - SmoothStep(0.35, 1.0, t);
            double flash = Math.Pow(1.0 - t, 1.8);

            DrawGlow(g, cx, cy, 32 + ease * 68, 32 + ease * 68, hot, crm, (int)(flash * 220), (int)(fade * 145));

            // Shattering polygonal barrier shards flying outward
            int shardCount = 10;
            for (int i = 0; i < shardCount; i++)
            {
                double baseAng = (i * 36.0 + Math.Sin(i * 5.3) * 11.0) * Math.PI / 180.0;
                double dist = 16.0 + ease * (72.0 + (i % 3) * 18.0);
                double sx = cx + Math.Cos(baseAng) * dist;
                double sy = cy + Math.Sin(baseAng) * dist;
                double sz = (12.0 + (i % 3) * 5.0) * (1.0 - t * 0.35);
                double sRot = baseAng + t * (i % 2 == 0 ? 2.4 : -2.4);

                PointF[] tri = new PointF[4];
                for (int k = 0; k < 4; k++)
                {
                    double ka = sRot + k * (Math.PI * 0.5) + (k % 2 == 0 ? 0.2 : -0.2);
                    double kr = sz * (k % 2 == 0 ? 1.15 : 0.55);
                    tri[k] = new PointF((float)(sx + Math.Cos(ka) * kr), (float)(sy + Math.Sin(ka) * kr));
                }
                Color shardFill = (i % 2 == 0)
                    ? Color.FromArgb(Clamp((int)(fade * 225)), crm.R, crm.G, crm.B)
                    : Color.FromArgb(Clamp((int)(fade * 235)), gld.R, gld.G, gld.B);
                using (var br = new SolidBrush(shardFill))
                using (var pen = new Pen(Color.FromArgb(Clamp((int)(fade * 250)), hot.R, hot.G, hot.B), 1.8f))
                {
                    g.FillPolygon(br, tri);
                    g.DrawPolygon(pen, tri);
                }
            }

            // Jagged crack lines radiating from center on early frames
            if (t < 0.65)
            {
                double cf = 1.0 - t / 0.65;
                using (var pCrack = new Pen(Color.FromArgb(Clamp((int)(cf * 245)), wht.R, wht.G, wht.B), 2.6f))
                {
                    for (int i = 0; i < 6; i++)
                    {
                        double a = (i * 60.0 + 18.0) * Math.PI / 180.0;
                        double rMid = 26.0 + ease * 24.0;
                        double rEnd = 52.0 + ease * 36.0;
                        var p0 = new PointF((float)cx, (float)cy);
                        var p1 = new PointF((float)(cx + Math.Cos(a + 0.14) * rMid), (float)(cy + Math.Sin(a + 0.14) * rMid));
                        var p2 = new PointF((float)(cx + Math.Cos(a - 0.08) * rEnd), (float)(cy + Math.Sin(a - 0.08) * rEnd));
                        g.DrawLines(pCrack, new PointF[] { p0, p1, p2 });
                    }
                }
            }
        });

        // =========================================================================
        // 8) Hud Block Button.png (256x256)
        // Gothic spiked-iron circular action medallion with golden Bastion Shield crest
        // matching Asset 45 — Mobile action buttons.png
        // =========================================================================
        Directory.CreateDirectory(uiHudDir);
        string btnPath = Path.Combine(uiHudDir, "Hud Block Button.png");
        using (var bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.Clear(Color.Transparent);

            double cx = 128.0, cy = 128.0;

            // Subtle dark outer drop shadow
            DrawGlow(g, cx, cy, 118, 118, Color.FromArgb(255, 8, 5, 10), Color.FromArgb(255, 14, 8, 14), 160, 80);

            // 12 gothic iron outer spikes around rim
            for (int i = 0; i < 12; i++)
            {
                double ang = i * 30.0 * Math.PI / 180.0;
                bool major = (i % 3 == 0);
                double rBase = 98.0;
                double rTip = major ? 122.0 : 112.0;
                double halfW = major ? 0.14 : 0.09;
                PointF[] spike = new PointF[] {
                    new PointF((float)(cx + Math.Cos(ang - halfW) * rBase), (float)(cy + Math.Sin(ang - halfW) * rBase)),
                    new PointF((float)(cx + Math.Cos(ang) * rTip),          (float)(cy + Math.Sin(ang) * rTip)),
                    new PointF((float)(cx + Math.Cos(ang + halfW) * rBase), (float)(cy + Math.Sin(ang + halfW) * rBase)),
                };
                using (var br = new SolidBrush(Color.FromArgb(255, 76, 66, 78)))
                using (var pen = new Pen(Color.FromArgb(255, 18, 12, 20), 3.0f))
                {
                    g.FillPolygon(br, spike);
                    g.DrawPolygon(pen, spike);
                }
            }

            // Outer heavy wrought-iron forged ring
            using (var ringBr = new LinearGradientBrush(new RectangleF(24, 24, 208, 208),
                Color.FromArgb(255, 116, 98, 104), Color.FromArgb(255, 42, 34, 44), 55f))
            {
                g.FillEllipse(ringBr, 24f, 24f, 208f, 208f);
            }
            using (var outerOutline = new Pen(Color.FromArgb(255, 16, 10, 16), 4.5f))
                g.DrawEllipse(outerOutline, 24f, 24f, 208f, 208f);

            // Inner beveled gold trim ring
            using (var goldTrim = new Pen(Color.FromArgb(230, 232, 178, 72), 4.0f))
                g.DrawEllipse(goldTrim, 38f, 38f, 180f, 180f);

            // Deep obsidian-crimson medallion core
            using (var innerPath = new GraphicsPath())
            {
                innerPath.AddEllipse(42f, 42f, 172f, 172f);
                using (var pgb = new PathGradientBrush(innerPath))
                {
                    pgb.CenterColor = Color.FromArgb(255, 58, 36, 42);
                    pgb.SurroundColors = new Color[] { Color.FromArgb(255, 20, 14, 22) };
                    g.FillPath(pgb, innerPath);
                }
            }

            // Golden energy aura swirls inside medallion
            DrawGlow(g, cx, cy, 74, 74, gld, amb, 125, 55);
            DrawArcSmear(g, cx, cy, 68, 7.0, -50, 130, amb, gld, 170);
            DrawArcSmear(g, cx, cy, 68, 7.0, 140, 110, gld, hot, 150);

            // Bastion Shield centerpiece (scaled crisply inside the medallion)
            DrawSpriteTransformed(g, shield, cx, cy - 2.0, 128.0, 0.0, 1.0, 1.0, 0.5, 0.5, 1.0f, 0.12f);

            // 4 cardinal glowing amber-gold faceted gems (N, E, S, W) matching Asset 45 style
            double[] cardAngles = { -90.0, 0.0, 90.0, 180.0 };
            foreach (double deg in cardAngles)
            {
                double a = deg * Math.PI / 180.0;
                double gx = cx + Math.Cos(a) * 102.0;
                double gy = cy + Math.Sin(a) * 102.0;
                PointF[] gem = new PointF[] {
                    new PointF((float)gx, (float)(gy - 13.0)),
                    new PointF((float)(gx + 10.0), (float)gy),
                    new PointF((float)gx, (float)(gy + 13.0)),
                    new PointF((float)(gx - 10.0), (float)gy),
                };
                using (var br = new LinearGradientBrush(new RectangleF((float)(gx - 10), (float)(gy - 13), 20, 26),
                    Color.FromArgb(255, 255, 232, 128), Color.FromArgb(255, 214, 112, 24), 90f))
                using (var pen = new Pen(Color.FromArgb(255, 24, 14, 18), 2.2f))
                {
                    g.FillPolygon(br, gem);
                    g.DrawPolygon(pen, gem);
                }
                DrawStarFlash(g, gx, gy - 2, 5.5, 1.8, 0.0, wht, 210);
            }

            bmp.Save(btnPath, ImageFormat.Png);
        }

        // =========================================================================
        // 9) Hud Shield Stamina Icon.png (64x64)
        // Clean golden tower-shield icon for Tank Guard Stamina HUD bar
        // =========================================================================
        string iconPath = Path.Combine(uiHudDir, "Hud Shield Stamina Icon.png");
        using (var bmp = new Bitmap(64, 64, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.Clear(Color.Transparent);

            DrawGlow(g, 32, 32, 28, 28, hot, gld, 130, 65);
            DrawSpriteTransformed(g, shield, 32.0, 32.0, 54.0, 0.0, 1.0, 1.0, 0.5, 0.5, 1.0f, 0.14f);
            bmp.Save(iconPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies System.Drawing

$projRoot  = Split-Path -Parent $PSScriptRoot
$tankDir   = Join-Path $projRoot 'ASSETS\PLAYER ASSETS\Tank'
$weaponDir = Join-Path $projRoot 'ASSETS\WEAPON ASSETS'
$vfxDir    = Join-Path $projRoot 'ASSETS\VISUAL EFFECTS ASSETS'
$uiHudDir  = Join-Path $projRoot 'ASSETS\UI ASSETS\HUD'

$tankBasePath = Join-Path $tankDir   'Tank — Base.png'
$swordPath    = Join-Path $weaponDir 'Asset 18 — Vanguard Broadsword.png'
$shieldPath   = Join-Path $weaponDir 'Asset 19 — Bastion Shield.png'

foreach ($req in @($tankBasePath, $swordPath, $shieldPath)) {
    if (-not (Test-Path $req)) {
        throw "Required base sprite not found: $req"
    }
}

$tankBmp   = New-Object System.Drawing.Bitmap($tankBasePath)
$swordBmp  = New-Object System.Drawing.Bitmap($swordPath)
$shieldBmp = New-Object System.Drawing.Bitmap($shieldPath)

try {
    [TankBlockAssetGenerator]::BuildTankBlockSheets($tankBmp, $swordBmp, $shieldBmp, $tankDir, $vfxDir, $uiHudDir)
} finally {
    $tankBmp.Dispose()
    $swordBmp.Dispose()
    $shieldBmp.Dispose()
}

Write-Output 'TANK_BLOCK_ASSETS_GENERATED_OK'
