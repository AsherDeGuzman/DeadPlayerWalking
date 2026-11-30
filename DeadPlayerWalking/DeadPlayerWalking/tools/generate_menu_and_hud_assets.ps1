Add-Type -AssemblyName System.Drawing

$csharp = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class MenuAndHudAssetGenerator
{
    private static PointF[] Pts(params float[] c)
    {
        PointF[] p = new PointF[c.Length / 2];
        for (int i = 0; i < p.Length; i++) p[i] = new PointF(c[i * 2], c[i * 2 + 1]);
        return p;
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

    private static ImageAttributes MakeTint(Color tint, float brightness, float alpha = 1f)
    {
        ImageAttributes ia = new ImageAttributes();
        float r = (tint.R / 255f) * brightness;
        float g = (tint.G / 255f) * brightness;
        float b = (tint.B / 255f) * brightness;
        ColorMatrix cm = new ColorMatrix(new float[][] {
            new float[] { r, 0, 0, 0, 0 },
            new float[] { 0, g, 0, 0, 0 },
            new float[] { 0, 0, b, 0, 0 },
            new float[] { 0, 0, 0, alpha, 0 },
            new float[] { 0, 0, 0, 0, 1 }
        });
        ia.SetColorMatrix(cm);
        return ia;
    }

    private static void BlendEmbers(Bitmap canvas, Bitmap embersSrc, float strength, Color tint)
    {
        using (Bitmap scaled = new Bitmap(canvas.Width, canvas.Height, PixelFormat.Format32bppArgb))
        {
            using (Graphics eg = Graphics.FromImage(scaled))
            {
                eg.InterpolationMode = InterpolationMode.HighQualityBicubic;
                eg.DrawImage(embersSrc, 0, 0, canvas.Width, canvas.Height);
            }
            float tr = tint.R / 255f, tg = tint.G / 255f, tb = tint.B / 255f;
            for (int y = 0; y < canvas.Height; y++)
            {
                for (int x = 0; x < canvas.Width; x++)
                {
                    Color e = scaled.GetPixel(x, y);
                    int lum = Math.Max(e.R, Math.Max(e.G, e.B));
                    if (lum < 14) continue;
                    Color b = canvas.GetPixel(x, y);
                    int nr = Math.Min(255, b.R + (int)(e.R * strength * tr));
                    int ng = Math.Min(255, b.G + (int)(e.G * strength * tg));
                    int nb = Math.Min(255, b.B + (int)(e.B * strength * tb));
                    canvas.SetPixel(x, y, Color.FromArgb(b.A, nr, ng, nb));
                }
            }
        }
    }

    private static Bitmap StripWhiteToAlpha(Bitmap src)
    {
        Bitmap dst = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
        for (int y = 0; y < src.Height; y++)
        {
            for (int x = 0; x < src.Width; x++)
            {
                Color c = src.GetPixel(x, y);
                if (c.A == 0) { dst.SetPixel(x, y, Color.Transparent); continue; }
                int minC = Math.Min(c.R, Math.Min(c.G, c.B));
                if (minC > 238)
                {
                    dst.SetPixel(x, y, Color.Transparent);
                }
                else if (minC > 210)
                {
                    int a = (int)((238 - minC) * 255f / 28f);
                    dst.SetPixel(x, y, Color.FromArgb(a, c.R, c.G, c.B));
                }
                else
                {
                    dst.SetPixel(x, y, c);
                }
            }
        }
        return dst;
    }

    private static void DrawBeveledPolygon(Graphics g, PointF[] poly, Color fillTop, Color fillBot, Color borderOuter, Color borderInner, Color rimAccent, float borderWidth = 2.4f)
    {
        float minY = float.MaxValue, maxY = float.MinValue;
        foreach (var pt in poly) { if (pt.Y < minY) minY = pt.Y; if (pt.Y > maxY) maxY = pt.Y; }
        using (LinearGradientBrush bg = new LinearGradientBrush(new PointF(0, minY), new PointF(0, Math.Max(minY + 1f, maxY)), fillTop, fillBot))
            g.FillPolygon(bg, poly);
        using (Pen pOut = new Pen(borderOuter, borderWidth + 2f) { LineJoin = LineJoin.Miter })
            g.DrawPolygon(pOut, poly);
        using (Pen pIn = new Pen(borderInner, borderWidth) { LineJoin = LineJoin.Miter })
            g.DrawPolygon(pIn, poly);
        if (rimAccent.A > 0)
        {
            using (Pen pRim = new Pen(rimAccent, 1.4f))
                g.DrawLine(pRim, poly[0].X + 6f, poly[0].Y + 2f, poly[1].X - 6f, poly[1].Y + 2f);
        }
    }

    private static void DrawRubyStud(Graphics g, float cx, float cy, float r, Color rimColor, Color coreColor)
    {
        PointF[] d = Pts(cx, cy - r, cx + r, cy, cx, cy + r, cx - r, cy);
        using (SolidBrush sb = new SolidBrush(Color.FromArgb(255, 16, 8, 14)))
            g.FillPolygon(sb, Pts(cx, cy - r - 2f, cx + r + 2f, cy, cx, cy + r + 2f, cx - r - 2f, cy));
        using (LinearGradientBrush gb = new LinearGradientBrush(new PointF(cx - r, cy - r), new PointF(cx + r, cy + r), coreColor, rimColor))
            g.FillPolygon(gb, d);
        using (Pen p = new Pen(Color.FromArgb(255, 175, 158, 170), 1.4f))
            g.DrawPolygon(p, d);
        using (SolidBrush glint = new SolidBrush(Color.FromArgb(220, 255, 232, 235)))
            g.FillPolygon(glint, Pts(cx, cy - r * 0.55f, cx + r * 0.35f, cy - r * 0.15f, cx, cy + r * 0.1f, cx - r * 0.35f, cy - r * 0.15f));
    }

    private static void DrawCornerBracket(Graphics g, float x, float y, float dx, float dy, Color steel, Color hi, Color ruby)
    {
        PointF[] L = Pts(
            x, y,
            x + dx * 28f, y,
            x + dx * 22f, y + dy * 6f,
            x + dx * 6f, y + dy * 6f,
            x + dx * 6f, y + dy * 22f,
            x, y + dy * 28f
        );
        using (SolidBrush b = new SolidBrush(steel)) g.FillPolygon(b, L);
        using (Pen p = new Pen(hi, 1.5f)) g.DrawPolygon(p, L);
        DrawRubyStud(g, x + dx * 8f, y + dy * 8f, 4.2f, Color.FromArgb(255, 130, 18, 36), ruby);
    }

    private static void GenerateBackdrops(string menuDir, string assetsRoot)
    {
        string uiDir = Path.Combine(assetsRoot, "UI ASSETS");
        string vfxDir = Path.Combine(assetsRoot, "VISUAL EFFECTS ASSETS");
        string playerDir = Path.Combine(assetsRoot, "PLAYER ASSETS");
        string cutsceneDir = Path.Combine(assetsRoot, "FLOOR CUTSCENE ASSETS");

        using (Bitmap mainMenuSrc = new Bitmap(Path.Combine(uiDir, "Asset 47 — Main menu background.png")))
        using (Bitmap arenaSrc    = new Bitmap(Path.Combine(assetsRoot, "Floor 5 Reveal Cutscenes", "Asset 50 — Floor 5 boss arena background.png")))
        using (Bitmap embersSrc   = new Bitmap(Path.Combine(vfxDir, "Cutscene Embers and Mist Overlay.png")))
        using (Bitmap playerRaw   = new Bitmap(Path.Combine(playerDir, "Asset 01 — Player character base design.png")))
        using (Bitmap echoRaw     = new Bitmap(Path.Combine(playerDir, "Asset 09 — Previous-self character.png")))
        using (Bitmap hallSrc     = new Bitmap(Path.Combine(cutsceneDir, "Floor 08 — Hall of Echoing Graves.png")))
        using (Bitmap playerSpr   = StripWhiteToAlpha(playerRaw))
        using (Bitmap echoSpr     = StripWhiteToAlpha(echoRaw))
        {
            // 1. Menu Backdrop — Title Sanctuary.png (Asymmetric left-scrim hero composition showcasing the blood-moon archway + knight on the right!)
            using (Bitmap bmp = new Bitmap(1280, 720, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(bmp))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.SmoothingMode = SmoothingMode.HighQuality;
                    g.DrawImage(mainMenuSrc, new Rectangle(0, -14, 1340, 754));
                    using (LinearGradientBrush leftGrad = new LinearGradientBrush(new Rectangle(0, 0, 740, 720), Color.FromArgb(245, 7, 4, 10), Color.FromArgb(0, 7, 4, 10), LinearGradientMode.Horizontal))
                    {
                        ColorBlend cb = new ColorBlend();
                        cb.Positions = new float[] { 0.0f, 0.52f, 0.82f, 1.0f };
                        cb.Colors = new Color[] {
                            Color.FromArgb(242, 7, 4, 10),
                            Color.FromArgb(215, 9, 5, 13),
                            Color.FromArgb(92, 10, 5, 14),
                            Color.FromArgb(0, 10, 5, 14)
                        };
                        leftGrad.InterpolationColors = cb;
                        g.FillRectangle(leftGrad, 0, 0, 740, 720);
                    }
                    DrawRadialGlow(g, 920, 415, 290, 260, Color.FromArgb(88, 224, 34, 58));
                    using (LinearGradientBrush botGrad = new LinearGradientBrush(new Rectangle(0, 540, 1280, 180), Color.FromArgb(0, 6, 3, 9), Color.FromArgb(210, 6, 3, 9), LinearGradientMode.Vertical))
                        g.FillRectangle(botGrad, 0, 540, 1280, 180);
                    using (ImageAttributes echoIa = MakeTint(Color.FromArgb(255, 126, 198, 245), 0.72f, 0.34f))
                        g.DrawImage(echoSpr, new Rectangle(1025, 290, 210, 315), 0, 0, echoSpr.Width, echoSpr.Height, GraphicsUnit.Pixel, echoIa);
                    DrawRadialGlow(g, 924, 598, 72, 22, Color.FromArgb(185, 5, 2, 8));
                    using (ImageAttributes plIa = MakeTint(Color.FromArgb(255, 232, 196, 202), 0.90f, 0.96f))
                        g.DrawImage(playerSpr, new Rectangle(804, 344, 240, 272), 0, 0, playerSpr.Width, playerSpr.Height, GraphicsUnit.Pixel, plIa);
                }
                BlendEmbers(bmp, embersSrc, 0.62f, Color.FromArgb(255, 255, 155, 165));
                bmp.Save(Path.Combine(menuDir, "Menu Backdrop — Title Sanctuary.png"), ImageFormat.Png);
            }

            // 2. Menu Backdrop — Forge Workshop.png
            using (Bitmap bmp = new Bitmap(1280, 720, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(bmp))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.SmoothingMode = SmoothingMode.HighQuality;
                    g.DrawImage(arenaSrc, new Rectangle(-30, -18, 1340, 756));
                    using (SolidBrush dark = new SolidBrush(Color.FromArgb(165, 8, 4, 12)))
                        g.FillRectangle(dark, 0, 0, 1280, 720);
                    DrawRadialGlow(g, 260, 280, 380, 320, Color.FromArgb(72, 225, 62, 52));
                    DrawRadialGlow(g, 920, 380, 440, 340, Color.FromArgb(52, 215, 132, 62));
                }
                BlendEmbers(bmp, embersSrc, 0.68f, Color.FromArgb(255, 255, 168, 120));
                bmp.Save(Path.Combine(menuDir, "Menu Backdrop — Forge Workshop.png"), ImageFormat.Png);
            }

            // 3. Menu Backdrop — Profile Registry.png
            using (Bitmap bmp = new Bitmap(1280, 720, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(bmp))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.SmoothingMode = SmoothingMode.HighQuality;
                    g.DrawImage(hallSrc, new Rectangle(-30, -15, 1340, 750));
                    using (SolidBrush dark = new SolidBrush(Color.FromArgb(158, 7, 5, 13)))
                        g.FillRectangle(dark, 0, 0, 1280, 720);
                    DrawRadialGlow(g, 640, 360, 460, 340, Color.FromArgb(62, 185, 36, 62));
                    DrawRadialGlow(g, 175, 360, 240, 300, Color.FromArgb(58, 92, 178, 240));
                    DrawRadialGlow(g, 1105, 360, 240, 300, Color.FromArgb(58, 92, 178, 240));
                }
                BlendEmbers(bmp, embersSrc, 0.56f, Color.FromArgb(255, 195, 210, 255));
                bmp.Save(Path.Combine(menuDir, "Menu Backdrop — Profile Registry.png"), ImageFormat.Png);
            }
        }
    }

    private static void GenerateMenuChrome(string menuDir, string assetsRoot)
    {
        string uiDir = Path.Combine(assetsRoot, "UI ASSETS");

        // 4. Menu Panel Frame 9Slice.png (256x256, 36px corner margins)
        using (Bitmap bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            PointF[] outer = Pts(14, 4, 242, 4, 252, 14, 252, 242, 242, 252, 14, 252, 4, 242, 4, 14);
            DrawBeveledPolygon(
                g, outer,
                Color.FromArgb(244, 16, 10, 18),
                Color.FromArgb(248, 10, 6, 13),
                Color.FromArgb(255, 6, 3, 8),
                Color.FromArgb(255, 98, 56, 68),
                Color.FromArgb(165, 224, 72, 92),
                2.2f
            );
            PointF[] inner = Pts(20, 12, 236, 12, 244, 20, 244, 236, 236, 244, 20, 244, 12, 236, 12, 20);
            using (Pen p = new Pen(Color.FromArgb(95, 145, 92, 108), 1.2f))
                g.DrawPolygon(p, inner);
            Color steel = Color.FromArgb(255, 44, 34, 46);
            Color hi = Color.FromArgb(255, 138, 114, 130);
            Color ruby = Color.FromArgb(255, 255, 64, 90);
            DrawCornerBracket(g, 5, 5, 1, 1, steel, hi, ruby);
            DrawCornerBracket(g, 251, 5, -1, 1, steel, hi, ruby);
            DrawCornerBracket(g, 5, 251, 1, -1, steel, hi, ruby);
            DrawCornerBracket(g, 251, 251, -1, -1, steel, hi, ruby);
            bmp.Save(Path.Combine(menuDir, "Menu Panel Frame 9Slice.png"), ImageFormat.Png);
        }

        Action<string, Color, Color, Color, Color, Color> makeButton = (fileName, topC, botC, borderC, hiC, rubyC) => {
            using (Bitmap bmp = new Bitmap(320, 64, PixelFormat.Format32bppArgb))
            using (Graphics g = Graphics.FromImage(bmp))
            {
                g.Clear(Color.Transparent);
                g.SmoothingMode = SmoothingMode.HighQuality;
                PointF[] body = Pts(14, 4, 306, 4, 316, 14, 316, 50, 306, 60, 14, 60, 4, 50, 4, 14);
                DrawBeveledPolygon(g, body, topC, botC, Color.FromArgb(255, 7, 4, 9), borderC, hiC, 2.2f);
                PointF[] inner = Pts(18, 9, 302, 9, 311, 18, 311, 46, 302, 55, 18, 55, 9, 46, 9, 18);
                using (Pen ip = new Pen(Color.FromArgb(72, hiC.R, hiC.G, hiC.B), 1.1f))
                    g.DrawPolygon(ip, inner);
                DrawRubyStud(g, 18, 32, 5.2f, Color.FromArgb(255, 92, 16, 30), rubyC);
                DrawRubyStud(g, 302, 32, 5.2f, Color.FromArgb(255, 92, 16, 30), rubyC);
                bmp.Save(Path.Combine(menuDir, fileName), ImageFormat.Png);
            }
        };

        // 5. Primary Crimson Button
        makeButton(
            "Menu Button Primary 9Slice.png",
            Color.FromArgb(245, 128, 26, 44),
            Color.FromArgb(250, 74, 14, 26),
            Color.FromArgb(255, 240, 74, 98),
            Color.FromArgb(200, 255, 152, 164),
            Color.FromArgb(255, 255, 110, 128)
        );
        // 6. Secondary Dark-Iron Button
        makeButton(
            "Menu Button Secondary 9Slice.png",
            Color.FromArgb(236, 26, 18, 28),
            Color.FromArgb(244, 14, 10, 17),
            Color.FromArgb(255, 104, 62, 76),
            Color.FromArgb(145, 172, 142, 156),
            Color.FromArgb(255, 214, 52, 76)
        );
        // 7. Hover / Active Illuminated Button
        makeButton(
            "Menu Button Hover 9Slice.png",
            Color.FromArgb(246, 156, 34, 54),
            Color.FromArgb(250, 92, 18, 32),
            Color.FromArgb(255, 255, 142, 126),
            Color.FromArgb(225, 255, 214, 178),
            Color.FromArgb(255, 255, 214, 138)
        );

        // 8. Menu Ornamental Divider.png
        using (Bitmap crest = new Bitmap(Path.Combine(uiDir, "Cutscene Floor Crest.png")))
        using (Bitmap bmp = new Bitmap(512, 48, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            using (LinearGradientBrush leftRule = new LinearGradientBrush(new PointF(0, 24), new PointF(186, 24), Color.FromArgb(0, 255, 72, 92), Color.FromArgb(210, 255, 72, 92)))
                g.FillRectangle(leftRule, 0, 23, 186, 2);
            using (LinearGradientBrush rightRule = new LinearGradientBrush(new PointF(326, 24), new PointF(512, 24), Color.FromArgb(210, 255, 72, 92), Color.FromArgb(0, 255, 72, 92)))
                g.FillRectangle(rightRule, 326, 23, 186, 2);
            int ch = 44;
            int cw = (int)(ch * ((double)crest.Width / crest.Height));
            g.DrawImage(crest, new Rectangle((512 - cw) / 2, 2, cw, ch));
            bmp.Save(Path.Combine(menuDir, "Menu Ornamental Divider.png"), ImageFormat.Png);
        }

        // 9. Menu Title Sigil.png
        using (Bitmap crest = new Bitmap(Path.Combine(uiDir, "Cutscene Floor Crest.png")))
        using (Bitmap bmp = new Bitmap(192, 192, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            DrawRadialGlow(g, 96, 96, 82, 82, Color.FromArgb(115, 240, 38, 66));
            PointF[] outerDia = Pts(96, 12, 180, 96, 96, 180, 12, 96);
            DrawBeveledPolygon(g, outerDia, Color.FromArgb(245, 34, 14, 24), Color.FromArgb(250, 16, 7, 14), Color.FromArgb(255, 8, 4, 10), Color.FromArgb(255, 224, 68, 90), Color.Transparent, 3f);
            PointF[] innerDia = Pts(96, 26, 166, 96, 96, 166, 26, 96);
            using (Pen ip = new Pen(Color.FromArgb(130, 185, 152, 166), 1.6f))
                g.DrawPolygon(ip, innerDia);
            using (GraphicsPath clipDia = new GraphicsPath())
            {
                clipDia.AddPolygon(Pts(96, 20, 172, 96, 96, 172, 20, 96));
                GraphicsState st = g.Save();
                g.SetClip(clipDia);
                Rectangle centerCrop = new Rectangle(crest.Width / 2 - crest.Height / 2, 0, crest.Height, crest.Height);
                g.DrawImage(crest, new Rectangle(24, 24, 144, 144), centerCrop, GraphicsUnit.Pixel);
                g.Restore(st);
            }
            bmp.Save(Path.Combine(menuDir, "Menu Title Sigil.png"), ImageFormat.Png);
        }
    }

    private static void GenerateHudOverlayAssets(string hudDir, string assetsRoot)
    {
        // 10. Hud Vitals Medallion.png
        using (Bitmap bmp = new Bitmap(128, 128, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            DrawRadialGlow(g, 64, 64, 58, 58, Color.FromArgb(110, 255, 36, 62));
            PointF[] frame = Pts(64, 8, 120, 64, 64, 120, 8, 64);
            DrawBeveledPolygon(g, frame, Color.FromArgb(248, 36, 18, 28), Color.FromArgb(252, 16, 8, 14), Color.FromArgb(255, 6, 3, 8), Color.FromArgb(255, 168, 128, 142), Color.Transparent, 2.8f);
            using (GraphicsPath heart = new GraphicsPath())
            {
                heart.AddBezier(64, 90, 34, 70, 32, 42, 50, 40);
                heart.AddBezier(50, 40, 58, 39, 62, 46, 64, 52);
                heart.AddBezier(64, 52, 66, 46, 70, 39, 78, 40);
                heart.AddBezier(78, 40, 96, 42, 94, 70, 64, 90);
                using (LinearGradientBrush hb = new LinearGradientBrush(new PointF(64, 36), new PointF(64, 92), Color.FromArgb(255, 255, 92, 112), Color.FromArgb(255, 168, 16, 40)))
                    g.FillPath(hb, heart);
                using (Pen hp = new Pen(Color.FromArgb(255, 42, 8, 16), 2.5f))
                    g.DrawPath(hp, heart);
                using (SolidBrush spec = new SolidBrush(Color.FromArgb(190, 255, 212, 220)))
                    g.FillEllipse(spec, 46, 47, 11, 8);
            }
            bmp.Save(Path.Combine(hudDir, "Hud Vitals Medallion.png"), ImageFormat.Png);
        }

        // 11. Hud Health Frame 9Slice.png
        using (Bitmap bmp = new Bitmap(256, 48, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            PointF[] housing = Pts(14, 5, 242, 5, 252, 24, 242, 43, 14, 43, 4, 24);
            DrawBeveledPolygon(g, housing, Color.FromArgb(228, 22, 12, 20), Color.FromArgb(236, 12, 6, 12), Color.FromArgb(255, 5, 3, 7), Color.FromArgb(255, 136, 74, 88), Color.FromArgb(175, 232, 110, 128), 2.2f);
            bmp.Save(Path.Combine(hudDir, "Hud Health Frame 9Slice.png"), ImageFormat.Png);
        }

        // 12. Hud Info Pill 9Slice.png
        using (Bitmap bmp = new Bitmap(192, 56, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            PointF[] pill = Pts(12, 4, 180, 4, 188, 12, 188, 44, 180, 52, 12, 52, 4, 44, 4, 12);
            DrawBeveledPolygon(g, pill, Color.FromArgb(204, 16, 11, 20), Color.FromArgb(218, 10, 7, 14), Color.FromArgb(235, 5, 3, 8), Color.FromArgb(220, 108, 66, 80), Color.FromArgb(145, 224, 92, 110), 1.8f);
            bmp.Save(Path.Combine(hudDir, "Hud Info Pill 9Slice.png"), ImageFormat.Png);
        }

        // 13. Hud Scrap Emblem.png
        using (Bitmap bmp = new Bitmap(96, 96, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            DrawRadialGlow(g, 48, 48, 44, 44, Color.FromArgb(95, 255, 192, 72));
            using (LinearGradientBrush coinOuter = new LinearGradientBrush(new Rectangle(12, 12, 72, 72), Color.FromArgb(255, 248, 202, 102), Color.FromArgb(255, 148, 92, 26), LinearGradientMode.ForwardDiagonal))
                g.FillEllipse(coinOuter, 12, 12, 72, 72);
            using (Pen pOut = new Pen(Color.FromArgb(255, 32, 18, 8), 3f))
                g.DrawEllipse(pOut, 12, 12, 72, 72);
            using (SolidBrush inner = new SolidBrush(Color.FromArgb(255, 42, 26, 14)))
                g.FillEllipse(inner, 20, 20, 56, 56);
            using (Pen innerRim = new Pen(Color.FromArgb(255, 245, 198, 98), 2.2f))
                g.DrawEllipse(innerRim, 20, 20, 56, 56);
            using (SolidBrush gold = new SolidBrush(Color.FromArgb(255, 252, 218, 134)))
            {
                g.FillEllipse(gold, 33, 29, 30, 26);
                g.FillRectangle(gold, 39, 51, 18, 11);
            }
            using (SolidBrush dark = new SolidBrush(Color.FromArgb(255, 36, 20, 12)))
            {
                g.FillEllipse(dark, 38, 38, 7, 8);
                g.FillEllipse(dark, 51, 38, 7, 8);
                g.FillPolygon(dark, Pts(48, 46, 51, 51, 45, 51));
                g.FillRectangle(dark, 43, 56, 2, 6);
                g.FillRectangle(dark, 47, 56, 2, 6);
                g.FillRectangle(dark, 51, 56, 2, 6);
            }
            bmp.Save(Path.Combine(hudDir, "Hud Scrap Emblem.png"), ImageFormat.Png);
        }

        // 14. Hud Pause Button.png
        using (Bitmap bmp = new Bitmap(96, 96, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            PointF[] oct = Pts(28, 8, 68, 8, 88, 28, 88, 68, 68, 88, 28, 88, 8, 68, 8, 28);
            DrawBeveledPolygon(g, oct, Color.FromArgb(228, 26, 17, 28), Color.FromArgb(238, 13, 9, 16), Color.FromArgb(255, 5, 3, 8), Color.FromArgb(255, 134, 74, 92), Color.FromArgb(180, 240, 102, 120), 2.4f);
            using (SolidBrush shadow = new SolidBrush(Color.FromArgb(170, 5, 3, 8)))
            {
                g.FillRectangle(shadow, 35, 31, 10, 38);
                g.FillRectangle(shadow, 53, 31, 10, 38);
            }
            using (LinearGradientBrush bar = new LinearGradientBrush(new Rectangle(32, 28, 32, 40), Color.FromArgb(255, 248, 240, 236), Color.FromArgb(255, 196, 174, 182), LinearGradientMode.Vertical))
            {
                g.FillRectangle(bar, 34, 29, 10, 38);
                g.FillRectangle(bar, 52, 29, 10, 38);
            }
            bmp.Save(Path.Combine(hudDir, "Hud Pause Button.png"), ImageFormat.Png);
        }
    }

    public static void Run(string assetsRoot)
    {
        string menuDir = Path.Combine(assetsRoot, "UI ASSETS", "Menus");
        string hudDir  = Path.Combine(assetsRoot, "UI ASSETS", "HUD");
        Directory.CreateDirectory(menuDir);
        Directory.CreateDirectory(hudDir);

        GenerateBackdrops(menuDir, assetsRoot);
        GenerateMenuChrome(menuDir, assetsRoot);
        GenerateHudOverlayAssets(hudDir, assetsRoot);
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing
$assetsRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS"
[MenuAndHudAssetGenerator]::Run($assetsRoot)
Write-Output "Generated all 14 menu and floating HUD assets under ASSETS/UI ASSETS/Menus and ASSETS/UI ASSETS/HUD."
