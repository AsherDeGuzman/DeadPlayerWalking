# AAA Flashy Multi-Layered Roguelike VFX Generator (Compiled C# + GDI+)
# Generates silky-smooth 16-frame, strictly frame-clipped, volumetric multi-layered VFX strips for:
# - All 48 Player Class Skills (48 x 16 frames @ 256x256)
# - All 10 Mini-Boss Skills (10 x 16 frames @ 256-384px cells)
# - Both Regular Mob Skills (2 x 16 frames @ 256px cells)
# Total: 60 sheets (960 frames) — Hades / Dead Cells flashy dark-fantasy roguelike depth!

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$csharpCode = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class FlashyVfxRenderer
{
    private static int Clamp(int v) { return v < 0 ? 0 : (v > 255 ? 255 : v); }
    private static double Clamp01(double v) { return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v); }
    private static double EaseOutExpo(double t) { return t >= 1.0 ? 1.0 : 1.0 - Math.Pow(2.0, -7.5 * Clamp01(t)); }
    private static double EaseOutCubic(double t) { return 1.0 - Math.Pow(1.0 - Clamp01(t), 3.0); }
    private static double EaseInQuad(double t) { double u = Clamp01(t); return u * u; }
    private static double SmoothStep(double edge0, double edge1, double x)
    {
        double t = Clamp01((x - edge0) / (edge1 - edge0));
        return t * t * (3.0 - 2.0 * t);
    }

    private static Color Hex(string hex, int a = 255)
    {
        hex = hex.TrimStart('#');
        int r = Convert.ToInt32(hex.Substring(0, 2), 16);
        int g = Convert.ToInt32(hex.Substring(2, 2), 16);
        int b = Convert.ToInt32(hex.Substring(4, 2), 16);
        return Color.FromArgb(Clamp(a), r, g, b);
    }

    private static Color Darken(Color c, double factor, int a)
    {
        return Color.FromArgb(Clamp(a), Clamp((int)(c.R * factor)), Clamp((int)(c.G * factor)), Clamp((int)(c.B * factor)));
    }

    private static Color Mix(Color c1, Color c2, double t, int a)
    {
        double u = Clamp01(t);
        return Color.FromArgb(
            Clamp(a),
            Clamp((int)(c1.R + (c2.R - c1.R) * u)),
            Clamp((int)(c1.G + (c2.G - c1.G) * u)),
            Clamp((int)(c1.B + (c2.B - c1.B) * u))
        );
    }

    // 4-stop smooth radial volumetric glow (transparent edge -> rich colored halo -> luminous body -> hot core)
    private static void DrawVolumetricGlow(Graphics g, double cx, double cy, double rx, double ry, Color core, Color mid, int aCore, int aMid)
    {
        if (rx < 2.0 || ry < 2.0 || (aCore <= 1 && aMid <= 1)) return;
        using (var path = new GraphicsPath())
        {
            path.AddEllipse((float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            using (var br = new PathGradientBrush(path))
            {
                var cb = new ColorBlend(4);
                cb.Positions = new float[] { 0.0f, 0.35f, 0.74f, 1.0f };
                cb.Colors = new Color[] {
                    Color.FromArgb(0, mid.R, mid.G, mid.B),
                    Color.FromArgb(Clamp((int)(aMid * 0.55)), mid.R, mid.G, mid.B),
                    Color.FromArgb(Clamp(aMid), Mix(mid, core, 0.45, 255).R, Mix(mid, core, 0.45, 255).G, Mix(mid, core, 0.45, 255).B),
                    Color.FromArgb(Clamp(aCore), core.R, core.G, core.B)
                };
                br.InterpolationColors = cb;
                g.FillEllipse(br, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            }
        }
    }

    // Dark atmospheric scorch/contrast shadow under bright VFX so bright cores POP with 3D depth!
    private static void DrawContrastShadow(Graphics g, double cx, double cy, double rx, double ry, Color tint, int alpha)
    {
        if (rx < 3.0 || ry < 3.0 || alpha <= 2) return;
        Color deep = Darken(tint, 0.14, alpha);
        Color outer = Darken(tint, 0.08, (int)(alpha * 0.55));
        DrawVolumetricGlow(g, cx, cy, rx, ry, deep, outer, alpha, (int)(alpha * 0.52));
    }

    // Billowing volumetric energy/flame/smoke clouds with dark undersides & glowing rim cores
    private static void DrawVolumetricPlumes(Graphics g, double cx, double cy, double spread, double t, int count, int seed, Color deepCol, Color midCol, Color hotCol, double alphaScale, double ySquash = 0.74, bool riseUp = true)
    {
        for (int i = 0; i < count; i++)
        {
            double ang = (i * 2.399963) + seed * 0.83 + t * 0.55;
            double frac = 0.25 + 0.75 * (((i * 37 + seed * 19) % 100) / 100.0);
            double dist = spread * frac * EaseOutCubic(t);
            double rise = riseUp ? (10.0 + (i % 5) * 9.0) * t : 0.0;
            double px = cx + Math.Cos(ang) * dist;
            double py = cy + Math.Sin(ang) * dist * ySquash - rise;
            double rad = (16.0 + (i % 4) * 9.5) * (0.55 + t * 0.85);
            double life = Math.Sin(Clamp01(t) * Math.PI);
            // Dark smoke depth puff behind
            DrawVolumetricGlow(g, px, py + rad * 0.18, rad * 1.15, rad * 0.98, deepCol, Darken(deepCol, 0.35, 255), Clamp((int)(135.0 * life * alphaScale)), Clamp((int)(70.0 * life * alphaScale)));
            // Bright lit energy highlight on upper-inner face
            DrawVolumetricGlow(g, px, py - rad * 0.14, rad * 0.78, rad * 0.72, hotCol, midCol, Clamp((int)(120.0 * life * alphaScale)), Clamp((int)(80.0 * life * alphaScale)));
        }
    }

    // Smooth soft-bloomed tapered energy flare (ZERO harsh black outlines — luminous light!)
    private static void DrawLuminousRay(Graphics g, double x1, double y1, double x2, double y2, double halfW, Color c1, Color c2, int alpha)
    {
        double dx = x2 - x1, dy = y2 - y1;
        double len = Math.Sqrt(dx * dx + dy * dy);
        if (len < 3.0 || halfW < 0.8 || alpha <= 2) return;
        double nx = -dy / len, ny = dx / len;
        double mx = (x1 + x2) * 0.5, my = (y1 + y2) * 0.5;

        double[] wScales = { 2.35, 1.35, 0.72, 0.30 };
        double[] alphas  = { 0.24, 0.62, 0.92, 1.00 };
        Color[] cols = {
            c1,
            c1,
            Mix(c1, c2, 0.65, 255),
            Color.FromArgb(255, 255, 252, 246)
        };
        double[] trim = { 0.0, 0.03, 0.08, 0.14 };

        for (int p = 0; p < 4; p++)
        {
            int pa = Clamp((int)(alpha * alphas[p]));
            if (pa <= 2) continue;
            double hw = halfW * wScales[p];
            double tr = trim[p];
            var pStart = new PointF((float)(x1 + dx * tr), (float)(y1 + dy * tr));
            var pEnd   = new PointF((float)(x2 - dx * tr), (float)(y2 - dy * tr));
            var pts = new PointF[] {
                pStart,
                new PointF((float)(mx + nx * hw), (float)(my + ny * hw)),
                pEnd,
                new PointF((float)(mx - nx * hw), (float)(my - ny * hw))
            };
            using (var br = new LinearGradientBrush(pStart, pEnd, Color.FromArgb(0, cols[p]), Color.FromArgb(0, cols[p])))
            {
                var cb = new ColorBlend(5);
                cb.Positions = new float[] { 0.0f, 0.22f, 0.5f, 0.78f, 1.0f };
                cb.Colors = new Color[] {
                    Color.FromArgb(0, cols[p]),
                    Color.FromArgb((int)(pa * 0.85), cols[p]),
                    Color.FromArgb(pa, cols[p]),
                    Color.FromArgb((int)(pa * 0.85), cols[p]),
                    Color.FromArgb(0, cols[p])
                };
                br.InterpolationColors = cb;
                g.FillPolygon(br, pts);
            }
        }
    }

    // Painterly multi-pass glowing anime/roguelike crescent smear with trailing wisps & white-hot leading razor!
    private static void DrawLayeredCrescent(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color c1, Color c2, double env, double alphaScale = 1.0, int seed = 1)
    {
        int a = Clamp((int)(250.0 * env * alphaScale));
        if (a <= 2 || thick < 2.0 || rad < 6.0) return;

        // Pass 1: Wide diffused outer bloom halo
        DrawCrescentPass(g, cx, cy, rad + 1.0, thick * 1.95, startDeg - 8.0, sweepDeg + 16.0, Color.FromArgb(Clamp((int)(a * 0.24)), c1.R, c1.G, c1.B), 1.0);
        // Pass 2: Deep rich contrast shadow rim on inner trailing edge (creates dramatic Hades-style depth!)
        DrawCrescentPass(g, cx, cy, rad - thick * 0.26, thick * 1.12, startDeg - 4.0, sweepDeg + 6.0, Darken(c1, 0.28, (int)(a * 0.65)), 0.85);
        // Pass 3: Vibrant saturated main energy wave
        DrawCrescentPass(g, cx, cy, rad + thick * 0.04, thick * 1.08, startDeg - 2.0, sweepDeg + 4.0, Color.FromArgb(Clamp((int)(a * 0.88)), c1.R, c1.G, c1.B), 0.78);
        // Pass 4: Hot luminous upper body shifted forward
        DrawCrescentPass(g, cx, cy, rad + thick * 0.16, thick * 0.64, startDeg + 5.0, sweepDeg - 10.0, Mix(c1, c2, 0.62, a), 0.70);
        // Pass 5: White-hot razor specular ridge at the leading cutting edge
        DrawCrescentPass(g, cx, cy, rad + thick * 0.28, thick * 0.24, startDeg + 12.0, sweepDeg - 24.0, Color.FromArgb(a, 255, 252, 246), 0.62);

        // Pass 6: Dynamic energy ribbon streaks & wispy trailing sparks along the arc!
        for (int k = 0; k < 5; k++)
        {
            double frac = 0.15 + k * 0.18;
            double angDeg = startDeg + sweepDeg * frac;
            double subSweep = sweepDeg * (0.18 + (k % 2) * 0.08);
            double rOff = rad - thick * (0.18 + (k % 3) * 0.22);
            DrawCrescentPass(g, cx, cy, rOff, thick * 0.18, angDeg - subSweep * 0.5, subSweep, Mix(c2, Color.White, 0.5, Clamp((int)(a * 0.68))), 0.6);
        }
    }

    private static void DrawCrescentPass(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color fillCol, double power)
    {
        if (fillCol.A <= 2) return;
        int steps = 30;
        var poly = new PointF[(steps + 1) * 2];
        for (int i = 0; i <= steps; i++)
        {
            double u = i / (double)steps;
            double ang = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            // Asymmetric roguelike smear taper: sharper trailing tail, fuller sweeping head
            double taper = Math.Pow(Math.Sin(u * Math.PI), power) * (0.72 + 0.38 * u);
            double rOut = rad + thick * 0.44 * taper;
            double rIn  = Math.Max(2.0, rad - thick * 0.82 * taper);
            poly[i] = new PointF((float)(cx + Math.Cos(ang) * rOut), (float)(cy + Math.Sin(ang) * rOut));
            poly[(steps + 1) * 2 - 1 - i] = new PointF((float)(cx + Math.Cos(ang) * rIn), (float)(cy + Math.Sin(ang) * rIn));
        }
        using (var br = new SolidBrush(fillCol))
            g.FillPolygon(br, poly);
    }

    // Layered glowing 3D perspective runic sigil with smooth double bloom, inner dark contrast & pulsing glyphs
    private static void DrawLayeredSigil(Graphics g, double cx, double cy, double rx, double ry, double rot, int ptsCount, Color c1, Color c2, int alpha)
    {
        if (rx < 4.0 || ry < 4.0 || alpha <= 2) return;
        DrawContrastShadow(g, cx, cy, rx * 1.24, ry * 1.24, c1, (int)(alpha * 0.62));
        DrawVolumetricGlow(g, cx, cy, rx * 1.12, ry * 1.12, c2, c1, (int)(alpha * 0.44), (int)(alpha * 0.28));

        using (var pGlow  = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.26)), c1.R, c1.G, c1.B), 14.0f))
        using (var pBloom = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.56)), c1.R, c1.G, c1.B), 6.5f))
        using (var pMain  = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.94)), Mix(c1, c2, 0.35, 255).R, Mix(c1, c2, 0.35, 255).G, Mix(c1, c2, 0.35, 255).B), 2.8f))
        using (var pHot   = new Pen(Color.FromArgb(alpha, 255, 252, 245), 1.4f))
        {
            g.DrawEllipse(pGlow,  (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pBloom, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pMain,  (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pHot,   (float)(cx - rx * 0.87), (float)(cy - ry * 0.87), (float)(rx * 1.74), (float)(ry * 1.74));

            for (int i = 0; i < ptsCount; i++)
            {
                double a1 = rot + (i * 2.0 * Math.PI / ptsCount);
                double a2 = rot + (((i + 2) % ptsCount) * 2.0 * Math.PI / ptsCount);
                var pA = new PointF((float)(cx + Math.Cos(a1) * rx * 0.86), (float)(cy + Math.Sin(a1) * ry * 0.86));
                var pB = new PointF((float)(cx + Math.Cos(a2) * rx * 0.86), (float)(cy + Math.Sin(a2) * ry * 0.86));
                g.DrawLine(pBloom, pA, pB);
                g.DrawLine(pHot, pA, pB);
            }
            for (int k = 0; k < 12; k++)
            {
                double a = rot + k * Math.PI / 6.0;
                double outerF = (k % 2 == 0) ? 1.12 : 1.04;
                g.DrawLine(pBloom,
                    (float)(cx + Math.Cos(a) * rx * 0.80), (float)(cy + Math.Sin(a) * ry * 0.80),
                    (float)(cx + Math.Cos(a) * rx * outerF), (float)(cy + Math.Sin(a) * ry * outerF));
                g.DrawLine(pHot,
                    (float)(cx + Math.Cos(a) * rx * 0.82), (float)(cy + Math.Sin(a) * ry * 0.82),
                    (float)(cx + Math.Cos(a) * rx * outerF), (float)(cy + Math.Sin(a) * ry * outerF));
            }
        }
    }

    // Smooth cylindrical volumetric light beam (HORIZONTAL bell-curve gradient — ZERO hard stripes!) + swirling ribbons
    private static void DrawVolumetricBeam(Graphics g, double cx, double topY, double botY, double halfW, double t, Color c1, Color c2, int alpha, int seed)
    {
        if (halfW < 3.0 || alpha <= 2 || botY <= topY + 4.0) return;
        double h = botY - topY;
        float xL = (float)(cx - halfW * 1.85);
        float xR = (float)(cx + halfW * 1.85);
        float wTot = xR - xL;

        // Horizontal bell-curve gradient so beam edges melt seamlessly into air with a glowing cylindrical core!
        using (var br = new LinearGradientBrush(new PointF(xL, (float)topY), new PointF(xR, (float)topY), Color.Transparent, Color.Transparent))
        {
            var cb = new ColorBlend(7);
            cb.Positions = new float[] { 0.0f, 0.22f, 0.38f, 0.50f, 0.62f, 0.78f, 1.0f };
            Color cOut = Color.FromArgb(Clamp((int)(alpha * 0.28)), c1.R, c1.G, c1.B);
            Color cMid = Color.FromArgb(Clamp((int)(alpha * 0.78)), Mix(c1, c2, 0.45, 255).R, Mix(c1, c2, 0.45, 255).G, Mix(c1, c2, 0.45, 255).B);
            Color cCore = Color.FromArgb(Clamp((int)(alpha * 0.96)), 255, 252, 245);
            cb.Colors = new Color[] { Color.FromArgb(0, c1), cOut, cMid, cCore, cMid, cOut, Color.FromArgb(0, c1) };
            br.InterpolationColors = cb;
            g.FillRectangle(br, xL, (float)topY, wTot, (float)h);
        }

        // Soft volumetric base flare & upper fade veil
        DrawVolumetricGlow(g, cx, botY - 8.0, halfW * 1.65, halfW * 0.85, Color.FromArgb(255, 255, 250, 238), c1, (int)(alpha * 0.85), (int)(alpha * 0.48));

        // 2 smooth helical glowing energy ribbons spiraling around the cylindrical beam!
        for (int strand = 0; strand < 2; strand++)
        {
            int ptsN = 18;
            var pts = new PointF[ptsN];
            for (int i = 0; i < ptsN; i++)
            {
                double u = i / (double)(ptsN - 1);
                double y = botY - u * h * 0.95;
                double phase = u * 7.5 - t * 9.0 + strand * Math.PI + seed;
                double x = cx + Math.Sin(phase) * halfW * (0.78 + 0.25 * (1.0 - u));
                pts[i] = new PointF((float)x, (float)y);
            }
            using (var pGlow = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.38)), c1.R, c1.G, c1.B), 9.0f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            using (var pHot  = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.88)), c2.R, c2.G, c2.B), 2.8f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            {
                g.DrawCurve(pGlow, pts, 0.5f);
                g.DrawCurve(pHot, pts, 0.5f);
            }
        }
    }

    // Lush luminous chromatic lens-flare glint (soft volumetric bloom + tapered anamorphic light rays — NO boxy edges!)
    private static void DrawFlashGlint(Graphics g, double cx, double cy, double rMain, Color c1, Color c2, int alpha)
    {
        if (rMain < 3.0 || alpha <= 2) return;
        DrawVolumetricGlow(g, cx, cy, rMain * 1.75, rMain * 1.75, c2, c1, (int)(alpha * 0.58), (int)(alpha * 0.28));
        DrawVolumetricGlow(g, cx, cy, rMain * 0.72, rMain * 0.72, Color.FromArgb(255, 255, 253, 248), c2, (int)(alpha * 0.92), (int)(alpha * 0.55));
        DrawLuminousRay(g, cx - rMain * 1.55, cy, cx + rMain * 1.55, cy, rMain * 0.13, c1, c2, alpha);
        DrawLuminousRay(g, cx, cy - rMain * 1.25, cx, cy + rMain * 1.25, rMain * 0.11, c1, c2, alpha);
        DrawLuminousRay(g, cx - rMain * 0.78, cy - rMain * 0.78, cx + rMain * 0.78, cy + rMain * 0.78, rMain * 0.065, c2, Color.White, (int)(alpha * 0.82));
        DrawLuminousRay(g, cx - rMain * 0.78, cy + rMain * 0.78, cx + rMain * 0.78, cy - rMain * 0.78, rMain * 0.065, c2, Color.White, (int)(alpha * 0.82));
    }

    // Expanding ground shockwave distortion rings with luminous inner rim & dark outer drop-shadow
    private static void DrawShockwaveRing(Graphics g, double cx, double cy, double rx, double ry, double thick, Color c1, Color c2, int alpha)
    {
        if (rx < 4.0 || ry < 4.0 || alpha <= 2) return;
        using (var pDark  = new Pen(Darken(c1, 0.22, (int)(alpha * 0.55)), (float)(thick * 2.1)))
        using (var pGlow  = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.42)), c1.R, c1.G, c1.B), (float)(thick * 1.65)))
        using (var pMid   = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.90)), Mix(c1, c2, 0.45, 255).R, Mix(c1, c2, 0.45, 255).G, Mix(c1, c2, 0.45, 255).B), (float)(thick * 0.85)))
        using (var pHot   = new Pen(Color.FromArgb(alpha, 255, 252, 245), (float)Math.Max(1.4, thick * 0.34)))
        {
            g.DrawEllipse(pDark, (float)(cx - rx), (float)(cy - ry + 2.0), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pGlow, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pMid,  (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
            g.DrawEllipse(pHot,  (float)(cx - rx), (float)(cy - ry), (float)(rx * 2), (float)(ry * 2));
        }
    }

    // Ballistic 3D rim-lit crystal/blade debris shards + motion-blurred glowing embers + drifting micro-sparks
    private static void DrawBallisticParticles(Graphics g, double cx, double cy, double maxDist, double t, int count, int seed, Color c1, Color c2, double alphaScale, double gravity = 110.0)
    {
        double fade = 1.0 - EaseInQuad(Clamp01((t - 0.12) / 0.88));
        int a = Clamp((int)(248.0 * fade * alphaScale));
        if (a <= 2) return;

        for (int i = 0; i < count; i++)
        {
            double ang = ((i * 137.508 + seed * 31.7) % 360.0) * Math.PI / 180.0;
            double spd = maxDist * (0.38 + 0.62 * (((i * 53 + seed * 17) % 100) / 100.0));
            double u = EaseOutCubic(t);
            double px = cx + Math.Cos(ang) * spd * u;
            double py = cy + Math.Sin(ang) * spd * u * 0.78 - (40.0 + (i % 4) * 18.0) * t + 0.5 * gravity * t * t;
            double prevT = Math.Max(0.0, t - 0.055);
            double prevU = EaseOutCubic(prevT);
            double ox = cx + Math.Cos(ang) * spd * prevU;
            double oy = cy + Math.Sin(ang) * spd * prevU * 0.78 - (40.0 + (i % 4) * 18.0) * prevT + 0.5 * gravity * prevT * prevT;

            if (i % 4 == 0)
            {
                // 3D two-tone faceted crystal/blade shard (lit face + shaded face + bright glint tip!)
                double sSize = (5.0 + (i % 4) * 2.2) * (1.0 - t * 0.42);
                double rot = ang + t * 5.8;
                var tip   = new PointF((float)(px + Math.Cos(rot) * sSize * 1.55), (float)(py + Math.Sin(rot) * sSize * 1.55));
                var left  = new PointF((float)(px + Math.Cos(rot + 2.15) * sSize * 0.75), (float)(py + Math.Sin(rot + 2.15) * sSize * 0.75));
                var right = new PointF((float)(px + Math.Cos(rot - 2.15) * sSize * 0.75), (float)(py + Math.Sin(rot - 2.15) * sSize * 0.75));
                var baseP = new PointF((float)(px - Math.Cos(rot) * sSize * 0.6), (float)(py - Math.Sin(rot) * sSize * 0.6));
                using (var brLit = new SolidBrush(Mix(c2, Color.White, 0.42, a)))
                using (var brShd = new SolidBrush(Darken(c1, 0.55, a)))
                {
                    g.FillPolygon(brLit, new PointF[] { tip, left, baseP });
                    g.FillPolygon(brShd, new PointF[] { tip, baseP, right });
                }
            }
            else if (i % 4 == 3)
            {
                // Floating glowing ember orb with soft halo
                double rDot = (2.6 + (i % 3) * 1.4) * (1.0 - t * 0.35);
                DrawVolumetricGlow(g, px, py, rDot * 2.8, rDot * 2.8, Color.FromArgb(255, 255, 250, 232), c1, a, (int)(a * 0.5));
            }
            else
            {
                // Motion-blurred glowing plasma streak
                using (var pHalo = new Pen(Color.FromArgb(Clamp((int)(a * 0.42)), c1.R, c1.G, c1.B), 5.8f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
                using (var pHot  = new Pen(Color.FromArgb(a, 255, 252, 238), 2.0f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
                {
                    g.DrawLine(pHalo, (float)ox, (float)oy, (float)px, (float)py);
                    g.DrawLine(pHot,  (float)ox, (float)oy, (float)px, (float)py);
                }
            }
        }
    }

    // Branching fractal jagged lightning with sub-forks & electric plasma bloom
    private static void DrawFractalLightning(Graphics g, double x1, double y1, double x2, double y2, double amp, int segs, int seed, Color c1, Color c2, int alpha, bool withBranches = true)
    {
        if (alpha <= 2) return;
        var pts = new PointF[segs + 1];
        double dx = x2 - x1, dy = y2 - y1;
        double len = Math.Sqrt(dx * dx + dy * dy);
        double nx = len > 1 ? -dy / len : 0, ny = len > 1 ? dx / len : 1;
        for (int i = 0; i <= segs; i++)
        {
            double u = i / (double)segs;
            double jit = (i == 0 || i == segs) ? 0.0 : (Math.Sin(i * 3.7 + seed * 1.9) * 0.65 + Math.Cos(i * 7.3 - seed * 2.3) * 0.35) * amp * Math.Sin(u * Math.PI);
            pts[i] = new PointF((float)(x1 + dx * u + nx * jit), (float)(y1 + dy * u + ny * jit));
        }
        using (var p0 = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.22)), c1.R, c1.G, c1.B), 22.0f) { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        using (var p1 = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.72)), c1.R, c1.G, c1.B), 8.0f)  { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        using (var p2 = new Pen(Color.FromArgb(alpha, 255, 253, 248), 2.6f) { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        {
            g.DrawLines(p0, pts);
            g.DrawLines(p1, pts);
            g.DrawLines(p2, pts);
        }
        if (withBranches && segs >= 6)
        {
            for (int b = 2; b < segs - 1; b += 3)
            {
                double side = (b % 2 == 0) ? 1.0 : -1.0;
                double bx2 = pts[b].X + dx * 0.16 + nx * side * amp * 0.85;
                double by2 = pts[b].Y + dy * 0.16 + ny * side * amp * 0.85;
                DrawFractalLightning(g, pts[b].X, pts[b].Y, bx2, by2, amp * 0.35, 3, seed + b * 13, c1, c2, (int)(alpha * 0.68), false);
            }
        }
    }

    // Layered glowing ground cracks radiating out from an impact epicenter
    private static void DrawGroundFissures(Graphics g, double cx, double cy, double rx, double ry, int count, int seed, Color c1, Color c2, int alpha)
    {
        if (alpha <= 2 || rx < 8.0) return;
        for (int k = 0; k < count; k++)
        {
            double ang = (k * 2.0 * Math.PI / count) + ((seed * 17 + k * 23) % 100) * 0.004;
            int segs = 4;
            var pts = new PointF[segs + 1];
            pts[0] = new PointF((float)cx, (float)cy);
            for (int s = 1; s <= segs; s++)
            {
                double u = s / (double)segs;
                double jag = Math.Sin(s * 2.8 + k * 1.9 + seed) * 0.16;
                pts[s] = new PointF((float)(cx + Math.Cos(ang + jag) * rx * u), (float)(cy + Math.Sin(ang + jag) * ry * u));
            }
            using (var pDark = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.85)), 16, 10, 18), 7.5f) { LineJoin = LineJoin.Bevel, StartCap = LineCap.Round, EndCap = LineCap.Round })
            using (var pGlow = new Pen(Color.FromArgb(Clamp((int)(alpha * 0.85)), c1.R, c1.G, c1.B), 4.0f) { LineJoin = LineJoin.Bevel, StartCap = LineCap.Round, EndCap = LineCap.Round })
            using (var pCore = new Pen(Color.FromArgb(alpha, c2.R, c2.G, c2.B), 1.6f) { LineJoin = LineJoin.Bevel, StartCap = LineCap.Round, EndCap = LineCap.Round })
            {
                g.DrawLines(pDark, pts);
                g.DrawLines(pGlow, pts);
                g.DrawLines(pCore, pts);
            }
        }
    }

    public static void RenderSheet(string outPath, string shape, string hex1, string hex2, int frames, int fw, int fh, int seed)
    {
        Color c1 = Hex(hex1);
        Color c2 = Hex(hex2);
        Color deep = Darken(c1, 0.28, 255);

        using (var bmp = new Bitmap(fw * frames, fh, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.Clear(Color.Transparent);

            double sScale = Math.Min(fw, fh) / 256.0;

            for (int f = 0; f < frames; f++)
            {
                int oxI = f * fw;
                // CRITICAL: Strict per-frame clip rectangle guarantees ZERO bleed across adjacent frames!
                g.SetClip(new Rectangle(oxI, 0, fw, fh));

                // Smooth sub-frame progression across all 16 frames (no abrupt F0->F1 jump, clean dissolve at F15)
                double t = (f + 0.5) / (double)frames;
                double envIn  = SmoothStep(0.0, 0.16, t);
                double envOut = 1.0 - Math.Pow(SmoothStep(0.28, 1.0, t), 1.35);
                double env    = Math.Max(0.0, envIn * envOut);
                if (f == frames - 1) env *= 0.28;
                int a = Clamp((int)(254.0 * env));

                double ox = oxI;
                double cx = ox + fw * 0.5;
                double cy = fh * 0.5;

                switch (shape)
                {
                    case "dash_slash":
                    case "armored_charge":
                    {
                        double prog = EaseOutExpo(t);
                        // Clamped safely inside cell bounds so leading crescent never clips the right border!
                        double px = ox + fw * (0.26 + prog * 0.34);
                        DrawContrastShadow(g, px - 12 * sScale, cy, 88 * sScale, 60 * sScale, c1, (int)(a * 0.58));
                        DrawVolumetricPlumes(g, px - 34 * sScale, cy, 52 * sScale, t, 9, seed, deep, c1, c2, 0.92, 0.65, false);
                        DrawVolumetricGlow(g, px, cy, (68 * env + 18) * sScale, (50 * env + 14) * sScale, c2, c1, (int)(a * 0.62), (int)(a * 0.34));
                        // Speed-line motion wind streaks trailing behind the dash
                        for (int s = 0; s < 5; s++)
                        {
                            double sy = cy + (s - 2) * 20.0 * sScale;
                            double slen = (55 + (s % 3) * 26) * sScale * (0.6 + prog * 0.4);
                            DrawLuminousRay(g, px - slen - 10 * sScale, sy, px + 14 * sScale, sy, (3.8 * env + 1.0) * sScale, c1, c2, (int)(a * 0.78));
                        }
                        DrawLayeredCrescent(g, px - 10 * sScale, cy, (42 + prog * 34) * sScale, (28 * env + 5) * sScale, -74, 148, c1, c2, env, 1.0, seed);
                        DrawLayeredCrescent(g, px - 36 * sScale, cy, (30 + prog * 26) * sScale, (15 * env + 3) * sScale, -64, 128, c2, c1, env, 0.85, seed + 2);
                        double xr = (38 * env + 14) * sScale;
                        DrawLuminousRay(g, px - xr, cy - xr * 0.82, px + xr * 0.9, cy + xr * 0.82, (8.5 * env + 2) * sScale, c1, c2, a);
                        DrawLuminousRay(g, px - xr, cy + xr * 0.82, px + xr * 0.9, cy - xr * 0.82, (8.5 * env + 2) * sScale, c1, c2, a);
                        DrawBallisticParticles(g, px - 18 * sScale, cy, 82 * sScale, t, 20, seed, c1, c2, 1.0, 18.0);
                        if (t < 0.62) DrawFlashGlint(g, px + 8 * sScale, cy, (30 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "cleave_arc":
                    case "heavy_cleave":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (48 + prog * 56) * sScale;
                        double cxOff = cx + (fw > fh ? -16.0 : -4.0);
                        DrawContrastShadow(g, cxOff + 14 * sScale, cy, rad * 1.15, rad * 1.05, c1, (int)(a * 0.56));
                        DrawVolumetricPlumes(g, cxOff + 16 * sScale, cy, rad * 0.82, t, 10, seed, deep, c1, c2, 0.92, 0.85, false);
                        DrawVolumetricGlow(g, cxOff + 22 * sScale, cy, rad * 0.95, rad * 0.85, c2, c1, (int)(a * 0.42), (int)(a * 0.24));
                        DrawLayeredCrescent(g, cxOff, cy, rad, (40 * env + 7) * sScale, -126 + prog * 46, 228, c1, c2, env, 1.0, seed);
                        DrawLayeredCrescent(g, cxOff, cy, rad * 0.72, (20 * env + 4) * sScale, -110 + prog * 58, 190, c2, c1, env, 0.88, seed + 3);
                        // Crackling energy arc riding along the slash edge!
                        double tipAng = (-10 + prog * 46) * Math.PI / 180.0;
                        double tailAng = (-95 + prog * 46) * Math.PI / 180.0;
                        if (t < 0.65)
                        {
                            DrawFractalLightning(g,
                                cxOff + Math.Cos(tailAng) * rad * 0.92, cy + Math.Sin(tailAng) * rad * 0.92,
                                cxOff + Math.Cos(tipAng) * rad * 0.95, cy + Math.Sin(tipAng) * rad * 0.95,
                                18 * env * sScale, 5, seed + f * 3, c1, c2, (int)(a * 0.75), false);
                        }
                        DrawBallisticParticles(g, cxOff + Math.Cos(tipAng) * rad * 0.72, cy + Math.Sin(tipAng) * rad * 0.72, 82 * sScale, t, 22, seed, c1, c2, 1.0, 40.0);
                        DrawFlashGlint(g, cxOff + Math.Cos(tipAng) * rad, cy + Math.Sin(tipAng) * rad, (30 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "spin_aoe":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (34 + prog * 74) * sScale;
                        DrawContrastShadow(g, cx, cy, rad * 1.18, rad * 1.18, c1, (int)(a * 0.58));
                        DrawVolumetricPlumes(g, cx, cy, rad * 0.92, t, 10, seed, deep, c1, c2, 0.90, 0.92, false);
                        DrawShockwaveRing(g, cx, cy, rad * 0.96, rad * 0.96, (5.5 * env + 1.5) * sScale, c1, c2, (int)(a * 0.78));
                        DrawLayeredSigil(g, cx, cy, rad * 0.82, rad * 0.82, t * 2.8, 6, c1, c2, (int)(a * 0.76));
                        for (int arm = 0; arm < 3; arm++)
                        {
                            double a0 = (t * 460.0 + arm * 120.0) % 360.0;
                            DrawLayeredCrescent(g, cx, cy, rad, (24 * env + 5) * sScale, a0, 112, c1, c2, env, 1.0, seed + arm);
                            DrawLayeredCrescent(g, cx, cy, rad * 0.60, (13 * env + 3) * sScale, a0 + 38, 88, c2, c1, env, 0.88, seed + arm + 5);
                        }
                        DrawBallisticParticles(g, cx, cy, rad * 1.08, t, 22, seed, c1, c2, 1.0, 22.0);
                        DrawFlashGlint(g, cx, cy, (32 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "frost_nova":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (32 + prog * 78) * sScale;
                        DrawContrastShadow(g, cx, cy, rad * 1.2, rad * 1.2, c1, (int)(a * 0.56));
                        DrawVolumetricPlumes(g, cx, cy, rad * 0.94, t, 12, seed, deep, c1, c2, 0.88, 0.94, false);
                        DrawShockwaveRing(g, cx, cy, rad * 1.02, rad * 1.02, (7.0 * env + 1.5) * sScale, c1, c2, a);
                        DrawLayeredSigil(g, cx, cy, rad * 0.84, rad * 0.84, t * 1.8, 6, c1, c2, (int)(a * 0.86));
                        // 8 jagged 3D faceted crystalline ice lances bursting outward!
                        for (int k = 0; k < 8; k++)
                        {
                            double ang = k * Math.PI / 4.0 + t * 0.25;
                            double rIn = rad * 0.16;
                            double rOut = rad * (0.98 + (k % 2) * 0.18);
                            double perp = ang + Math.PI * 0.5;
                            double hw = (10.5 * env + 2.5) * sScale;
                            var tip = new PointF((float)(cx + Math.Cos(ang) * rOut), (float)(cy + Math.Sin(ang) * rOut));
                            var root = new PointF((float)(cx + Math.Cos(ang) * rIn), (float)(cy + Math.Sin(ang) * rIn));
                            var mid = new PointF((float)(cx + Math.Cos(ang) * (rIn + (rOut - rIn) * 0.44)), (float)(cy + Math.Sin(ang) * (rIn + (rOut - rIn) * 0.44)));
                            var lPt = new PointF((float)(mid.X + Math.Cos(perp) * hw), (float)(mid.Y + Math.Sin(perp) * hw));
                            var rPt = new PointF((float)(mid.X - Math.Cos(perp) * hw), (float)(mid.Y - Math.Sin(perp) * hw));
                            // Lit facet + shaded facet = true 3D crystal prism!
                            using (var brLit = new SolidBrush(Mix(c2, Color.White, 0.55, a)))
                            using (var brShd = new SolidBrush(Color.FromArgb(Clamp((int)(a * 0.90)), c1.R, c1.G, c1.B)))
                            using (var pRim  = new Pen(Color.FromArgb(a, 255, 255, 255), 1.4f))
                            {
                                g.FillPolygon(brLit, new PointF[] { root, lPt, tip });
                                g.FillPolygon(brShd, new PointF[] { root, tip, rPt });
                                g.DrawLine(pRim, root, tip);
                            }
                        }
                        DrawLayeredCrescent(g, cx, cy, rad * 0.88, (16 * env + 3) * sScale, t * 240, 145, c1, c2, env, 0.85, seed);
                        DrawLayeredCrescent(g, cx, cy, rad * 0.88, (16 * env + 3) * sScale, t * 240 + 180, 145, c2, c1, env, 0.85, seed + 1);
                        DrawBallisticParticles(g, cx, cy, rad * 1.12, t, 24, seed, c1, c2, 1.0, 28.0);
                        DrawFlashGlint(g, cx, cy, (38 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "slam_stun":
                    case "shockwave_slam":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (26 + prog * 86) * sScale;
                        double gy = cy + 20 * sScale;
                        DrawContrastShadow(g, cx, gy, rad * 1.22, rad * 0.72, c1, (int)(a * 0.72));
                        DrawGroundFissures(g, cx, gy, rad * 1.05, rad * 0.58, 7, seed, c1, c2, a);
                        DrawVolumetricPlumes(g, cx, gy - 10 * sScale, rad * 0.88, t, 12, seed, deep, c1, c2, 0.98, 0.54, true);
                        DrawShockwaveRing(g, cx, gy, rad, rad * 0.55, (8.0 * env + 2.0) * sScale, c1, c2, a);
                        DrawShockwaveRing(g, cx, gy, rad * 0.64, rad * 0.35, (5.0 * env + 1.0) * sScale, c2, c1, (int)(a * 0.85));
                        DrawLayeredSigil(g, cx, gy, rad * 0.84, rad * 0.46, t * 1.2, 6, c1, c2, (int)(a * 0.72));
                        for (int k = 0; k < 6; k++)
                        {
                            double ang = k * Math.PI / 3.0 + 0.3;
                            DrawLuminousRay(g, cx, gy, cx + Math.Cos(ang) * rad * 1.12, gy + Math.Sin(ang) * rad * 0.62, (6.5 * env + 1.5) * sScale, c1, c2, (int)(a * 0.88));
                        }
                        DrawBallisticParticles(g, cx, gy, rad * 1.05, t, 26, seed, c1, c2, 1.0, 155.0);
                        if (t < 0.68) DrawFlashGlint(g, cx, gy - 8 * sScale, (40 * env + 8) * sScale, c1, c2, a);
                        break;
                    }
                    case "venom_pool":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (28 + prog * 86) * sScale;
                        double gy = cy + 18 * sScale;
                        DrawContrastShadow(g, cx, gy, rad * 1.24, rad * 0.72, c1, (int)(a * 0.74));
                        DrawVolumetricGlow(g, cx, gy, rad * 1.08, rad * 0.60, c2, c1, (int)(a * 0.72), (int)(a * 0.48));
                        DrawShockwaveRing(g, cx, gy, rad, rad * 0.54, (6.5 * env + 1.5) * sScale, c1, c2, a);
                        DrawVolumetricPlumes(g, cx, gy - 12 * sScale, rad * 0.86, t, 12, seed, deep, c1, c2, 0.96, 0.52, true);
                        // Bubbling toxic acid blisters & rising vapor rings!
                        for (int b = 0; b < 9; b++)
                        {
                            double bang = b * 2.39996 + seed;
                            double bdist = rad * (0.22 + 0.65 * ((b * 31) % 100) / 100.0);
                            double bphase = (t * 2.2 + b * 0.27) % 1.0;
                            double bx = cx + Math.Cos(bang) * bdist;
                            double by = gy + Math.Sin(bang) * bdist * 0.52 - bphase * 18.0 * sScale;
                            double br = (6.0 + (b % 3) * 4.5) * sScale * Math.Sin(bphase * Math.PI);
                            if (br > 1.5)
                            {
                                DrawVolumetricGlow(g, bx, by, br * 1.4, br * 1.4, Color.FromArgb(255, 240, 255, 200), c1, (int)(a * 0.85), (int)(a * 0.4));
                                using (var pBub = new Pen(Color.FromArgb(Clamp((int)(a * 0.9)), c2.R, c2.G, c2.B), 2.0f))
                                    g.DrawEllipse(pBub, (float)(bx - br), (float)(by - br), (float)(br * 2), (float)(br * 2));
                            }
                        }
                        DrawBallisticParticles(g, cx, gy, rad * 0.96, t, 22, seed, c1, c2, 0.95, 95.0);
                        if (t < 0.55) DrawFlashGlint(g, cx, gy - 6 * sScale, (32 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "projectile_pierce":
                    case "projectile_volley":
                    case "dash_back_volley":
                    case "sniper_rail":
                    {
                        double prog = EaseOutExpo(t);
                        double x0 = ox + 22 * sScale;
                        double len = (fw - 44 * sScale) * (0.36 + prog * 0.62);
                        DrawContrastShadow(g, x0 + len * 0.45, cy, len * 0.52, 46 * sScale, c1, (int)(a * 0.54));
                        DrawVolumetricPlumes(g, x0 + 32 * sScale, cy, 44 * sScale, t, 8, seed, deep, c1, c2, 0.88, 0.64, false);
                        DrawVolumetricGlow(g, x0 + len * 0.48, cy, len * 0.52, 34 * sScale * env + 8, c2, c1, (int)(a * 0.54), (int)(a * 0.28));
                        // Mach shock-cone rings pulsing down the rail!
                        DrawLayeredCrescent(g, x0 + 20 * sScale, cy, (22 + prog * 34) * sScale, (16 * env + 3) * sScale, -74, 148, c2, c1, env, 0.95, seed);
                        DrawLayeredCrescent(g, x0 + 58 * sScale, cy, (16 + prog * 26) * sScale, (11 * env + 2) * sScale, -66, 132, c1, c2, env, 0.82, seed + 1);
                        DrawLuminousRay(g, x0, cy, x0 + len, cy, (14 * env + 2.5) * sScale, c1, c2, a);
                        if (shape == "sniper_rail")
                        {
                            DrawFractalLightning(g, x0 + 10 * sScale, cy, x0 + len, cy, 18 * env * sScale, 7, seed + f * 3, c1, c2, (int)(a * 0.82), false);
                        }
                        if (shape == "projectile_volley" || shape == "dash_back_volley")
                        {
                            DrawLuminousRay(g, x0, cy, x0 + len * 0.88, cy - (42 * prog + 12) * sScale, (8.5 * env + 1.8) * sScale, c1, c2, a);
                            DrawLuminousRay(g, x0, cy, x0 + len * 0.88, cy + (42 * prog + 12) * sScale, (8.5 * env + 1.8) * sScale, c1, c2, a);
                        }
                        DrawBallisticParticles(g, x0 + len * 0.52, cy, 82 * sScale, t, 18, seed, c1, c2, 0.95, 12.0);
                        DrawFlashGlint(g, x0 + 20 * sScale, cy, (30 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "shield_buff":
                    {
                        double pulse = Math.Sin(t * Math.PI);
                        double rad = (44 + pulse * 48) * sScale;
                        DrawContrastShadow(g, cx, cy + 12 * sScale, rad * 1.18, rad * 1.05, c1, (int)(a * 0.54));
                        DrawLayeredSigil(g, cx, cy + 28 * sScale, rad * 1.06, rad * 0.48, t * 2.6, 6, c1, c2, a);
                        // Translucent 3D glowing barrier dome with Fresnel rim highlight!
                        DrawVolumetricGlow(g, cx, cy, rad * 1.05, rad * 1.05, Color.FromArgb(40, c2), c1, (int)(a * 0.34), (int)(a * 0.58));
                        DrawShockwaveRing(g, cx, cy, rad, rad, (6.5 * pulse + 2.0) * sScale, c1, c2, a);
                        // Faceted hexagonal energy lattice lines inside the dome
                        for (int h = 0; h < 6; h++)
                        {
                            double a1 = t * 1.2 + h * Math.PI / 3.0;
                            double a2 = a1 + Math.PI / 3.0;
                            using (var pHex = new Pen(Color.FromArgb(Clamp((int)(a * 0.72)), c2.R, c2.G, c2.B), 2.4f))
                            {
                                g.DrawLine(pHex,
                                    (float)(cx + Math.Cos(a1) * rad * 0.72), (float)(cy + Math.Sin(a1) * rad * 0.72),
                                    (float)(cx + Math.Cos(a2) * rad * 0.72), (float)(cy + Math.Sin(a2) * rad * 0.72));
                                g.DrawLine(pHex,
                                    (float)(cx + Math.Cos(a1) * rad * 0.72), (float)(cy + Math.Sin(a1) * rad * 0.72),
                                    (float)(cx + Math.Cos(a1) * rad * 0.98), (float)(cy + Math.Sin(a1) * rad * 0.98));
                            }
                        }
                        // Upper-left specular dome reflection crescent
                        DrawLayeredCrescent(g, cx, cy, rad * 0.86, (12 * pulse + 3) * sScale, -155, 85, c2, Color.White, env, 0.88, seed);
                        DrawBallisticParticles(g, cx, cy + 14 * sScale, rad * 1.05, t, 18, seed, c1, c2, 0.95, -55.0);
                        DrawFlashGlint(g, cx - rad * 0.42, cy - rad * 0.42, (24 * pulse + 5) * sScale, c1, c2, a);
                        break;
                    }
                    case "warcry_buff":
                    case "heal_aura":
                    case "summon_portal":
                    {
                        double pulse = Math.Sin(t * Math.PI);
                        double rad = (36 + pulse * 64) * sScale;
                        double gy = cy + 26 * sScale;
                        DrawContrastShadow(g, cx, gy, rad * 1.2, rad * 0.68, c1, (int)(a * 0.58));
                        DrawVolumetricPlumes(g, cx, gy - 8 * sScale, rad * 0.88, t, 10, seed, deep, c1, c2, 0.92, 0.65, true);
                        DrawLayeredSigil(g, cx, gy, rad, rad * 0.54, t * 3.0, 6, c1, c2, a);
                        DrawVolumetricBeam(g, cx, cy - 102 * sScale, gy + 4 * sScale, (34 * pulse + 10) * sScale, t, c1, c2, (int)(a * 0.88), seed);
                        DrawShockwaveRing(g, cx, gy - t * 64 * sScale, rad * (0.78 - t * 0.25), rad * 0.32, (4.5 * pulse + 1.2) * sScale, c2, c1, (int)(a * 0.85));
                        DrawBallisticParticles(g, cx, gy - 6 * sScale, rad * 1.0, t, 22, seed, c1, c2, 1.0, -70.0);
                        DrawFlashGlint(g, cx, cy - 6 * sScale, (32 * pulse + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "blink_strike":
                    case "phantom_blink":
                    {
                        double prog = EaseOutExpo(t);
                        double r = (34 + prog * 72) * sScale;
                        DrawContrastShadow(g, cx, cy, r * 1.22, r * 1.22, c1, (int)(a * 0.64));
                        DrawVolumetricPlumes(g, cx, cy, r * 0.92, t, 10, seed, deep, c1, c2, 0.96, 0.92, false);
                        DrawShockwaveRing(g, cx, cy, r * 0.94, r * 0.94, (5.5 * env + 1.2) * sScale, c2, c1, (int)(a * 0.82));
                        DrawLayeredSigil(g, cx, cy, r * 0.80, r * 0.80, t * 3.2, 5, c2, c1, (int)(a * 0.78));
                        DrawLuminousRay(g, cx - r * 1.05, cy - r * 0.66, cx + r * 1.05, cy + r * 0.66, (12 * env + 2.5) * sScale, c1, c2, a);
                        DrawLuminousRay(g, cx - r * 1.05, cy + r * 0.66, cx + r * 1.05, cy - r * 0.66, (12 * env + 2.5) * sScale, c1, c2, a);
                        DrawLayeredCrescent(g, cx, cy, r * 0.78, (18 * env + 3) * sScale, -45 + prog * 40, 120, c1, c2, env, 0.88, seed);
                        DrawBallisticParticles(g, cx, cy, r * 1.12, t, 24, seed, c1, c2, 1.0, 20.0);
                        DrawFlashGlint(g, cx, cy, (40 * env + 7) * sScale, c1, c2, a);
                        break;
                    }
                    case "nova_ring":
                    {
                        double prog = EaseOutExpo(t);
                        double rad = (24 + prog * 88) * sScale;
                        DrawContrastShadow(g, cx, cy, rad * 1.22, rad * 1.22, c1, (int)(a * 0.62));
                        DrawVolumetricPlumes(g, cx, cy, rad * 0.98, t, 12, seed, deep, c1, c2, 0.96, 0.94, false);
                        DrawShockwaveRing(g, cx, cy, rad, rad, (7.5 * env + 1.8) * sScale, c1, c2, a);
                        DrawLayeredSigil(g, cx, cy, rad * 0.88, rad * 0.88, t * 2.2, 8, c1, c2, (int)(a * 0.86));
                        DrawLayeredCrescent(g, cx, cy, rad * 0.82, (19 * env + 4) * sScale, t * 320, 150, c1, c2, env, 1.0, seed);
                        DrawLayeredCrescent(g, cx, cy, rad * 0.82, (19 * env + 4) * sScale, t * 320 + 180, 150, c2, c1, env, 1.0, seed + 1);
                        for (int k = 0; k < 8; k++)
                        {
                            double ang = k * Math.PI / 4.0 + t * 0.6;
                            DrawLuminousRay(g, cx + Math.Cos(ang) * rad * 0.18, cy + Math.Sin(ang) * rad * 0.18, cx + Math.Cos(ang) * rad * 1.12, cy + Math.Sin(ang) * rad * 1.12, (6.5 * env + 1.5) * sScale, c1, c2, (int)(a * 0.90));
                        }
                        DrawBallisticParticles(g, cx, cy, rad * 1.12, t, 26, seed, c1, c2, 1.0, 16.0);
                        DrawFlashGlint(g, cx, cy, (40 * env + 7) * sScale, c1, c2, a);
                        break;
                    }
                    case "fireball_burst":
                    {
                        // True 3D roaring fireball explosion — churning volumetric fire cloud + magma shockwave + blazing tongues!
                        double prog = EaseOutExpo(t);
                        double rad = (26 + prog * 86) * sScale;
                        DrawContrastShadow(g, cx, cy + 10 * sScale, rad * 1.28, rad * 1.08, c1, (int)(a * 0.72));
                        DrawShockwaveRing(g, cx, cy + 10 * sScale, rad * 1.08, rad * 0.78, (8.0 * env + 1.8) * sScale, c1, c2, (int)(a * 0.86));
                        DrawVolumetricPlumes(g, cx, cy, rad * 0.92, t, 15, seed, deep, c1, c2, 1.08, 0.86, true);
                        // Churning radial flame licks
                        for (int k = 0; k < 10; k++)
                        {
                            double ang = k * Math.PI * 0.2 + seed * 0.3 + Math.Sin(t * 4.0 + k) * 0.15;
                            double rLen = rad * (0.78 + 0.34 * ((k * 29) % 10) / 10.0);
                            DrawLuminousRay(g, cx, cy, cx + Math.Cos(ang) * rLen, cy + Math.Sin(ang) * rLen * 0.88 - t * 14 * sScale, (11.0 * env + 2.0) * sScale, c1, c2, (int)(a * 0.92));
                        }
                        DrawVolumetricGlow(g, cx, cy, rad * 0.74, rad * 0.68, Color.FromArgb(255, 255, 250, 224), c2, a, (int)(a * 0.78));
                        DrawBallisticParticles(g, cx, cy, rad * 1.18, t, 28, seed, c1, c2, 1.05, 85.0);
                        if (t < 0.65) DrawFlashGlint(g, cx, cy, (44 * env + 8) * sScale, c1, c2, a);
                        break;
                    }
                    case "arrow_rain":
                    {
                        // Barrage of 9 glowing angled arrows streaking down into shimmering impact splashes!
                        double gy = fh * 0.72;
                        double sr = (36 + EaseOutExpo(t) * 74) * sScale;
                        DrawContrastShadow(g, cx, gy, sr * 1.18, sr * 0.58, c1, (int)(a * 0.56));
                        DrawLayeredSigil(g, cx, gy, sr, sr * 0.48, t * 1.6, 6, c1, c2, (int)(a * 0.76));
                        DrawVolumetricPlumes(g, cx, gy - 6 * sScale, sr * 0.85, t, 8, seed, deep, c1, c2, 0.85, 0.48, true);
                        for (int k = 0; k < 9; k++)
                        {
                            double delay = (k * 0.055);
                            double u = Clamp01((t - delay) / 0.58);
                            if (u <= 0.0 || u >= 1.0) continue;
                            double lx = cx + (((k * 47 + seed * 13) % 100) / 100.0 - 0.5) * 140.0 * sScale;
                            double ly = gy + (((k * 29 + seed * 7) % 100) / 100.0 - 0.5) * 44.0 * sScale;
                            if (u < 0.52)
                            {
                                double fU = u / 0.52;
                                double ax = lx + (1.0 - fU) * 48.0 * sScale;
                                double ay = ly - (1.0 - fU) * 145.0 * sScale;
                                DrawLuminousRay(g, ax + 18 * sScale, ay - 52 * sScale, ax, ay, 5.2 * sScale, c1, c2, Clamp((int)(250 * Math.Sin(fU * Math.PI * 0.85 + 0.15))));
                                DrawVolumetricGlow(g, ax, ay, 10 * sScale, 10 * sScale, Color.White, c2, 240, 140);
                            }
                            else
                            {
                                double iU = (u - 0.52) / 0.48;
                                double iA = 1.0 - iU;
                                DrawShockwaveRing(g, lx, ly, (10 + iU * 26) * sScale, (5 + iU * 14) * sScale, 3.5 * iA * sScale, c1, c2, Clamp((int)(240 * iA)));
                                DrawLuminousRay(g, lx, ly, lx + 8 * sScale, ly - (34 * iA + 8) * sScale, 4.0 * iA * sScale, c1, c2, Clamp((int)(220 * iA)));
                            }
                        }
                        DrawBallisticParticles(g, cx, gy, sr * 1.0, t, 20, seed, c1, c2, 0.95, 95.0);
                        break;
                    }
                    case "heaven_cleave":
                    {
                        // Colossal descending divine judgment blade-beam with angelic light wings & ground fissure!
                        double gy = fh * 0.74;
                        double prog = EaseOutExpo(t);
                        double rr = (36 + prog * 82) * sScale;
                        DrawContrastShadow(g, cx, gy, rr * 1.24, rr * 0.64, c1, (int)(a * 0.66));
                        DrawGroundFissures(g, cx, gy, rr * 1.05, rr * 0.54, 6, seed, c1, c2, a);
                        DrawVolumetricPlumes(g, cx, gy - 12 * sScale, rr * 0.92, t, 10, seed, deep, c1, c2, 0.95, 0.52, true);
                        DrawVolumetricBeam(g, cx, 8, gy + 8 * sScale, (46 * env + 8) * sScale, t, c1, c2, a, seed);
                        // Sweeping angelic crescent wings flaring outward from the impact
                        DrawLayeredCrescent(g, cx - 22 * sScale, gy - 30 * sScale, (44 + prog * 48) * sScale, (22 * env + 4) * sScale, 115, 130, c1, c2, env, 0.92, seed);
                        DrawLayeredCrescent(g, cx + 22 * sScale, gy - 30 * sScale, (44 + prog * 48) * sScale, (22 * env + 4) * sScale, -65, 130, c1, c2, env, 0.92, seed + 1);
                        DrawShockwaveRing(g, cx, gy, rr, rr * 0.48, (7.5 * env + 1.5) * sScale, c1, c2, a);
                        DrawBallisticParticles(g, cx, gy, rr * 1.15, t, 24, seed, c1, c2, 1.0, 90.0);
                        DrawFlashGlint(g, cx, gy - 10 * sScale, (46 * env + 8) * sScale, c1, c2, a);
                        break;
                    }
                    case "meteor_aoe":
                    case "crimson_meteor":
                    {
                        // Diagonal blazing magma meteor slamming down into a volcanic shockwave eruption!
                        double gy = fh * 0.72;
                        if (t < 0.30)
                        {
                            double u = t / 0.30;
                            double sr = (22 + u * 72) * sScale;
                            DrawLayeredSigil(g, cx, gy, sr, sr * 0.50, u * 2.2, 5, c1, c2, Clamp((int)(110 + u * 135)));
                            double mx = cx + (1.0 - u) * 74 * sScale;
                            double my = gy - (1.0 - u) * (fh * 0.60);
                            DrawVolumetricPlumes(g, mx + 18 * sScale, my - 26 * sScale, 36 * sScale, u, 7, seed, deep, c1, c2, 0.95, 1.0, false);
                            DrawLuminousRay(g, mx + 54 * sScale, my - 98 * sScale, mx, my, 18 * sScale, c1, c2, 248);
                            DrawVolumetricGlow(g, mx, my, 32 * sScale, 32 * sScale, Color.FromArgb(255, 255, 250, 224), c1, 255, 195);
                            DrawFlashGlint(g, mx, my, 34 * sScale, c1, c2, 255);
                        }
                        else
                        {
                            double u = (t - 0.30) / 0.70;
                            double impEnv = Math.Pow(1.0 - u, 1.32);
                            int impA = Clamp((int)(254.0 * impEnv));
                            double rr = (40 + EaseOutExpo(u) * 86) * sScale;
                            DrawContrastShadow(g, cx, gy, rr * 1.24, rr * 0.66, c1, (int)(impA * 0.72));
                            DrawGroundFissures(g, cx, gy, rr * 1.08, rr * 0.56, 8, seed, c1, c2, impA);
                            DrawVolumetricPlumes(g, cx, gy - 16 * sScale, rr * 0.96, u, 14, seed, deep, c1, c2, 1.06, 0.62, true);
                            DrawVolumetricBeam(g, cx, 10, gy + 8 * sScale, (50 * impEnv + 8) * sScale, u, c1, c2, (int)(impA * 0.85), seed);
                            DrawShockwaveRing(g, cx, gy, rr, rr * 0.50, (9.0 * impEnv + 2.0) * sScale, c1, c2, impA);
                            DrawLayeredSigil(g, cx, gy, rr * 0.84, rr * 0.44, u * 1.6, 5, c1, c2, (int)(impA * 0.80));
                            DrawBallisticParticles(g, cx, gy, rr * 1.18, u, 28, seed, c1, c2, 1.05, 135.0);
                            if (u < 0.58) DrawFlashGlint(g, cx, gy - 12 * sScale, (48 * impEnv + 8) * sScale, c1, c2, impA);
                        }
                        break;
                    }
                    case "necro_eruption":
                    {
                        // Cursed soul geyser bursting straight up out of a cracked spectral rune circle!
                        double gy = fh * 0.74;
                        double prog = EaseOutExpo(t);
                        double rr = (30 + prog * 82) * sScale;
                        DrawContrastShadow(g, cx, gy, rr * 1.24, rr * 0.64, c1, (int)(a * 0.70));
                        DrawGroundFissures(g, cx, gy, rr * 1.04, rr * 0.52, 6, seed, c1, c2, a);
                        DrawLayeredSigil(g, cx, gy, rr * 0.92, rr * 0.48, t * 2.0, 5, c1, c2, a);
                        DrawVolumetricPlumes(g, cx, gy - 20 * sScale, rr * 0.88, t, 12, seed, deep, c1, c2, 1.0, 0.85, true);
                        DrawVolumetricBeam(g, cx, 12, gy + 6 * sScale, (40 * env + 8) * sScale, t, c1, c2, (int)(a * 0.92), seed);
                        // 5 jagged spectral bone/spirit spikes erupting upward!
                        for (int k = -2; k <= 2; k++)
                        {
                            double sx = cx + k * 24.0 * sScale;
                            double sh = (115.0 - Math.Abs(k) * 22.0) * env * sScale + 18.0 * sScale;
                            DrawLuminousRay(g, sx, gy + 6 * sScale, sx + k * 14.0 * sScale, gy - sh, (9.0 * env + 2.0) * sScale, c1, c2, a);
                        }
                        DrawBallisticParticles(g, cx, gy - 12 * sScale, rr * 1.1, t, 24, seed, c1, c2, 1.0, -45.0);
                        DrawFlashGlint(g, cx, gy - 10 * sScale, (38 * env + 7) * sScale, c1, c2, a);
                        break;
                    }
                    case "chain_arc":
                    {
                        double x0 = ox + 16 * sScale, x1 = ox + fw - 16 * sScale;
                        DrawContrastShadow(g, cx, cy, fw * 0.44, 58 * sScale, c1, (int)(a * 0.52));
                        DrawVolumetricGlow(g, cx, cy, fw * 0.44, 52 * sScale, c2, c1, (int)(a * 0.52), (int)(a * 0.28));
                        DrawFractalLightning(g, x0, cy, x1, cy, 44 * env * sScale, 10, seed + f * 3, c1, c2, a, true);
                        DrawFractalLightning(g, x0 + 16 * sScale, cy - 12 * sScale, x1 - 16 * sScale, cy + 12 * sScale, 30 * env * sScale, 8, seed + f * 5 + 11, c2, c1, (int)(a * 0.84), false);
                        DrawBallisticParticles(g, cx, cy, 90 * sScale, t, 20, seed, c1, c2, 1.0, 10.0);
                        DrawFlashGlint(g, cx, cy, (32 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "cone_blast":
                    {
                        double prog = EaseOutExpo(t);
                        double x0 = ox + 20 * sScale;
                        double reach = (56 + prog * 150) * sScale;
                        DrawContrastShadow(g, x0 + reach * 0.50, cy, reach * 0.52, reach * 0.44, c1, (int)(a * 0.56));
                        DrawVolumetricPlumes(g, x0 + reach * 0.45, cy, reach * 0.40, t, 10, seed, deep, c1, c2, 0.95, 0.72, false);
                        DrawLayeredCrescent(g, x0, cy, reach, (28 * env + 5) * sScale, -38, 76, c1, c2, env, 1.0, seed);
                        DrawLayeredCrescent(g, x0, cy, reach * 0.68, (15 * env + 3) * sScale, -32, 64, c2, c1, env, 0.88, seed + 1);
                        double[] degs = { -28, -10, 10, 28 };
                        foreach (double d in degs)
                        {
                            double r = d * Math.PI / 180.0;
                            DrawLuminousRay(g, x0, cy, x0 + Math.Cos(r) * reach, cy + Math.Sin(r) * reach, (8.0 * env + 1.8) * sScale, c1, c2, a);
                        }
                        DrawBallisticParticles(g, x0 + reach * 0.56, cy, reach * 0.46, t, 20, seed, c1, c2, 1.0, 18.0);
                        DrawFlashGlint(g, x0 + 24 * sScale, cy, (28 * env + 6) * sScale, c1, c2, a);
                        break;
                    }
                    case "pull_vortex":
                    {
                        double rad = (104 * (1.0 - EaseOutCubic(t) * 0.60) + 16) * sScale;
                        DrawContrastShadow(g, cx, cy, rad * 1.26, rad * 1.26, c1, (int)(a * 0.74));
                        DrawVolumetricPlumes(g, cx, cy, rad * 0.92, 1.0 - t * 0.72, 12, seed, deep, c1, c2, 0.95, 0.95, false);
                        DrawShockwaveRing(g, cx, cy, rad, rad, (6.0 * env + 1.4) * sScale, c1, c2, a);
                        DrawLayeredSigil(g, cx, cy, rad * 0.88, rad * 0.88, -t * 4.4, 6, c1, c2, (int)(a * 0.84));
                        for (int arm = 0; arm < 4; arm++)
                            DrawLayeredCrescent(g, cx, cy, rad * 0.76, (18 * env + 3) * sScale, -t * 480 + arm * 90, 76, c1, c2, env, 0.96, seed + arm);
                        // Dark abyssal singularity core with bright accretion rim!
                        DrawVolumetricGlow(g, cx, cy, 26 * sScale, 26 * sScale, Color.Black, deep, (int)(a * 0.92), (int)(a * 0.62));
                        DrawShockwaveRing(g, cx, cy, 22 * sScale, 22 * sScale, 3.5 * sScale, c2, Color.White, a);
                        DrawFlashGlint(g, cx, cy, (22 * env + 5) * sScale, c2, c1, (int)(a * 0.85));
                        break;
                    }
                }

                g.ResetClip();
            }

            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies System.Drawing

$projectRoot = 'C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking'
$classVfxDir = Join-Path $projectRoot 'ASSETS\SKILL ASSETS\ClassSkills\VFX'
$bossVfxDir  = Join-Path $projectRoot 'ASSETS\VISUAL EFFECTS ASSETS\MiniBoss Skills'
$mobVfxDir   = Join-Path $projectRoot 'ASSETS\VISUAL EFFECTS ASSETS\Mob Skills'

# 1) All 48 Class Skills (16 frames x 256x256)
$skills = @(
    @{ id='sw_rending_dash';     c1='ff2a4d'; c2='ffd6dc'; shape='dash_slash';        seed=1 },
    @{ id='sw_crescent_arc';     c1='ff5442'; c2='ffe4b0'; shape='cleave_arc';        seed=2 },
    @{ id='sw_pommel_strike';    c1='e89c44'; c2='fff0c4'; shape='slam_stun';         seed=3 },
    @{ id='sw_blade_flurry';     c1='ff4068'; c2='ffe0e6'; shape='cone_blast';        seed=4 },
    @{ id='sw_spinning_blade';   c1='ff2e48'; c2='ffa8b8'; shape='spin_aoe';          seed=5 },
    @{ id='sw_crimson_wave';     c1='e81e42'; c2='ff9e82'; shape='projectile_pierce'; seed=6 },
    @{ id='sw_iron_parry';       c1='b8cce0'; c2='ff5c74'; shape='shield_buff';       seed=7 },
    @{ id='sw_ground_impact';    c1='ff6428'; c2='ffe088'; shape='slam_stun';         seed=8 },
    @{ id='sw_phantom_step';     c1='d83084'; c2='ffa8d8'; shape='blink_strike';      seed=9 },
    @{ id='sw_blood_tempest';    c1='cc1636'; c2='ff728c'; shape='nova_ring';         seed=10 },
    @{ id='sw_executioner_edge'; c1='ff243c'; c2='ffd47c'; shape='cleave_arc';        seed=11 },
    @{ id='sw_heaven_splitter';  c1='ff9e22'; c2='fff4b8'; shape='heaven_cleave';     seed=12 },

    @{ id='mk_phantom_vault';    c1='32e8ad'; c2='d0fff0'; shape='dash_back_volley';  seed=13 },
    @{ id='mk_piercing_bolt';    c1='42d0ff'; c2='dcf8ff'; shape='projectile_pierce'; seed=14 },
    @{ id='mk_quick_volley';     c1='4ee494'; c2='dcffe8'; shape='projectile_volley'; seed=15 },
    @{ id='mk_caltrop_trap';     c1='b8c468'; c2='f4f8c4'; shape='slam_stun';         seed=16 },
    @{ id='mk_shadow_shot';      c1='9046ff'; c2='54f0e4'; shape='sniper_rail';       seed=17 },
    @{ id='mk_frost_arrow';      c1='4ccfff'; c2='e8fcff'; shape='arrow_rain';        seed=18 },
    @{ id='mk_ricochet_shot';    c1='f0d444'; c2='72f0ff'; shape='chain_arc';         seed=19 },
    @{ id='mk_hawks_eye';        c1='68ff98'; c2='fff0a4'; shape='warcry_buff';       seed=20 },
    @{ id='mk_arrow_rain';       c1='32dca4'; c2='c0ffec'; shape='arrow_rain';        seed=21 },
    @{ id='mk_venom_salvo';      c1='72e42c'; c2='dcff90'; shape='projectile_volley'; seed=22 },
    @{ id='mk_ghost_snipe';      c1='a460ff'; c2='88ffe8'; shape='blink_strike';      seed=23 },
    @{ id='mk_starfall_barrage'; c1='ffd444'; c2='76fff0'; shape='nova_ring';         seed=24 },

    @{ id='tk_shield_bash';      c1='e4a434'; c2='fff0b4'; shape='slam_stun';         seed=25 },
    @{ id='tk_iron_bulwark';     c1='d4aa52'; c2='fff6d0'; shape='shield_buff';       seed=26 },
    @{ id='tk_bull_charge';      c1='ff842c'; c2='ffe0a4'; shape='dash_slash';        seed=27 },
    @{ id='tk_sweep_cleave';     c1='c8944c'; c2='fae6b8'; shape='cleave_arc';        seed=28 },
    @{ id='tk_quake_stomp';      c1='e87224'; c2='ffd680'; shape='slam_stun';         seed=29 },
    @{ id='tk_gravity_pull';     c1='c85234'; c2='ffb480'; shape='pull_vortex';       seed=30 },
    @{ id='tk_fortify_roar';     c1='f0bc44'; c2='c0ffa0'; shape='heal_aura';         seed=31 },
    @{ id='tk_anvil_throw';      c1='b4c2d4'; c2='ffc86c'; shape='projectile_pierce'; seed=32 },
    @{ id='tk_aegis_nova';       c1='ffce44'; c2='fff8d0'; shape='nova_ring';         seed=33 },
    @{ id='tk_titan_leap';       c1='ff6224'; c2='ffe490'; shape='blink_strike';      seed=34 },
    @{ id='tk_juggernaut_spin';  c1='ff982c'; c2='ffeca8'; shape='spin_aoe';          seed=35 },
    @{ id='tk_citadel_judgment'; c1='ffdc4c'; c2='ffffff'; shape='heaven_cleave';     seed=36 },

    @{ id='mg_arcane_bolt';      c1='a452ff'; c2='e8d0ff'; shape='projectile_pierce'; seed=37 },
    @{ id='mg_frost_nova';       c1='42ccff'; c2='e4faff'; shape='frost_nova';        seed=38 },
    @{ id='mg_fireball';         c1='ff5220'; c2='ffe480'; shape='fireball_burst';    seed=39 },
    @{ id='mg_phase_blink';      c1='845cff'; c2='78f0ff'; shape='blink_strike';      seed=40 },
    @{ id='mg_chain_lightning';  c1='44d4ff'; c2='fff6a0'; shape='chain_arc';         seed=41 },
    @{ id='mg_mana_barrier';     c1='5e94ff'; c2='d4f2ff'; shape='shield_buff';       seed=42 },
    @{ id='mg_void_vortex';      c1='8e24e8'; c2='ff7cd8'; shape='pull_vortex';       seed=43 },
    @{ id='mg_prism_fan';        c1='cc64ff'; c2='78f8ff'; shape='projectile_volley'; seed=44 },
    @{ id='mg_meteor_shower';    c1='ff3624'; c2='ffd46c'; shape='crimson_meteor';    seed=45 },
    @{ id='mg_glacial_spire';    c1='2ab4ff'; c2='dcfaff'; shape='cone_blast';        seed=46 },
    @{ id='mg_soul_siphon';      c1='c834a4'; c2='78ffc8'; shape='heal_aura';         seed=47 },
    @{ id='mg_astral_cataclysm'; c1='d662ff'; c2='ffec80'; shape='nova_ring';         seed=48 }
)

foreach ($sk in $skills) {
    $out = Join-Path $classVfxDir "$($sk.id)_vfx.png"
    [FlashyVfxRenderer]::RenderSheet($out, $sk.shape, $sk.c1, $sk.c2, 16, 256, 256, $sk.seed)
}

# 2) All 10 Mini-Boss Skill VFX Sheets (16 frames each!)
$bossSpecs = @(
    @{ file='Summon Portal VFX Sheet.png';  shape='summon_portal';  c1='ffa838'; c2='ffe8a4'; w=256; h=256; seed=101 },
    @{ file='Shockwave Slam VFX Sheet.png'; shape='shockwave_slam'; c1='ff6c24'; c2='ffe498'; w=320; h=320; seed=102 },
    @{ file='Heavy Cleave VFX Sheet.png';   shape='heavy_cleave';   c1='ff4232'; c2='ffe29c'; w=384; h=320; seed=103 },
    @{ file='Armored Charge VFX Sheet.png'; shape='armored_charge'; c1='ff5824'; c2='ffe6a4'; w=320; h=224; seed=104 },
    @{ file='Frost Nova VFX Sheet.png';     shape='frost_nova';     c1='4cd4ff'; c2='eefcff'; w=320; h=320; seed=105 },
    @{ file='Necro Eruption VFX Sheet.png'; shape='necro_eruption'; c1='3ce88e'; c2='e4fff0'; w=288; h=288; seed=106 },
    @{ file='Venom Pool VFX Sheet.png';     shape='venom_pool';     c1='72ec38'; c2='e4ff98'; w=288; h=288; seed=107 },
    @{ file='Crimson Meteor VFX Sheet.png'; shape='crimson_meteor'; c1='ff2848'; c2='ffd678'; w=288; h=320; seed=108 },
    @{ file='Phantom Blink VFX Sheet.png';  shape='phantom_blink';  c1='c84eff'; c2='ffc4f0'; w=256; h=256; seed=109 },
    @{ file='Sniper Rail VFX Sheet.png';    shape='sniper_rail';    c1='ff6e30'; c2='a4dcff'; w=384; h=160; seed=110 }
)
foreach ($bs in $bossSpecs) {
    $out = Join-Path $bossVfxDir $bs.file
    [FlashyVfxRenderer]::RenderSheet($out, $bs.shape, $bs.c1, $bs.c2, 16, $bs.w, $bs.h, $bs.seed)
}

# 3) Both Regular Mob Skill VFX Sheets (16 frames each!)
[FlashyVfxRenderer]::RenderSheet((Join-Path $mobVfxDir 'Mob Leap Impact VFX Sheet.png'),   'shockwave_slam', 'ff5638', 'ffe298', 16, 256, 256, 201)
[FlashyVfxRenderer]::RenderSheet((Join-Path $mobVfxDir 'Mob Charged Arrow VFX Sheet.png'), 'sniper_rail',    'ff6830', 'fff0b0', 16, 256, 160, 202)

Write-Output 'FLASHY_LAYERED_16F_VFX_V2_ALL_60_OK'
