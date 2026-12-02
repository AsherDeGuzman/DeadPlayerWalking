# Projectile Sprite & Impact Animation Sheet Generator (Compiled C# + GDI+)
# Generates 14 bespoke projectile archetypes x 2 strips (8-frame 128x128 looping flight + 8-frame 160x160 one-shot impact)
# Total: 28 crisp transparent RGBA sprite sheets (224 frames) aligned to +X (right) for clean directional rotation in Godot.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $projectRoot 'ASSETS\VISUAL EFFECTS ASSETS\Projectiles'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$csharpCode = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class ProjectileAssetGenerator
{
    private static int Clamp(int v) { return v < 0 ? 0 : (v > 255 ? 255 : v); }
    private static double Clamp01(double v) { return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v); }
    private static double EaseOutCubic(double t) { double u = 1.0 - Clamp01(t); return 1.0 - u * u * u; }
    private static double EaseOutExpo(double t) { return t >= 1.0 ? 1.0 : 1.0 - Math.Pow(2.0, -7.0 * Clamp01(t)); }

    private static Color Hex(string hex, int a = 255)
    {
        hex = hex.TrimStart('#');
        int r = Convert.ToInt32(hex.Substring(0, 2), 16);
        int g = Convert.ToInt32(hex.Substring(2, 2), 16);
        int b = Convert.ToInt32(hex.Substring(4, 2), 16);
        return Color.FromArgb(Clamp(a), r, g, b);
    }

    private static Color Col(int a, Color c) { return Color.FromArgb(Clamp(a), c.R, c.G, c.B); }

    private static Color Mix(Color c1, Color c2, double t, int a = 255)
    {
        double u = Clamp01(t);
        return Color.FromArgb(
            Clamp(a),
            Clamp((int)(c1.R + (c2.R - c1.R) * u)),
            Clamp((int)(c1.G + (c2.G - c1.G) * u)),
            Clamp((int)(c1.B + (c2.B - c1.B) * u))
        );
    }

    private static Color Darken(Color c, double factor, int a = 255)
    {
        return Color.FromArgb(Clamp(a), Clamp((int)(c.R * factor)), Clamp((int)(c.G * factor)), Clamp((int)(c.B * factor)));
    }

    private static PointF Pt(double x, double y) { return new PointF((float)x, (float)y); }

    private static void SetupGraphics(Graphics g)
    {
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.Half;
        g.CompositingQuality = CompositingQuality.HighQuality;
    }

    private static void DrawGlow(Graphics g, double cx, double cy, double rx, double ry, Color core, Color outer, int aCore, int aMid)
    {
        if (rx < 1.5 || ry < 1.5 || (aCore <= 1 && aMid <= 1)) return;
        using (var path = new GraphicsPath())
        {
            path.AddEllipse((float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            using (var br = new PathGradientBrush(path))
            {
                var cb = new ColorBlend(4);
                cb.Positions = new float[] { 0.0f, 0.35f, 0.72f, 1.0f };
                cb.Colors = new Color[] {
                    Col(0, outer),
                    Col((int)(aMid * 0.55), outer),
                    Col(aMid, Mix(outer, core, 0.45)),
                    Col(aCore, core)
                };
                br.InterpolationColors = cb;
                g.FillEllipse(br, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            }
        }
    }

    private static void DrawStarGlint(Graphics g, double cx, double cy, double rMain, double rSub, double rot, Color glowCol, Color coreCol, int alpha)
    {
        if (rMain < 2.0 || alpha <= 2) return;
        DrawGlow(g, cx, cy, rMain * 1.15, rMain * 1.15, coreCol, glowCol, (int)(alpha * 0.65), (int)(alpha * 0.45));
        var pts = new PointF[16];
        for (int k = 0; k < 16; k++)
        {
            double ang = rot + k * Math.PI / 8.0;
            double r = (k % 4 == 0) ? rMain : ((k % 2 == 0) ? rSub : rMain * 0.16);
            pts[k] = Pt(cx + Math.Cos(ang) * r, cy + Math.Sin(ang) * r);
        }
        using (var bOut = new SolidBrush(Col((int)(alpha * 0.78), glowCol)))
        using (var bIn = new SolidBrush(Col(alpha, coreCol)))
        {
            g.FillPolygon(bOut, pts);
            var inner = new PointF[16];
            for (int k = 0; k < 16; k++)
            {
                double ang = rot + k * Math.PI / 8.0;
                double r = ((k % 4 == 0) ? rMain : ((k % 2 == 0) ? rSub : rMain * 0.16)) * 0.56;
                inner[k] = Pt(cx + Math.Cos(ang) * r, cy + Math.Sin(ang) * r);
            }
            g.FillPolygon(bIn, inner);
        }
    }

    private static void DrawTaperedStreak(Graphics g, double x1, double y1, double x2, double y2, double halfW, Color cOuter, Color cCore, int alpha)
    {
        double dx = x2 - x1, dy = y2 - y1;
        double len = Math.Sqrt(dx * dx + dy * dy);
        if (len < 2.0 || halfW < 0.6 || alpha <= 2) return;
        double nx = -dy / len, ny = dx / len;
        double mx = x1 + dx * 0.68, my = y1 + dy * 0.68;

        PointF[] outerPoly = {
            Pt(x1, y1),
            Pt(mx + nx * halfW, my + ny * halfW),
            Pt(x2, y2),
            Pt(mx - nx * halfW, my - ny * halfW)
        };
        PointF[] innerPoly = {
            Pt(x1 + dx * 0.18, y1 + dy * 0.18),
            Pt(mx + nx * halfW * 0.44, my + ny * halfW * 0.44),
            Pt(x2 - dx * 0.04, y2 - dy * 0.04),
            Pt(mx - nx * halfW * 0.44, my - ny * halfW * 0.44)
        };
        using (var b1 = new SolidBrush(Col((int)(alpha * 0.86), cOuter)))
        using (var b2 = new SolidBrush(Col(alpha, cCore)))
        {
            g.FillPolygon(b1, outerPoly);
            g.FillPolygon(b2, innerPoly);
        }
    }

    private static void DrawWavyRibbon(Graphics g, double xStart, double xEnd, double cy, double amp, double freq, double phase, double widthStart, double widthEnd, Color c1, Color c2, int alpha)
    {
        int steps = 18;
        var topPts = new PointF[steps + 1];
        var botPts = new PointF[steps + 1];
        for (int i = 0; i <= steps; i++)
        {
            double u = i / (double)steps;
            double x = xStart + (xEnd - xStart) * u;
            double env = Math.Sin(u * Math.PI);
            double wave = Math.Sin(u * freq * Math.PI * 2.0 - phase) * amp * (1.0 - u * 0.35);
            double w = (widthStart + (widthEnd - widthStart) * u) * Math.Pow(env, 0.45);
            topPts[i] = Pt(x, cy + wave - w);
            botPts[steps - i] = Pt(x, cy + wave + w);
        }
        var poly = new PointF[(steps + 1) * 2];
        Array.Copy(topPts, 0, poly, 0, steps + 1);
        Array.Copy(botPts, 0, poly, steps + 1, steps + 1);
        using (var br = new LinearGradientBrush(Pt(xStart, cy), Pt(xEnd, cy), Col(0, c1), Col(alpha, c2)))
        {
            g.FillPolygon(br, poly);
        }
    }

    private static void DrawCrescentArc(Graphics g, double cx, double cy, double rad, double thick, double startDeg, double sweepDeg, Color cDark, Color cMain, Color cCore, int alpha)
    {
        int steps = 28;
        var outerPts = new PointF[steps + 1];
        var innerPts = new PointF[steps + 1];
        var corePts = new PointF[steps + 1];
        for (int i = 0; i <= steps; i++)
        {
            double u = i / (double)steps;
            double ang = (startDeg + u * sweepDeg) * Math.PI / 180.0;
            double taper = Math.Sin(u * Math.PI);
            double rOut = rad + thick * 0.42 * taper;
            double rIn = rad - thick * 0.88 * Math.Pow(taper, 0.82);
            double rMid = rad + thick * 0.16 * taper;
            outerPts[i] = Pt(cx + Math.Cos(ang) * rOut, cy + Math.Sin(ang) * rOut);
            innerPts[steps - i] = Pt(cx + Math.Cos(ang) * rIn, cy + Math.Sin(ang) * rIn);
            corePts[i] = Pt(cx + Math.Cos(ang) * rMid, cy + Math.Sin(ang) * rMid);
        }
        var poly = new PointF[(steps + 1) * 2];
        Array.Copy(outerPts, 0, poly, 0, steps + 1);
        Array.Copy(innerPts, 0, poly, steps + 1, steps + 1);
        using (var penOut = new Pen(Col((int)(alpha * 0.7), cDark), 3.0f))
        using (var br = new SolidBrush(Col(alpha, cMain)))
        using (var penCore = new Pen(Col(alpha, cCore), (float)Math.Max(2.2, thick * 0.24)))
        {
            penCore.StartCap = LineCap.Round;
            penCore.EndCap = LineCap.Round;
            g.FillPolygon(br, poly);
            g.DrawPolygon(penOut, poly);
            g.DrawLines(penCore, corePts);
        }
    }

    private static void DrawShockRing(Graphics g, double cx, double cy, double rx, double ry, double thickness, Color cOuter, Color cCore, int alpha)
    {
        if (rx < 2.0 || ry < 2.0 || alpha <= 2) return;
        using (var pGlow = new Pen(Col((int)(alpha * 0.42), cOuter), (float)(thickness * 2.2)))
        using (var pMain = new Pen(Col((int)(alpha * 0.85), cOuter), (float)thickness))
        using (var pCore = new Pen(Col(alpha, cCore), (float)Math.Max(1.2, thickness * 0.42)))
        {
            g.DrawEllipse(pGlow, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            g.DrawEllipse(pMain, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
            g.DrawEllipse(pCore, (float)(cx - rx), (float)(cy - ry), (float)(rx * 2.0), (float)(ry * 2.0));
        }
    }

    // ==================== FLIGHT FRAME RENDERERS (128x128, centered around 64,64, pointing +X) ====================

    private static void RenderArcaneOrbFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDeep = Hex("381478");
        Color cMid = Hex("a450ff");
        Color cCyan = Hex("68f0ff");
        Color cCore = Hex("ffffff");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Trailing arcane energy ribbons
        DrawWavyRibbon(g, cx - 56, cx + 8, cy, 7.0, 1.5, phase, 2.0, 11.0, cMid, cCyan, 200);
        DrawWavyRibbon(g, cx - 52, cx + 6, cy, 5.5, 2.0, phase + Math.PI, 1.5, 8.0, cDeep, cMid, 210);
        DrawGlow(g, cx - 8, cy, 44, 30, cMid, cDeep, 130, 75);

        // Orbiting tilted arcane rune ring (back half -> orb -> front half illusion)
        var state = g.Save();
        g.TranslateTransform((float)(cx + 8), (float)cy);
        g.RotateTransform((float)(-24.0 + Math.Sin(phase) * 8.0));
        DrawShockRing(g, 0, 0, 26 + pulse * 3, 12 + pulse * 1.5, 2.8, cCyan, cCore, 195);
        g.RotateTransform(48.0f);
        DrawShockRing(g, 0, 0, 24 + (1 - pulse) * 3, 11, 2.4, cMid, Hex("f0d4ff"), 180);
        g.Restore(state);

        // Main luminous orb sphere
        double ox = cx + 10, oy = cy;
        double rOrb = 18.0 + pulse * 2.2;
        DrawGlow(g, ox, oy, rOrb * 1.85, rOrb * 1.65, cMid, cDeep, 175, 95);
        using (var path = new GraphicsPath())
        {
            path.AddEllipse((float)(ox - rOrb), (float)(oy - rOrb), (float)(rOrb * 2), (float)(rOrb * 2));
            using (var br = new PathGradientBrush(path))
            {
                br.CenterPoint = Pt(ox + 3, oy - 3);
                var cb = new ColorBlend(4);
                cb.Positions = new float[] { 0.0f, 0.35f, 0.72f, 1.0f };
                cb.Colors = new Color[] { Hex("4b1898"), cMid, cCyan, cCore };
                br.InterpolationColors = cb;
                g.FillEllipse(br, (float)(ox - rOrb), (float)(oy - rOrb), (float)(rOrb * 2), (float)(rOrb * 2));
            }
        }
        // Luminous 4-point arcane star crystal + glowing vortex core inside the orb
        var dPts = new PointF[8];
        for (int i = 0; i < 8; i++)
        {
            double a = phase * 0.5 + i * Math.PI * 0.25;
            double rr = (i % 2 == 0) ? (11.5 + pulse * 1.5) : 4.2;
            dPts[i] = Pt(ox + Math.Cos(a) * rr, oy + Math.Sin(a) * rr);
        }
        DrawGlow(g, ox, oy, 11.0, 11.0, cCore, cCyan, 240, 175);
        using (var bC = new SolidBrush(Col(245, cCore)))
        using (var pC = new Pen(Col(225, cCyan), 1.6f))
        {
            g.FillPolygon(bC, dPts);
            g.DrawPolygon(pC, dPts);
        }

        // Orbiting rune motes & trailing stardust
        for (int i = 0; i < 4; i++)
        {
            double a = phase + i * Math.PI * 0.5;
            double mx = ox + Math.Cos(a) * 24.0;
            double my = oy + Math.Sin(a) * 14.0;
            DrawStarGlint(g, mx, my, 6.5, 3.0, phase * 0.5, i % 2 == 0 ? cCyan : cMid, cCore, 235);
        }
        for (int s = 0; s < 6; s++)
        {
            double u = ((s / 6.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = ox - 14 - u * 48.0;
            double sy = cy + Math.Sin(u * 9.0 + s * 2.1) * (8.0 + u * 10.0);
            int sa = (int)((1.0 - u) * 230);
            DrawStarGlint(g, sx, sy, 4.5 * (1.0 - u * 0.4), 2.0, u * 3.0, s % 2 == 0 ? cCyan : cMid, cCore, sa);
        }
    }

    private static void RenderArcaneLanceFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDeep = Hex("3b0e82");
        Color cMid = Hex("b45cff");
        Color cCyan = Hex("74f4ff");
        Color cCore = Hex("ffffff");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        DrawGlow(g, cx + 4, cy, 56, 22, cMid, cDeep, 155, 85);
        DrawWavyRibbon(g, cx - 58, cx + 18, cy, 4.5, 2.0, phase, 1.5, 9.0, cMid, cCyan, 210);

        // Pulsing sonic rune rings sliding back along the lance
        for (int r = 0; r < 2; r++)
        {
            double u = ((r * 0.5) + phase / (Math.PI * 2.0)) % 1.0;
            double rxPos = cx + 22 - u * 54.0;
            double radY = 12.0 + u * 14.0;
            int a = (int)(Math.Sin(u * Math.PI) * 215);
            DrawShockRing(g, rxPos, cy, 4.5 + u * 3.0, radY, 2.4, cCyan, cCore, a);
        }

        // Sharp faceted amethyst crystal lance body
        PointF[] outerBlade = {
            Pt(cx + 56, cy),
            Pt(cx + 12, cy - 14),
            Pt(cx - 26, cy - 8),
            Pt(cx - 50, cy),
            Pt(cx - 26, cy + 8),
            Pt(cx + 12, cy + 14)
        };
        PointF[] upperFacet = {
            Pt(cx + 56, cy),
            Pt(cx + 12, cy - 14),
            Pt(cx - 26, cy - 8),
            Pt(cx - 50, cy),
            Pt(cx + 10, cy)
        };
        PointF[] coreVein = {
            Pt(cx + 50, cy),
            Pt(cx + 10, cy - 5.5 - pulse),
            Pt(cx - 34, cy),
            Pt(cx + 10, cy + 5.5 + pulse)
        };
        using (var brBody = new LinearGradientBrush(Pt(cx - 52, cy), Pt(cx + 58, cy), cDeep, cMid))
        using (var brTop = new LinearGradientBrush(Pt(cx - 52, cy - 14), Pt(cx + 58, cy), cMid, Hex("ecc8ff")))
        using (var brCore = new SolidBrush(cCore))
        using (var penEdge = new Pen(Col(240, cCyan), 1.8f))
        {
            g.FillPolygon(brBody, outerBlade);
            g.FillPolygon(brTop, upperFacet);
            g.DrawPolygon(penEdge, outerBlade);
            g.FillPolygon(brCore, coreVein);
        }
        DrawStarGlint(g, cx + 48, cy, 11.0 + pulse * 3.0, 5.0, phase * 0.5, cCyan, cCore, 240);
    }

    private static void RenderPrismShardFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cPink = Hex("ff6ce8");
        Color cViolet = Hex("a858ff");
        Color cCyan = Hex("68f8ff");
        Color cCore = Hex("ffffff");
        double shimmer = 0.5 + 0.5 * Math.Sin(phase);

        DrawGlow(g, cx + 2, cy, 46, 26, cViolet, cPink, 145, 75);
        DrawTaperedStreak(g, cx - 56, cy - 6, cx + 20, cy - 2, 4.5, cCyan, cCore, 165);
        DrawTaperedStreak(g, cx - 52, cy + 7, cx + 18, cy + 2, 4.5, cPink, cCore, 165);

        // Multi-faceted crystalline prism dagger
        PointF[] shard = {
            Pt(cx + 46, cy),
            Pt(cx + 8, cy - 16),
            Pt(cx - 28, cy - 6),
            Pt(cx - 38, cy),
            Pt(cx - 28, cy + 6),
            Pt(cx + 8, cy + 16)
        };
        PointF[] f1 = { Pt(cx + 46, cy), Pt(cx + 8, cy - 16), Pt(cx + 6, cy) };
        PointF[] f2 = { Pt(cx + 46, cy), Pt(cx + 6, cy), Pt(cx + 8, cy + 16) };
        PointF[] f3 = { Pt(cx - 38, cy), Pt(cx - 28, cy - 6), Pt(cx + 8, cy - 16), Pt(cx + 6, cy) };
        PointF[] f4 = { Pt(cx - 38, cy), Pt(cx + 6, cy), Pt(cx + 8, cy + 16), Pt(cx - 28, cy + 6) };

        using (var b1 = new SolidBrush(Mix(cCyan, cCore, 0.35 + shimmer * 0.3)))
        using (var b2 = new SolidBrush(Mix(cPink, cViolet, 0.4 + (1 - shimmer) * 0.3)))
        using (var b3 = new SolidBrush(Mix(cViolet, cCyan, shimmer * 0.6)))
        using (var b4 = new SolidBrush(Darken(cViolet, 0.55)))
        using (var pen = new Pen(Col(245, cCore), 1.8f))
        {
            g.FillPolygon(b3, f3);
            g.FillPolygon(b4, f4);
            g.FillPolygon(b1, f1);
            g.FillPolygon(b2, f2);
            g.DrawPolygon(pen, shard);
            g.DrawLine(pen, Pt(cx - 38, cy), Pt(cx + 46, cy));
            g.DrawLine(pen, Pt(cx + 8, cy - 16), Pt(cx + 8, cy + 16));
        }

        // Orbiting prism mini-shards
        for (int i = 0; i < 3; i++)
        {
            double u = ((i / 3.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = cx + 10 - u * 54.0;
            double sy = cy + Math.Sin(u * Math.PI * 2.0 + i * 2.0) * 16.0;
            DrawStarGlint(g, sx, sy, 7.0 * (1.0 - u * 0.3), 3.0, phase + i, i % 2 == 0 ? cCyan : cPink, cCore, (int)((1.0 - u * 0.5) * 235));
        }
    }

    private static void RenderAstralStarFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cGold = Hex("ffd848");
        Color cViolet = Hex("c854ff");
        Color cAmber = Hex("ff8828");
        Color cCore = Hex("fffef0");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Twin braided cosmic comet tail
        DrawWavyRibbon(g, cx - 58, cx + 12, cy, 8.0, 1.5, phase, 2.0, 11.0, cViolet, cGold, 210);
        DrawWavyRibbon(g, cx - 54, cx + 10, cy, 6.0, 1.5, phase + Math.PI, 1.5, 9.0, cAmber, cCore, 200);

        double ox = cx + 12, oy = cy;
        DrawGlow(g, ox, oy, 34 + pulse * 4, 34 + pulse * 4, cGold, cViolet, 200, 115);

        // Rotating 8-point celestial star
        var outerStar = new PointF[16];
        var innerStar = new PointF[16];
        for (int k = 0; k < 16; k++)
        {
            double ang = phase * 0.5 + k * Math.PI / 8.0;
            double r = (k % 4 == 0) ? (24.0 + pulse * 3.0) : ((k % 2 == 0) ? 15.0 : 7.5);
            outerStar[k] = Pt(ox + Math.Cos(ang) * r, oy + Math.Sin(ang) * r);
            innerStar[k] = Pt(ox + Math.Cos(ang) * r * 0.56, oy + Math.Sin(ang) * r * 0.56);
        }
        using (var brOut = new SolidBrush(cGold))
        using (var brIn = new SolidBrush(cCore))
        using (var penOut = new Pen(Col(230, cViolet), 2.0f))
        {
            g.FillPolygon(brOut, outerStar);
            g.DrawPolygon(penOut, outerStar);
            g.FillPolygon(brIn, innerStar);
        }
        DrawShockRing(g, ox, oy, 18.0 + pulse * 3, 18.0 + pulse * 3, 1.8, cViolet, cGold, 165);

        for (int s = 0; s < 5; s++)
        {
            double u = ((s / 5.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = ox - 16 - u * 44.0;
            double sy = cy + Math.Sin(u * 8.0 + s * 1.9) * 14.0;
            DrawStarGlint(g, sx, sy, 5.5 * (1.0 - u * 0.4), 2.5, phase, s % 2 == 0 ? cGold : cViolet, cCore, (int)((1.0 - u) * 240));
        }
    }

    private static void RenderCrimsonWaveFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDark = Hex("540618");
        Color cCrimson = Hex("ff2248");
        Color cAmber = Hex("ff884c");
        Color cCore = Hex("fff6e4");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Trailing crimson slash speedlines
        DrawGlow(g, cx + 6, cy, 42, 52, cCrimson, cDark, 155, 85);
        for (int i = -2; i <= 2; i++)
        {
            double u = ((i + 2) * 0.2 + phase / (Math.PI * 2.0)) % 1.0;
            double yOff = i * 16.0;
            double len = 34.0 + (1.0 - Math.Abs(i) * 0.25) * 24.0;
            DrawTaperedStreak(g, cx + 10 - len - u * 10, cy + yOff, cx + 22 - Math.Abs(i) * 4, cy + yOff * 0.9, 3.2, cCrimson, cAmber, 185);
        }

        // Main sweeping crescent sword-slash wave curving forward (+X)
        DrawCrescentArc(g, cx - 10, cy, 42.0 + pulse * 2.5, 22.0 + pulse * 2.0, -76.0, 152.0, cDark, cCrimson, cCore, 245);
        // Secondary inner energy crescent
        DrawCrescentArc(g, cx - 22, cy, 34.0, 11.0, -64.0, 128.0, cDark, cAmber, cCore, 180);

        // Leading razor glint
        DrawStarGlint(g, cx + 34, cy + Math.Sin(phase) * 8.0, 10.0, 4.5, phase * 0.5, cAmber, cCore, 230);
    }

    private static void RenderIronAnvilFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cGold = Hex("ffb838");
        Color cOrange = Hex("ff6820");
        Color cCore = Hex("fff4cc");

        // Kinetic fiery forge swoosh & spin trail
        DrawGlow(g, cx, cy, 46, 38, cOrange, Hex("501808"), 135, 70);
        DrawTaperedStreak(g, cx - 58, cy - 12, cx + 12, cy - 8, 5.0, cOrange, cGold, 165);
        DrawTaperedStreak(g, cx - 56, cy + 12, cx + 12, cy + 8, 5.0, cOrange, cGold, 165);
        DrawCrescentArc(g, cx + 4, cy, 33.0, 8.0, (phase * 180.0 / Math.PI) - 80.0, 150.0, Hex("782808"), cGold, cCore, 190);

        // Spinning forged iron anvil! (Complete 360 degree rotation over 8 frames)
        var state = g.Save();
        g.TranslateTransform((float)(cx + 4), (float)cy);
        g.RotateTransform((float)(phase * 180.0 / Math.PI));

        // Iconic blacksmith anvil silhouette
        PointF[] anvilBody = {
            Pt(-28, -11),  // Horn tip
            Pt(-10, -15),  // Horn shoulder
            Pt(24, -15),   // Top face right
            Pt(26, -6),    // Heel drop
            Pt(14, -3),    // Heel undercut
            Pt(11, 7),     // Waist right
            Pt(20, 13),    // Base flare right
            Pt(22, 18),    // Foot right
            Pt(-18, 18),   // Foot left
            Pt(-16, 13),   // Base flare left
            Pt(-7, 7),     // Waist left
            Pt(-12, -3)    // Horn underside
        };
        PointF[] topHighlight = {
            Pt(-25, -10.5),
            Pt(-10, -14.5),
            Pt(23, -14.5),
            Pt(24, -9),
            Pt(-10, -8)
        };
        using (var brMetal = new LinearGradientBrush(Pt(0, -16), Pt(0, 20), Hex("909cb0"), Hex("2c323e")))
        using (var brTop = new LinearGradientBrush(Pt(-24, -15), Pt(24, -10), Hex("e4ecf8"), Hex("8e9cb2")))
        using (var penOutline = new Pen(Hex("141820"), 2.4f))
        using (var penRim = new Pen(Col(220, cGold), 1.6f))
        {
            penOutline.LineJoin = LineJoin.Round;
            g.FillPolygon(brMetal, anvilBody);
            g.FillPolygon(brTop, topHighlight);
            g.DrawPolygon(penOutline, anvilBody);
            // Glowing forge rune etched on the anvil waist
            g.DrawLine(penRim, Pt(-3, -6), Pt(6, -6));
            g.DrawLine(penRim, Pt(1.5, -9), Pt(1.5, 4));
            g.DrawLine(penRim, Pt(-4, 0), Pt(7, 0));
        }
        g.Restore(state);

        // Flying molten forge sparks
        for (int s = 0; s < 5; s++)
        {
            double u = ((s / 5.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = cx - 4 - u * 48.0;
            double sy = cy + Math.Sin(u * 10.0 + s * 2.4) * 18.0;
            DrawStarGlint(g, sx, sy, 5.5 * (1.0 - u * 0.4), 2.5, u * 4.0, cOrange, cCore, (int)((1.0 - u) * 235));
        }
    }

    private static void RenderRangerBoltFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDark = Hex("0c4838");
        Color cEmerald = Hex("38eeaa");
        Color cMint = Hex("d8fff0");
        Color cCore = Hex("ffffff");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Emerald wind slipstream ribbons
        DrawGlow(g, cx + 6, cy, 48, 18, cEmerald, cDark, 145, 70);
        DrawWavyRibbon(g, cx - 58, cx + 24, cy, 6.0, 1.5, phase, 1.5, 7.5, cDark, cEmerald, 195);

        // Sleek dark-steel bolt shaft
        using (var brShaft = new LinearGradientBrush(Pt(cx - 42, cy - 3), Pt(cx - 42, cy + 3), Hex("6e8880"), Hex("243430")))
        using (var penOut = new Pen(Hex("101c1a"), 1.6f))
        {
            g.FillRectangle(brShaft, (float)(cx - 42), (float)(cy - 2.6), 68f, 5.2f);
            g.DrawRectangle(penOut, (float)(cx - 42), (float)(cy - 2.6), 68f, 5.2f);
        }
        // Glowing emerald energy fletching
        PointF[] fletchTop = { Pt(cx - 46, cy - 11), Pt(cx - 24, cy - 3), Pt(cx - 36, cy - 3) };
        PointF[] fletchBot = { Pt(cx - 46, cy + 11), Pt(cx - 24, cy + 3), Pt(cx - 36, cy + 3) };
        using (var brF = new SolidBrush(cEmerald))
        using (var pF = new Pen(cMint, 1.2f))
        {
            g.FillPolygon(brF, fletchTop); g.DrawPolygon(pF, fletchTop);
            g.FillPolygon(brF, fletchBot); g.DrawPolygon(pF, fletchBot);
        }
        // Razor silver-emerald broadhead
        PointF[] head = {
            Pt(cx + 50, cy),
            Pt(cx + 22, cy - 10),
            Pt(cx + 28, cy),
            Pt(cx + 22, cy + 10)
        };
        using (var brH = new LinearGradientBrush(Pt(cx + 22, cy - 10), Pt(cx + 50, cy + 10), cMint, cEmerald))
        using (var penH = new Pen(Hex("14382c"), 1.6f))
        {
            g.FillPolygon(brH, head);
            g.DrawPolygon(penH, head);
        }
        DrawTaperedStreak(g, cx - 22, cy, cx + 52, cy, 3.0 + pulse, cEmerald, cCore, 210);
        DrawStarGlint(g, cx + 46, cy, 8.5 + pulse * 2.5, 4.0, phase * 0.5, cEmerald, cCore, 230);
    }

    private static void RenderPiercingRailFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDeep = Hex("0a3c78");
        Color cCyan = Hex("40e0ff");
        Color cCore = Hex("ffffff");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        DrawGlow(g, cx + 4, cy, 56, 20, cCyan, cDeep, 175, 95);

        // Mach shock cones
        for (int r = 0; r < 2; r++)
        {
            double u = ((r * 0.5) + phase / (Math.PI * 2.0)) % 1.0;
            double rx = cx + 26 - u * 58.0;
            DrawShockRing(g, rx, cy, 4.0 + u * 2.5, 10.0 + u * 15.0, 2.2, cCyan, cCore, (int)(Math.Sin(u * Math.PI) * 225));
        }

        // High-energy rail core beam + hardened spearhead
        DrawTaperedStreak(g, cx - 58, cy, cx + 56, cy, 9.5 + pulse * 2.0, cCyan, cCore, 245);

        // Crackling lightning arcs wrapping the shaft
        var pts = new PointF[11];
        for (int i = 0; i <= 10; i++)
        {
            double u = i / 10.0;
            double x = cx - 48 + u * 96.0;
            double jag = ((i % 2 == 0) ? 1.0 : -1.0) * (5.0 + 6.0 * Math.Sin(phase * 2.0 + i * 1.7)) * Math.Sin(u * Math.PI);
            pts[i] = Pt(x, cy + jag);
        }
        using (var pGlow = new Pen(Col(150, cCyan), 4.0f))
        using (var pCore = new Pen(Col(240, cCore), 1.6f))
        {
            g.DrawLines(pGlow, pts);
            g.DrawLines(pCore, pts);
        }
        DrawStarGlint(g, cx + 50, cy, 12.0 + pulse * 3.0, 5.5, phase, cCyan, cCore, 250);
    }

    private static void RenderShadowBoltFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cVoid = Hex("1c082c");
        Color cViolet = Hex("9a30ff");
        Color cCrimson = Hex("ff2058");
        Color cCore = Hex("ffd8e8");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Dark void aura + writhing tendrils
        DrawGlow(g, cx, cy, 54, 28, cCrimson, cVoid, 165, 120);
        DrawWavyRibbon(g, cx - 58, cx + 18, cy, 9.0, 1.5, phase, 2.5, 11.0, cVoid, cViolet, 225);
        DrawWavyRibbon(g, cx - 56, cx + 16, cy, 7.0, 2.0, phase + Math.PI, 2.0, 8.5, cVoid, cCrimson, 225);

        // Menacing jagged obsidian-crimson shadow lance
        PointF[] outer = {
            Pt(cx + 54, cy),
            Pt(cx + 14, cy - 15),
            Pt(cx + 2, cy - 8),
            Pt(cx - 18, cy - 13),
            Pt(cx - 48, cy),
            Pt(cx - 18, cy + 13),
            Pt(cx + 2, cy + 8),
            Pt(cx + 14, cy + 15)
        };
        PointF[] inner = {
            Pt(cx + 46, cy),
            Pt(cx + 12, cy - 6 - pulse),
            Pt(cx - 34, cy),
            Pt(cx + 12, cy + 6 + pulse)
        };
        using (var brVoid = new LinearGradientBrush(Pt(cx - 48, cy), Pt(cx + 54, cy), cVoid, Hex("501038")))
        using (var penEdge = new Pen(Col(240, cCrimson), 2.2f))
        using (var brCore = new LinearGradientBrush(Pt(cx - 34, cy), Pt(cx + 46, cy), cViolet, cCore))
        {
            g.FillPolygon(brVoid, outer);
            g.DrawPolygon(penEdge, outer);
            g.FillPolygon(brCore, inner);
        }
        DrawStarGlint(g, cx + 44, cy, 10.5 + pulse * 3.0, 4.5, -phase, cCrimson, cCore, 240);
    }

    private static void RenderVenomDartFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDark = Hex("1c4c10");
        Color cToxic = Hex("78f028");
        Color cCore = Hex("e8ff98");
        double wobble = Math.Sin(phase) * 2.5;

        DrawGlow(g, cx + 4, cy, 46, 22, cToxic, cDark, 155, 85);
        DrawWavyRibbon(g, cx - 56, cx + 14, cy, 6.5, 2.0, phase, 2.0, 10.0, cDark, cToxic, 200);

        // Elongated corrosive acid globule / barbed venom dart
        PointF[] blob = {
            Pt(cx + 46, cy),
            Pt(cx + 22, cy - 12 - wobble * 0.4),
            Pt(cx - 2, cy - 11 + wobble * 0.4),
            Pt(cx - 34, cy - 5),
            Pt(cx - 50, cy),
            Pt(cx - 34, cy + 5),
            Pt(cx - 2, cy + 11 - wobble * 0.4),
            Pt(cx + 22, cy + 12 + wobble * 0.4)
        };
        using (var path = new GraphicsPath())
        {
            path.AddClosedCurve(blob, 0.45f);
            using (var br = new LinearGradientBrush(Pt(cx - 50, cy), Pt(cx + 46, cy), cDark, cToxic))
            using (var pen = new Pen(Hex("103008"), 2.0f))
            {
                g.FillPath(br, path);
                g.DrawPath(pen, path);
            }
        }
        // Bright glowing acid inner core
        DrawGlow(g, cx + 16, cy, 18, 7.5, cCore, cToxic, 235, 175);

        // Peeling toxic droplets & bubbles
        for (int i = 0; i < 5; i++)
        {
            double u = ((i / 5.0) + phase / (Math.PI * 2.0)) % 1.0;
            double dx = cx + 6 - u * 54.0;
            double dy = cy + Math.Sin(u * 7.0 + i * 2.3) * (9.0 + u * 10.0);
            double r = (4.8 - u * 2.5);
            using (var br = new SolidBrush(Col((int)((1.0 - u * 0.5) * 235), i % 2 == 0 ? cToxic : cCore)))
            using (var pen = new Pen(Col((int)((1.0 - u * 0.5) * 200), cDark), 1.2f))
            {
                g.FillEllipse(br, (float)(dx - r), (float)(dy - r), (float)(r * 2), (float)(r * 2));
                g.DrawEllipse(pen, (float)(dx - r), (float)(dy - r), (float)(r * 2), (float)(r * 2));
            }
        }
    }

    private static void RenderSoulWispFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDeep = Hex("0a4448");
        Color cTeal = Hex("38f4c8");
        Color cCore = Hex("e8fff8");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Twin sinuous spectral spirit tails
        DrawGlow(g, cx + 6, cy, 46, 30, cTeal, cDeep, 165, 85);
        DrawWavyRibbon(g, cx - 58, cx + 16, cy - 3, 9.5, 1.5, phase, 1.5, 12.0, cDeep, cTeal, 215);
        DrawWavyRibbon(g, cx - 54, cx + 14, cy + 4, 8.5, 1.5, phase + Math.PI * 0.85, 1.5, 10.0, cDeep, Hex("78ffe4"), 195);

        // Teardrop ghostly wisp head
        double hx = cx + 16, hy = cy;
        PointF[] headPts = {
            Pt(hx + 24, hy),
            Pt(hx + 12, hy - 17 - pulse * 1.5),
            Pt(hx - 10, hy - 14),
            Pt(hx - 28, hy - 5),
            Pt(hx - 10, hy + 14),
            Pt(hx + 12, hy + 17 + pulse * 1.5)
        };
        using (var path = new GraphicsPath())
        {
            path.AddClosedCurve(headPts, 0.5f);
            using (var br = new PathGradientBrush(path))
            {
                br.CenterPoint = Pt(hx + 4, hy);
                var cb = new ColorBlend(3);
                cb.Positions = new float[] { 0.0f, 0.55f, 1.0f };
                cb.Colors = new Color[] { Col(175, cDeep), cTeal, cCore };
                br.InterpolationColors = cb;
                g.FillPath(br, path);
            }
        }
        // Subtle spectral wisp eyes pointing forward
        using (var brEye = new SolidBrush(Col(205, cDeep)))
        {
            g.FillEllipse(brEye, (float)(hx + 5), (float)(hy - 7.5), 6.5f, 4.5f);
            g.FillEllipse(brEye, (float)(hx + 5), (float)(hy + 3.0), 6.5f, 4.5f);
        }
        // Floating spirit embers
        for (int i = 0; i < 4; i++)
        {
            double u = ((i / 4.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = hx - 12 - u * 48.0;
            double sy = cy + Math.Sin(u * 8.0 + i * 2.0) * 16.0;
            DrawGlow(g, sx, sy, 6.0 * (1.0 - u * 0.4), 6.0 * (1.0 - u * 0.4), cCore, cTeal, (int)((1.0 - u) * 230), (int)((1.0 - u) * 140));
        }
    }

    private static void RenderFrostShardFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDeep = Hex("105498");
        Color cIce = Hex("5cd8ff");
        Color cLight = Hex("d8f8ff");
        Color cCore = Hex("ffffff");
        double shimmer = 0.5 + 0.5 * Math.Sin(phase);

        DrawGlow(g, cx + 4, cy, 48, 22, cIce, cDeep, 155, 80);
        DrawWavyRibbon(g, cx - 56, cx + 16, cy, 5.0, 1.5, phase, 1.5, 9.0, cDeep, cIce, 175);

        // Jagged glacier icicle spear
        PointF[] ice = {
            Pt(cx + 52, cy),
            Pt(cx + 18, cy - 13),
            Pt(cx + 4, cy - 8),
            Pt(cx - 12, cy - 15),
            Pt(cx - 42, cy - 4),
            Pt(cx - 50, cy),
            Pt(cx - 42, cy + 4),
            Pt(cx - 12, cy + 15),
            Pt(cx + 4, cy + 8),
            Pt(cx + 18, cy + 13)
        };
        PointF[] topFacet = {
            Pt(cx + 52, cy),
            Pt(cx + 18, cy - 13),
            Pt(cx + 4, cy - 8),
            Pt(cx - 12, cy - 15),
            Pt(cx - 42, cy - 4),
            Pt(cx - 50, cy),
            Pt(cx + 12, cy)
        };
        using (var brBot = new LinearGradientBrush(Pt(cx - 52, cy), Pt(cx + 54, cy), cDeep, cIce))
        using (var brTop = new LinearGradientBrush(Pt(cx - 52, cy - 15), Pt(cx + 54, cy), cIce, cCore))
        using (var pen = new Pen(Col(240, cLight), 1.8f))
        {
            g.FillPolygon(brBot, ice);
            g.FillPolygon(brTop, topFacet);
            g.DrawPolygon(pen, ice);
            g.DrawLine(pen, Pt(cx - 44, cy), Pt(cx + 50, cy));
        }

        // Trailing snowflakes / frost crystals
        for (int i = 0; i < 4; i++)
        {
            double u = ((i / 4.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = cx + 4 - u * 52.0;
            double sy = cy + Math.Sin(u * 7.5 + i * 2.2) * 16.0;
            DrawStarGlint(g, sx, sy, 6.0 * (1.0 - u * 0.35), 4.0 * (1.0 - u * 0.35), phase + i, cIce, cCore, (int)((1.0 - u * 0.4) * 235));
        }
        DrawStarGlint(g, cx + 46, cy, 9.0 + shimmer * 3.0, 4.5, phase * 0.5, cIce, cCore, 235);
    }

    private static void RenderEmberBoltFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDark = Hex("6a1008");
        Color cRed = Hex("ff3418");
        Color cGold = Hex("ffbe38");
        Color cCore = Hex("fffce0");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        // Roaring flame plume tail
        DrawGlow(g, cx + 4, cy, 52, 26, cRed, cDark, 175, 95);
        DrawWavyRibbon(g, cx - 58, cx + 22, cy, 8.5, 2.0, phase, 2.0, 14.0, cRed, cGold, 225);
        DrawWavyRibbon(g, cx - 54, cx + 18, cy, 6.0, 2.5, phase + Math.PI, 1.5, 10.0, cDark, cRed, 215);

        // Molten spear/arrow head wreathed in fire
        PointF[] flameShell = {
            Pt(cx + 52, cy),
            Pt(cx + 20, cy - 15 - pulse * 2.0),
            Pt(cx - 10, cy - 10),
            Pt(cx - 44, cy),
            Pt(cx - 10, cy + 10),
            Pt(cx + 20, cy + 15 + pulse * 2.0)
        };
        PointF[] hotCore = {
            Pt(cx + 46, cy),
            Pt(cx + 16, cy - 7.5),
            Pt(cx - 24, cy),
            Pt(cx + 16, cy + 7.5)
        };
        using (var brFlame = new LinearGradientBrush(Pt(cx - 44, cy), Pt(cx + 52, cy), cRed, cGold))
        using (var brCore = new LinearGradientBrush(Pt(cx - 24, cy), Pt(cx + 46, cy), cGold, cCore))
        {
            g.FillPolygon(brFlame, flameShell);
            g.FillPolygon(brCore, hotCore);
        }

        // Flying glowing cinders
        for (int i = 0; i < 6; i++)
        {
            double u = ((i / 6.0) + phase / (Math.PI * 2.0)) % 1.0;
            double sx = cx + 12 - u * 58.0;
            double sy = cy + Math.Sin(u * 10.0 + i * 2.5) * (10.0 + u * 10.0);
            DrawStarGlint(g, sx, sy, 5.0 * (1.0 - u * 0.4), 2.5, u * 3.0, cRed, cCore, (int)((1.0 - u) * 240));
        }
    }

    private static void RenderCrimsonOrbFlight(Graphics g, double cx, double cy, double phase)
    {
        Color cDark = Hex("4a0414");
        Color cCrimson = Hex("ff204c");
        Color cGold = Hex("ffaa38");
        Color cCore = Hex("fff6dc");
        double pulse = 0.5 + 0.5 * Math.Sin(phase);

        DrawWavyRibbon(g, cx - 58, cx + 10, cy, 8.0, 1.5, phase, 2.0, 12.0, cDark, cCrimson, 220);
        DrawWavyRibbon(g, cx - 54, cx + 8, cy, 6.0, 2.0, phase + Math.PI, 1.5, 9.0, cCrimson, cGold, 200);

        double ox = cx + 12, oy = cy;
        double rOrb = 19.0 + pulse * 2.5;
        DrawGlow(g, ox, oy, rOrb * 1.9, rOrb * 1.7, cCrimson, cDark, 195, 110);

        // Rotating solar-blood flare petals around sphere
        for (int i = 0; i < 4; i++)
        {
            double a = phase + i * Math.PI * 0.5;
            DrawCrescentArc(g, ox, oy, rOrb + 4.0, 6.0, a * 180.0 / Math.PI, 68.0, cDark, cCrimson, cGold, 220);
        }

        // Molten plasma sphere
        using (var path = new GraphicsPath())
        {
            path.AddEllipse((float)(ox - rOrb), (float)(oy - rOrb), (float)(rOrb * 2), (float)(rOrb * 2));
            using (var br = new PathGradientBrush(path))
            {
                br.CenterPoint = Pt(ox + 3, oy - 2);
                var cb = new ColorBlend(4);
                cb.Positions = new float[] { 0.0f, 0.35f, 0.72f, 1.0f };
                cb.Colors = new Color[] { cDark, cCrimson, cGold, cCore };
                br.InterpolationColors = cb;
                g.FillEllipse(br, (float)(ox - rOrb), (float)(oy - rOrb), (float)(rOrb * 2), (float)(rOrb * 2));
            }
        }
        DrawStarGlint(g, ox + 2, oy, 11.0 + pulse * 3.0, 5.0, -phase, cGold, cCore, 235);
    }

    // ==================== IMPACT FRAME RENDERERS (160x160, 8 frames one-shot) ====================

    private static void RenderImpact(Graphics g, string style, double cx, double cy, double t)
    {
        // t goes 0.0 -> 1.0 across 8 frames
        double expand = EaseOutExpo(t);
        double fade = Math.Pow(1.0 - Clamp01((t - 0.18) / 0.82), 1.35);
        int aMain = Clamp((int)(250.0 * fade));
        if (aMain <= 2) return;

        Color cDeep, cMain, cAccent, cCore = Hex("ffffff");
        switch (style)
        {
            case "arcane_orb":    cDeep = Hex("381478"); cMain = Hex("a854ff"); cAccent = Hex("68f0ff"); break;
            case "arcane_lance":  cDeep = Hex("380c80"); cMain = Hex("b860ff"); cAccent = Hex("74f4ff"); break;
            case "prism_shard":   cDeep = Hex("501888"); cMain = Hex("ff6ce8"); cAccent = Hex("68f8ff"); break;
            case "astral_star":   cDeep = Hex("5a1c88"); cMain = Hex("ffd848"); cAccent = Hex("d868ff"); break;
            case "crimson_wave":  cDeep = Hex("540618"); cMain = Hex("ff2248"); cAccent = Hex("ff9450"); break;
            case "iron_anvil":    cDeep = Hex("4c2410"); cMain = Hex("ffb838"); cAccent = Hex("98a8bc"); break;
            case "ranger_bolt":   cDeep = Hex("0c4838"); cMain = Hex("38eeaa"); cAccent = Hex("c8ffe8"); break;
            case "piercing_rail": cDeep = Hex("0a3c78"); cMain = Hex("40e0ff"); cAccent = Hex("d4f8ff"); break;
            case "shadow_bolt":   cDeep = Hex("1c082c"); cMain = Hex("ff2058"); cAccent = Hex("a038ff"); break;
            case "venom_dart":    cDeep = Hex("18480c"); cMain = Hex("78f028"); cAccent = Hex("dcff88"); break;
            case "soul_wisp":     cDeep = Hex("0a4448"); cMain = Hex("38f4c8"); cAccent = Hex("c8fff4"); break;
            case "frost_shard":   cDeep = Hex("105498"); cMain = Hex("5cd8ff"); cAccent = Hex("e4faff"); break;
            case "ember_bolt":    cDeep = Hex("6a1008"); cMain = Hex("ff4418"); cAccent = Hex("ffca42"); break;
            default:              cDeep = Hex("4a0414"); cMain = Hex("ff204c"); cAccent = Hex("ffaa38"); break;
        }

        // Volumetric flash glow
        double rGlow = 20.0 + expand * 52.0;
        DrawGlow(g, cx, cy, rGlow, rGlow, cCore, cMain, (int)(aMain * 0.85), (int)(aMain * 0.58));

        // Expanding shockwave ring
        double rRing = 12.0 + expand * 54.0;
        DrawShockRing(g, cx, cy, rRing, rRing, Math.Max(1.8, (1.0 - t) * 7.5), cMain, cCore, aMain);

        // Style-specific signature impact elements
        if (style == "crimson_wave" || style == "shadow_bolt")
        {
            // Dramatic X-cross slash bursts
            double len = 24.0 + expand * 46.0;
            double w = Math.Max(2.0, (1.0 - t) * 11.0);
            DrawTaperedStreak(g, cx - len * 0.8, cy - len * 0.6, cx + len * 0.8, cy + len * 0.6, w, cMain, cCore, aMain);
            DrawTaperedStreak(g, cx - len * 0.8, cy + len * 0.6, cx + len * 0.8, cy - len * 0.6, w * 0.85, cAccent, cCore, aMain);
        }
        else if (style == "iron_anvil")
        {
            // Heavy seismic shockwave + flying rock/iron chunks
            DrawShockRing(g, cx, cy, rRing * 1.05, rRing * 0.68, Math.Max(2.0, (1.0 - t) * 9.0), cMain, cCore, aMain);
            for (int i = 0; i < 8; i++)
            {
                double ang = i * Math.PI / 4.0 + 0.25;
                double dist = 14.0 + expand * (42.0 + (i % 3) * 10.0);
                double px = cx + Math.Cos(ang) * dist;
                double py = cy + Math.Sin(ang) * dist;
                double sz = (7.5 - t * 4.0) * (0.75 + (i % 2) * 0.35);
                using (var br = new SolidBrush(Col(aMain, i % 2 == 0 ? Hex("647082") : cMain)))
                {
                    g.FillRectangle(br, (float)(px - sz * 0.5), (float)(py - sz * 0.5), (float)sz, (float)sz);
                }
            }
        }
        else if (style == "venom_dart")
        {
            // Toxic acid splash blobs + popping bubbles
            for (int i = 0; i < 10; i++)
            {
                double ang = i * Math.PI * 2.0 / 10.0 + 0.15;
                double dist = 10.0 + expand * (36.0 + (i % 3) * 14.0);
                double px = cx + Math.Cos(ang) * dist;
                double py = cy + Math.Sin(ang) * dist;
                double r = (8.5 - t * 4.5) * (0.65 + (i % 3) * 0.25);
                using (var br = new SolidBrush(Col(aMain, i % 2 == 0 ? cMain : cAccent)))
                using (var pen = new Pen(Col((int)(aMain * 0.8), cDeep), 1.4f))
                {
                    g.FillEllipse(br, (float)(px - r), (float)(py - r), (float)(r * 2), (float)(r * 2));
                    g.DrawEllipse(pen, (float)(px - r), (float)(py - r), (float)(r * 2), (float)(r * 2));
                }
            }
        }
        else if (style == "frost_shard" || style == "prism_shard" || style == "arcane_lance")
        {
            // Sharp radiating crystal / ice splinters
            for (int i = 0; i < 8; i++)
            {
                double ang = i * Math.PI / 4.0 + (style == "frost_shard" ? 0.0 : 0.22);
                double d1 = 10.0 + expand * 20.0;
                double d2 = 24.0 + expand * (42.0 + (i % 2) * 10.0);
                Color col = (i % 2 == 0) ? cMain : cAccent;
                DrawTaperedStreak(g, cx + Math.Cos(ang) * d1, cy + Math.Sin(ang) * d1, cx + Math.Cos(ang) * d2, cy + Math.Sin(ang) * d2, Math.Max(1.6, (1.0 - t) * 7.0), col, cCore, aMain);
            }
        }
        else if (style == "piercing_rail")
        {
            // Jagged electric lightning arcs radiating outward
            for (int i = 0; i < 6; i++)
            {
                double ang = i * Math.PI / 3.0 + t * 0.4;
                var pts = new PointF[5];
                for (int k = 0; k < 5; k++)
                {
                    double u = k / 4.0;
                    double d = 8.0 + u * (18.0 + expand * 48.0);
                    double perp = ((k % 2 == 0) ? 1.0 : -1.0) * 7.0 * Math.Sin(u * Math.PI);
                    pts[k] = Pt(cx + Math.Cos(ang) * d - Math.Sin(ang) * perp, cy + Math.Sin(ang) * d + Math.Cos(ang) * perp);
                }
                using (var p1 = new Pen(Col((int)(aMain * 0.8), cMain), 3.2f))
                using (var p2 = new Pen(Col(aMain, cCore), 1.4f))
                {
                    g.DrawLines(p1, pts);
                    g.DrawLines(p2, pts);
                }
            }
        }
        else
        {
            // Radiating energy rays + orbiting rune/flame/soul shards
            int rays = (style == "astral_star") ? 8 : 6;
            for (int i = 0; i < rays; i++)
            {
                double ang = i * Math.PI * 2.0 / rays + t * 0.55;
                double d1 = 8.0 + expand * 16.0;
                double d2 = 22.0 + expand * (44.0 + (i % 2) * 10.0);
                DrawTaperedStreak(g, cx + Math.Cos(ang) * d1, cy + Math.Sin(ang) * d1, cx + Math.Cos(ang) * d2, cy + Math.Sin(ang) * d2, Math.Max(1.5, (1.0 - t) * 7.5), i % 2 == 0 ? cMain : cAccent, cCore, aMain);
            }
        }

        // Peak central flash star (brightest in frames 0-3)
        if (t < 0.72)
        {
            double starFade = 1.0 - (t / 0.72);
            DrawStarGlint(g, cx, cy, 18.0 + expand * 28.0, 8.0 + expand * 12.0, t * 1.4, cAccent, cCore, (int)(255 * starFade));
        }

        // Scattering micro-sparks
        for (int s = 0; s < 8; s++)
        {
            double ang = s * 0.785398 + 0.37;
            double dist = 12.0 + EaseOutCubic(t) * (36.0 + (s % 3) * 14.0);
            double sx = cx + Math.Cos(ang) * dist;
            double sy = cy + Math.Sin(ang) * dist;
            DrawStarGlint(g, sx, sy, 5.5 * (1.0 - t * 0.5), 2.2, ang, s % 2 == 0 ? cMain : cAccent, cCore, aMain);
        }
    }

    public static void GenerateAll(string outDir)
    {
        string[] styles = {
            "arcane_orb",
            "arcane_lance",
            "prism_shard",
            "astral_star",
            "crimson_wave",
            "iron_anvil",
            "ranger_bolt",
            "piercing_rail",
            "shadow_bolt",
            "venom_dart",
            "soul_wisp",
            "frost_shard",
            "ember_bolt",
            "crimson_orb"
        };

        const int flyFrames = 8;
        const int flySize = 128;
        const int impFrames = 8;
        const int impSize = 160;

        foreach (string style in styles)
        {
            // 1. Flight strip (1024 x 128)
            using (var bmp = new Bitmap(flySize * flyFrames, flySize, PixelFormat.Format32bppArgb))
            using (var g = Graphics.FromImage(bmp))
            {
                SetupGraphics(g);
                g.Clear(Color.Transparent);
                for (int f = 0; f < flyFrames; f++)
                {
                    double phase = (f / (double)flyFrames) * Math.PI * 2.0;
                    double cx = f * flySize + flySize * 0.5;
                    double cy = flySize * 0.5;
                    g.SetClip(new Rectangle(f * flySize, 0, flySize, flySize));
                    switch (style)
                    {
                        case "arcane_orb":    RenderArcaneOrbFlight(g, cx, cy, phase); break;
                        case "arcane_lance":  RenderArcaneLanceFlight(g, cx, cy, phase); break;
                        case "prism_shard":   RenderPrismShardFlight(g, cx, cy, phase); break;
                        case "astral_star":   RenderAstralStarFlight(g, cx, cy, phase); break;
                        case "crimson_wave":  RenderCrimsonWaveFlight(g, cx, cy, phase); break;
                        case "iron_anvil":    RenderIronAnvilFlight(g, cx, cy, phase); break;
                        case "ranger_bolt":   RenderRangerBoltFlight(g, cx, cy, phase); break;
                        case "piercing_rail": RenderPiercingRailFlight(g, cx, cy, phase); break;
                        case "shadow_bolt":   RenderShadowBoltFlight(g, cx, cy, phase); break;
                        case "venom_dart":    RenderVenomDartFlight(g, cx, cy, phase); break;
                        case "soul_wisp":     RenderSoulWispFlight(g, cx, cy, phase); break;
                        case "frost_shard":   RenderFrostShardFlight(g, cx, cy, phase); break;
                        case "ember_bolt":    RenderEmberBoltFlight(g, cx, cy, phase); break;
                        case "crimson_orb":   RenderCrimsonOrbFlight(g, cx, cy, phase); break;
                    }
                    g.ResetClip();
                }
                bmp.Save(Path.Combine(outDir, style + "_fly_sheet.png"), ImageFormat.Png);
            }

            // 2. Impact strip (1280 x 160)
            using (var bmp = new Bitmap(impSize * impFrames, impSize, PixelFormat.Format32bppArgb))
            using (var g = Graphics.FromImage(bmp))
            {
                SetupGraphics(g);
                g.Clear(Color.Transparent);
                for (int f = 0; f < impFrames; f++)
                {
                    double t = f / (double)(impFrames - 1);
                    double cx = f * impSize + impSize * 0.5;
                    double cy = impSize * 0.5;
                    g.SetClip(new Rectangle(f * impSize, 0, impSize, impSize));
                    RenderImpact(g, style, cx, cy, t);
                    g.ResetClip();
                }
                bmp.Save(Path.Combine(outDir, style + "_impact_sheet.png"), ImageFormat.Png);
            }
        }
    }
}
'@

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies @('System.Drawing')
[ProjectileAssetGenerator]::GenerateAll($outDir)
Write-Host "Generated 28 animated projectile sheets (14 flight + 14 impact = 224 frames) in $outDir"
