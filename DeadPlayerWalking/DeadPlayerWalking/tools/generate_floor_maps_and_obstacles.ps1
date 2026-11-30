Add-Type -AssemblyName System.Drawing

$csharp = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class FloorAssetGeneratorV2
{
    private const int W = 1280;
    private const int H = 720;

    // Exact bounding boxes in Asset 33 (1536x1024 transparent sheet)
    private static readonly Rectangle PropPillarIntact   = new Rectangle(60, 34, 158, 366);
    private static readonly Rectangle PropPillarBroken   = new Rectangle(292, 58, 188, 350);
    private static readonly Rectangle PropPillarBanner   = new Rectangle(544, 42, 232, 372);
    private static readonly Rectangle PropPillarShort    = new Rectangle(775, 100, 198, 314);
    private static readonly Rectangle PropHoodedStatue   = new Rectangle(1030, 26, 192, 382);
    private static readonly Rectangle PropKnightStatue   = new Rectangle(1294, 26, 212, 390);
    private static readonly Rectangle PropBarrel         = new Rectangle(50, 439, 180, 240);
    private static readonly Rectangle PropCrate          = new Rectangle(300, 451, 190, 224);
    private static readonly Rectangle PropSkeletonHeap   = new Rectangle(524, 477, 246, 198);
    private static readonly Rectangle PropSkullPile      = new Rectangle(807, 479, 202, 194);
    private static readonly Rectangle PropWallTorch      = new Rectangle(1096, 429, 124, 266);
    private static readonly Rectangle PropChain          = new Rectangle(1336, 424, 126, 264);
    private static readonly Rectangle PropRubble         = new Rectangle(16, 739, 244, 230);
    private static readonly Rectangle PropBrokenSword    = new Rectangle(260, 717, 240, 244);
    private static readonly Rectangle PropCrackedShield  = new Rectangle(536, 733, 210, 220);
    private static readonly Rectangle PropBloodPool      = new Rectangle(791, 753, 224, 202);
    private static readonly Rectangle PropBanner         = new Rectangle(1088, 743, 164, 244);
    private static readonly Rectangle PropBrazier        = new Rectangle(1320, 729, 174, 258);

    // Wall tile crops from Row 0 of Asset 29 / Asset 30 (6 crisp horizontal masonry variants)
    private static readonly Rectangle[] WallStripCrops = new Rectangle[] {
        new Rectangle(18, 14, 132, 118),
        new Rectangle(170, 14, 132, 118),
        new Rectangle(322, 14, 132, 118),
        new Rectangle(474, 14, 132, 118),
        new Rectangle(626, 14, 132, 118),
        new Rectangle(778, 14, 132, 118),
    };

    // Pixel-art stone cap block for irregular vertices (top of pillar from Asset 33)
    private static readonly Rectangle CornerStoneCrop = new Rectangle(64, 34, 150, 92);

    private class FloorSpec
    {
        public int Floor;
        public string MapFile;
        public string CutsceneRelPath;
        public PointF[] Poly;
        public bool UseDeepFloor;
        public bool UseBossArenaBase;
        public Color FloorTint;
        public float FloorBrightness;
        public Color WallTint;
        public Color RimGlow;
        public Color OuterWash;
        public float CutsceneOuterBrightness;
        public string OuterTheme;
    }

    private static FloorSpec[] GetSpecs()
    {
        return new FloorSpec[]
        {
            new FloorSpec {
                Floor = 1,
                MapFile = "Floor 01 — Outer Bastion Map.png",
                CutsceneRelPath = @"UI ASSETS\Asset 47 — Main menu background.png",
                Poly = Pts(732,56, 980,56, 1180,175, 1216,290, 1152,360, 1216,440, 1170,575, 960,668, 320,668, 110,575, 64,440, 128,360, 64,290, 100,175, 300,56, 548,56),
                UseDeepFloor = false,
                FloorTint = Color.FromArgb(255, 224, 212, 210),
                FloorBrightness = 0.88f,
                WallTint = Color.FromArgb(255, 212, 198, 198),
                RimGlow = Color.FromArgb(255, 185, 48, 62),
                OuterWash = Color.FromArgb(148, 12, 8, 14),
                CutsceneOuterBrightness = 0.62f,
                OuterTheme = "bastion"
            },
            new FloorSpec {
                Floor = 2,
                MapFile = "Floor 02 — Watchmans Crypt Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 02 — Watchmans Crypt.png",
                Poly = Pts(732,56, 860,56, 890,178, 1188,198, 1218,355, 1188,515, 900,535, 860,664, 420,664, 380,535, 92,515, 62,355, 92,198, 390,178, 420,56, 548,56),
                UseDeepFloor = false,
                FloorTint = Color.FromArgb(255, 232, 198, 194),
                FloorBrightness = 0.84f,
                WallTint = Color.FromArgb(255, 236, 186, 186),
                RimGlow = Color.FromArgb(255, 226, 62, 68),
                OuterWash = Color.FromArgb(132, 14, 7, 12),
                CutsceneOuterBrightness = 0.70f,
                OuterTheme = "crypt"
            },
            new FloorSpec {
                Floor = 3,
                MapFile = "Floor 03 — Ossuary Bridge Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 03 — Ossuary Bridge.png",
                Poly = Pts(732,56, 1035,56, 1095,165, 955,245, 945,315, 1020,360, 945,405, 955,480, 1095,558, 1035,664, 245,664, 185,558, 325,480, 335,405, 260,360, 335,315, 325,245, 185,165, 245,56, 548,56),
                UseDeepFloor = false,
                FloorTint = Color.FromArgb(255, 224, 194, 196),
                FloorBrightness = 0.84f,
                WallTint = Color.FromArgb(255, 224, 188, 192),
                RimGlow = Color.FromArgb(255, 235, 64, 76),
                OuterWash = Color.FromArgb(118, 20, 6, 12),
                CutsceneOuterBrightness = 0.78f,
                OuterTheme = "ossuary"
            },
            new FloorSpec {
                Floor = 4,
                MapFile = "Floor 04 — Iron Gatehouse Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 04 — Iron Gatehouse.png",
                Poly = Pts(732,56, 925,56, 1060,138, 1212,245, 1212,475, 1060,582, 915,664, 365,664, 220,582, 68,475, 68,245, 220,138, 355,56, 548,56),
                UseDeepFloor = false,
                FloorTint = Color.FromArgb(255, 208, 196, 204),
                FloorBrightness = 0.80f,
                WallTint = Color.FromArgb(255, 192, 184, 200),
                RimGlow = Color.FromArgb(255, 218, 48, 66),
                OuterWash = Color.FromArgb(136, 12, 8, 14),
                CutsceneOuterBrightness = 0.72f,
                OuterTheme = "gatehouse"
            },
            new FloorSpec {
                Floor = 5,
                MapFile = "Floor 05 — Threshold of the Deep Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 05 — Threshold of the Deep.png",
                Poly = Pts(732,56, 940,62, 1110,128, 1218,250, 1165,372, 1222,488, 1092,608, 885,664, 445,664, 275,618, 162,512, 240,415, 112,318, 154,198, 338,102, 465,56, 548,56),
                UseDeepFloor = true,
                FloorTint = Color.FromArgb(255, 184, 214, 240),
                FloorBrightness = 0.90f,
                WallTint = Color.FromArgb(255, 168, 210, 245),
                RimGlow = Color.FromArgb(255, 112, 198, 250),
                OuterWash = Color.FromArgb(108, 6, 14, 24),
                CutsceneOuterBrightness = 0.82f,
                OuterTheme = "deep_mist"
            },
            new FloorSpec {
                Floor = 6,
                MapFile = "Floor 06 — Sunken Catacombs Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 06 — Sunken Catacombs.png",
                Poly = Pts(732,56, 890,56, 945,155, 1145,190, 1195,300, 1040,375, 1185,472, 1120,602, 880,664, 390,664, 210,585, 185,458, 288,385, 96,305, 132,178, 345,128, 415,56, 548,56),
                UseDeepFloor = true,
                FloorTint = Color.FromArgb(255, 174, 206, 232),
                FloorBrightness = 0.88f,
                WallTint = Color.FromArgb(255, 156, 198, 230),
                RimGlow = Color.FromArgb(255, 102, 186, 235),
                OuterWash = Color.FromArgb(116, 4, 12, 24),
                CutsceneOuterBrightness = 0.78f,
                OuterTheme = "sunken"
            },
            new FloorSpec {
                Floor = 7,
                MapFile = "Floor 07 — The Crimson Rift Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 07 — The Crimson Rift.png",
                Poly = Pts(732,56, 965,64, 1148,154, 1065,258, 1220,355, 1118,468, 1182,578, 945,664, 342,664, 132,572, 218,456, 72,358, 195,248, 118,146, 328,66, 548,56),
                UseDeepFloor = true,
                FloorTint = Color.FromArgb(255, 236, 168, 178),
                FloorBrightness = 0.90f,
                WallTint = Color.FromArgb(255, 245, 152, 168),
                RimGlow = Color.FromArgb(255, 255, 44, 76),
                OuterWash = Color.FromArgb(102, 22, 4, 10),
                CutsceneOuterBrightness = 0.86f,
                OuterTheme = "crimson_rift"
            },
            new FloorSpec {
                Floor = 8,
                MapFile = "Floor 08 — Hall of Echoing Graves Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 08 — Hall of Echoing Graves.png",
                Poly = Pts(732,56, 885,56, 910,156, 1195,178, 1215,295, 1070,358, 1215,422, 1195,542, 910,562, 885,664, 395,664, 370,562, 85,542, 65,422, 210,358, 65,295, 85,178, 370,156, 395,56, 548,56),
                UseDeepFloor = true,
                FloorTint = Color.FromArgb(255, 206, 194, 224),
                FloorBrightness = 0.86f,
                WallTint = Color.FromArgb(255, 196, 184, 224),
                RimGlow = Color.FromArgb(255, 166, 128, 220),
                OuterWash = Color.FromArgb(118, 10, 8, 18),
                CutsceneOuterBrightness = 0.78f,
                OuterTheme = "echo_hall"
            },
            new FloorSpec {
                Floor = 9,
                MapFile = "Floor 09 — The Chained Abyss Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 09 — The Chained Abyss.png",
                Poly = Pts(732,56, 1045,56, 1178,162, 1120,295, 1192,398, 1040,520, 965,664, 335,664, 182,578, 96,442, 196,336, 118,224, 252,118, 415,56, 548,56),
                UseDeepFloor = true,
                FloorTint = Color.FromArgb(255, 238, 180, 168),
                FloorBrightness = 0.88f,
                WallTint = Color.FromArgb(255, 240, 162, 146),
                RimGlow = Color.FromArgb(255, 255, 72, 48),
                OuterWash = Color.FromArgb(98, 24, 5, 8),
                CutsceneOuterBrightness = 0.88f,
                OuterTheme = "chained_abyss"
            },
            new FloorSpec {
                Floor = 10,
                MapFile = "Floor 10 — Hollow Warden Sanctum Map.png",
                CutsceneRelPath = @"FLOOR CUTSCENE ASSETS\Floor 10 — Sanctum of the Hollow Warden.png",
                Poly = Pts(732,56, 915,74, 1086,154, 1192,286, 1206,434, 1112,566, 945,650, 745,672, 535,672, 335,650, 168,566, 74,434, 88,286, 194,154, 365,74, 548,56),
                UseDeepFloor = true,
                UseBossArenaBase = true,
                FloorTint = Color.FromArgb(255, 238, 214, 224),
                FloorBrightness = 0.94f,
                WallTint = Color.FromArgb(255, 220, 168, 184),
                RimGlow = Color.FromArgb(255, 255, 44, 78),
                OuterWash = Color.FromArgb(128, 10, 4, 12),
                CutsceneOuterBrightness = 0.72f,
                OuterTheme = "sanctum"
            },
        };
    }

    private static PointF[] Pts(params float[] coords)
    {
        PointF[] res = new PointF[coords.Length / 2];
        for (int i = 0; i < res.Length; i++)
            res[i] = new PointF(coords[i * 2], coords[i * 2 + 1]);
        return res;
    }

    private static bool IsExitEdge(PointF a, PointF b)
    {
        return a.Y <= 64f && b.Y <= 64f && Math.Min(a.X, b.X) <= 560f && Math.Max(a.X, b.X) >= 720f;
    }

    private static ImageAttributes MakeTintAttributes(Color tint, float brightness, float alpha = 1.0f)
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

    private static void DrawProp(Graphics g, Bitmap sheet, Rectangle src, float cx, float cy, float scale, Color tint, float alpha = 1.0f, float rotDeg = 0f, bool flipX = false)
    {
        float dw = src.Width * scale;
        float dh = src.Height * scale;
        GraphicsState st = g.Save();
        g.TranslateTransform(cx, cy);
        if (Math.Abs(rotDeg) > 0.01f) g.RotateTransform(rotDeg);
        if (flipX) g.ScaleTransform(-1f, 1f);
        using (ImageAttributes ia = MakeTintAttributes(tint, 1.0f, alpha))
        {
            g.DrawImage(
                sheet,
                new Rectangle((int)(-dw * 0.5f), (int)(-dh * 0.5f), (int)dw, (int)dh),
                src.X, src.Y, src.Width, src.Height,
                GraphicsUnit.Pixel, ia
            );
        }
        g.Restore(st);
    }

    private static void DrawRadialGlow(Graphics g, float cx, float cy, float rx, float ry, Color centerColor)
    {
        using (GraphicsPath gp = new GraphicsPath())
        {
            gp.AddEllipse(cx - rx, cy - ry, rx * 2f, ry * 2f);
            using (PathGradientBrush pgb = new PathGradientBrush(gp))
            {
                pgb.CenterColor = centerColor;
                pgb.SurroundColors = new Color[] { Color.FromArgb(0, centerColor.R, centerColor.G, centerColor.B) };
                g.FillPath(pgb, gp);
            }
        }
    }

    private static void DrawPixelChainLine(Graphics g, Bitmap propSheet, PointF a, PointF b, float chainScale, Color tint)
    {
        float dx = b.X - a.X;
        float dy = b.Y - a.Y;
        float len = (float)Math.Sqrt(dx * dx + dy * dy);
        if (len < 1f) return;
        float angleDeg = (float)(Math.Atan2(dy, dx) * 180.0 / Math.PI) + 90f;
        float segStep = PropChain.Height * chainScale * 0.78f;
        int segs = Math.Max(1, (int)Math.Ceiling(len / segStep));
        for (int i = 0; i < segs; i++)
        {
            float t = (i + 0.5f) / segs;
            float cx = a.X + dx * t;
            float cy = a.Y + dy * t;
            DrawProp(g, propSheet, PropChain, cx, cy, chainScale, tint, 0.94f, angleDeg);
        }
    }

    private static void BlendAdditiveEmbers(Bitmap canvas, Bitmap embersSrc, float strength, Color tint)
    {
        using (Bitmap scaled = new Bitmap(canvas.Width, canvas.Height, PixelFormat.Format32bppArgb))
        {
            using (Graphics eg = Graphics.FromImage(scaled))
            {
                eg.InterpolationMode = InterpolationMode.HighQualityBicubic;
                eg.DrawImage(embersSrc, 0, 0, canvas.Width, canvas.Height);
            }
            float tr = tint.R / 255f;
            float tg = tint.G / 255f;
            float tb = tint.B / 255f;
            for (int y = 0; y < canvas.Height; y++)
            {
                for (int x = 0; x < canvas.Width; x++)
                {
                    Color e = scaled.GetPixel(x, y);
                    int lum = Math.Max(e.R, Math.Max(e.G, e.B));
                    if (lum < 16) continue;
                    Color c = canvas.GetPixel(x, y);
                    int nr = Math.Min(255, c.R + (int)(e.R * strength * tr));
                    int ng = Math.Min(255, c.G + (int)(e.G * strength * tg));
                    int nb = Math.Min(255, c.B + (int)(e.B * strength * tb));
                    canvas.SetPixel(x, y, Color.FromArgb(c.A, nr, ng, nb));
                }
            }
        }
    }

    private static void PaintOuterCutsceneBackdrop(Graphics g, FloorSpec spec, string assetsRoot, Bitmap propSheet)
    {
        string cutscenePath = Path.Combine(assetsRoot, spec.CutsceneRelPath);
        using (Bitmap cutscene = new Bitmap(cutscenePath))
        {
            // Cover-fit the floor's actual cutscene art as the deep atmospheric abyss/world outside the map!
            float scale = Math.Max((float)W / cutscene.Width, (float)H / cutscene.Height) * 1.06f;
            int dw = (int)(cutscene.Width * scale);
            int dh = (int)(cutscene.Height * scale);
            int dx = (W - dw) / 2;
            int dy = (H - dh) / 2;
            using (ImageAttributes ia = MakeTintAttributes(Color.White, spec.CutsceneOuterBrightness))
            {
                g.DrawImage(cutscene, new Rectangle(dx, dy, dw, dh), 0, 0, cutscene.Width, cutscene.Height, GraphicsUnit.Pixel, ia);
            }
        }

        // Deep abyssal atmospheric wash so the walkable irregular map pops clearly in foreground
        using (SolidBrush wash = new SolidBrush(spec.OuterWash))
            g.FillRectangle(wash, 0, 0, W, H);

        // Edge vignette frame darkening the screen perimeter subtly
        using (LinearGradientBrush topV = new LinearGradientBrush(new Rectangle(0, 0, W, 90), Color.FromArgb(160, 4, 2, 8), Color.FromArgb(0, 4, 2, 8), LinearGradientMode.Vertical))
            g.FillRectangle(topV, 0, 0, W, 90);
        using (LinearGradientBrush botV = new LinearGradientBrush(new Rectangle(0, H - 90, W, 90), Color.FromArgb(0, 4, 2, 8), Color.FromArgb(165, 4, 2, 8), LinearGradientMode.Vertical))
            g.FillRectangle(botV, 0, H - 90, W, 90);

        // Authentic pixel-art environmental storytelling props embedded in the outer chasm/walls
        switch (spec.OuterTheme)
        {
            case "bastion":
                DrawProp(g, propSheet, PropRubble, 72, 76, 0.44f, Color.FromArgb(255, 130, 120, 124), 0.85f);
                DrawProp(g, propSheet, PropRubble, W - 72, 76, 0.44f, Color.FromArgb(255, 130, 120, 124), 0.85f, 0, true);
                DrawProp(g, propSheet, PropSkullPile, 78, H - 64, 0.42f, Color.FromArgb(255, 160, 135, 135), 0.85f);
                DrawProp(g, propSheet, PropSkeletonHeap, W - 82, H - 62, 0.42f, Color.FromArgb(255, 155, 130, 130), 0.85f);
                break;
            case "crypt":
                DrawProp(g, propSheet, PropBanner, 250, 102, 0.44f, Color.FromArgb(255, 210, 148, 152), 0.88f);
                DrawProp(g, propSheet, PropBanner, W - 250, 102, 0.44f, Color.FromArgb(255, 210, 148, 152), 0.88f);
                DrawProp(g, propSheet, PropSkullPile, 180, 114, 0.40f, Color.FromArgb(255, 175, 142, 142), 0.84f);
                DrawProp(g, propSheet, PropSkullPile, W - 180, 114, 0.40f, Color.FromArgb(255, 175, 142, 142), 0.84f, 0, true);
                DrawProp(g, propSheet, PropSkullPile, 185, 610, 0.40f, Color.FromArgb(255, 165, 135, 135), 0.82f);
                DrawProp(g, propSheet, PropSkullPile, W - 185, 610, 0.40f, Color.FromArgb(255, 165, 135, 135), 0.82f, 0, true);
                break;
            case "ossuary":
                // Layered skulls & skeleton heaps in the bone chasm + pixel-art iron chains spanning the pit!
                DrawProp(g, propSheet, PropSkeletonHeap, 106, 260, 0.48f, Color.FromArgb(255, 178, 128, 132), 0.82f, -12f);
                DrawProp(g, propSheet, PropSkullPile, 170, 355, 0.46f, Color.FromArgb(255, 192, 138, 142), 0.86f);
                DrawProp(g, propSheet, PropSkeletonHeap, 104, 456, 0.48f, Color.FromArgb(255, 178, 128, 132), 0.82f, 14f, true);
                DrawProp(g, propSheet, PropSkeletonHeap, W - 106, 260, 0.48f, Color.FromArgb(255, 178, 128, 132), 0.82f, 12f, true);
                DrawProp(g, propSheet, PropSkullPile, W - 170, 355, 0.46f, Color.FromArgb(255, 192, 138, 142), 0.86f, 0, true);
                DrawProp(g, propSheet, PropSkeletonHeap, W - 104, 456, 0.48f, Color.FromArgb(255, 178, 128, 132), 0.82f, -14f);
                DrawPixelChainLine(g, propSheet, new PointF(0, 198), new PointF(315, 290), 0.28f, Color.FromArgb(255, 165, 130, 136));
                DrawPixelChainLine(g, propSheet, new PointF(0, 520), new PointF(315, 428), 0.28f, Color.FromArgb(255, 165, 130, 136));
                DrawPixelChainLine(g, propSheet, new PointF(W, 198), new PointF(W - 315, 290), 0.28f, Color.FromArgb(255, 165, 130, 136));
                DrawPixelChainLine(g, propSheet, new PointF(W, 520), new PointF(W - 315, 428), 0.28f, Color.FromArgb(255, 165, 130, 136));
                break;
            case "gatehouse":
                DrawProp(g, propSheet, PropCrackedShield, 114, 96, 0.46f, Color.FromArgb(255, 192, 168, 176), 0.86f, -18f);
                DrawProp(g, propSheet, PropBrokenSword, W - 114, 96, 0.46f, Color.FromArgb(255, 192, 168, 176), 0.86f, 18f);
                DrawProp(g, propSheet, PropSkullPile, 102, H - 82, 0.42f, Color.FromArgb(255, 165, 142, 148), 0.82f);
                DrawProp(g, propSheet, PropCrackedShield, W - 102, H - 82, 0.42f, Color.FromArgb(255, 165, 142, 148), 0.82f, 16f);
                break;
            case "deep_mist":
                DrawProp(g, propSheet, PropHoodedStatue, 82, 412, 0.46f, Color.FromArgb(255, 142, 206, 248), 0.76f);
                DrawProp(g, propSheet, PropPillarBroken, 108, 106, 0.44f, Color.FromArgb(255, 128, 182, 224), 0.74f);
                DrawProp(g, propSheet, PropPillarShort, W - 86, 104, 0.44f, Color.FromArgb(255, 122, 174, 218), 0.72f);
                break;
            case "sunken":
                DrawProp(g, propSheet, PropSkeletonHeap, 92, 608, 0.44f, Color.FromArgb(255, 118, 168, 198), 0.72f);
                DrawProp(g, propSheet, PropPillarShort, W - 92, 104, 0.42f, Color.FromArgb(255, 108, 160, 194), 0.72f);
                break;
            case "echo_hall":
                DrawProp(g, propSheet, PropHoodedStatue, 188, 92, 0.36f, Color.FromArgb(255, 152, 204, 242), 0.78f);
                DrawProp(g, propSheet, PropHoodedStatue, W - 188, 92, 0.36f, Color.FromArgb(255, 152, 204, 242), 0.78f);
                DrawProp(g, propSheet, PropBanner, 306, 88, 0.42f, Color.FromArgb(255, 196, 134, 154), 0.86f);
                DrawProp(g, propSheet, PropBanner, W - 306, 88, 0.42f, Color.FromArgb(255, 196, 134, 154), 0.86f);
                break;
            case "chained_abyss":
                DrawPixelChainLine(g, propSheet, new PointF(-12, 86), new PointF(302, 206), 0.38f, Color.FromArgb(255, 204, 132, 118));
                DrawPixelChainLine(g, propSheet, new PointF(-12, 636), new PointF(264, 518), 0.38f, Color.FromArgb(255, 204, 132, 118));
                DrawPixelChainLine(g, propSheet, new PointF(W + 12, 92), new PointF(992, 248), 0.38f, Color.FromArgb(255, 204, 132, 118));
                DrawPixelChainLine(g, propSheet, new PointF(W + 12, 622), new PointF(958, 514), 0.38f, Color.FromArgb(255, 204, 132, 118));
                break;
            case "sanctum":
                DrawPixelChainLine(g, propSheet, new PointF(0, 72), new PointF(212, 164), 0.32f, Color.FromArgb(255, 178, 126, 144));
                DrawPixelChainLine(g, propSheet, new PointF(W, 72), new PointF(W - 212, 164), 0.32f, Color.FromArgb(255, 178, 126, 144));
                DrawPixelChainLine(g, propSheet, new PointF(0, H - 72), new PointF(204, H - 164), 0.32f, Color.FromArgb(255, 178, 126, 144));
                DrawPixelChainLine(g, propSheet, new PointF(W, H - 72), new PointF(W - 204, H - 164), 0.32f, Color.FromArgb(255, 178, 126, 144));
                PointF[] cb = { new PointF(84, 108), new PointF(W - 84, 108), new PointF(84, H - 98), new PointF(W - 84, H - 98) };
                foreach (var p in cb)
                {
                    DrawRadialGlow(g, p.X, p.Y, 115, 95, Color.FromArgb(105, 235, 34, 62));
                    DrawProp(g, propSheet, PropBrazier, p.X, p.Y, 0.38f, Color.FromArgb(255, 215, 155, 168), 0.92f);
                }
                break;
        }
    }

    private static void PaintWalkableFloorAndTexturedWalls(Graphics g, FloorSpec spec, Bitmap upperFloor, Bitmap deepFloor, Bitmap upperWall, Bitmap deepWall, Bitmap bossArena, Bitmap propSheet)
    {
        using (GraphicsPath polyPath = new GraphicsPath())
        {
            polyPath.AddPolygon(spec.Poly);

            // Soft atmospheric chasm rim-light ONLY along non-exit edges (keeps north doorway open & clean!)
            int pn = spec.Poly.Length;
            using (Pen rim1 = new Pen(Color.FromArgb(46, spec.RimGlow.R, spec.RimGlow.G, spec.RimGlow.B), 42f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            using (Pen rim2 = new Pen(Color.FromArgb(84, spec.RimGlow.R, spec.RimGlow.G, spec.RimGlow.B), 16f) { StartCap = LineCap.Round, EndCap = LineCap.Round })
            {
                for (int i = 0; i < pn; i++)
                {
                    PointF a = spec.Poly[i];
                    PointF b = spec.Poly[(i + 1) % pn];
                    if (IsExitEdge(a, b)) continue;
                    g.DrawLine(rim1, a, b);
                    g.DrawLine(rim2, a, b);
                }
            }

            // Clip strictly inside the irregular playable polygon
            GraphicsState clipState = g.Save();
            g.SetClip(polyPath);

            if (spec.UseBossArenaBase)
            {
                using (ImageAttributes ia = MakeTintAttributes(spec.FloorTint, spec.FloorBrightness))
                {
                    g.DrawImage(bossArena, new Rectangle(-30, -18, W + 60, H + 36), 0, 0, bossArena.Width, bossArena.Height, GraphicsUnit.Pixel, ia);
                }
            }
            else
            {
                Bitmap srcAtlas = spec.UseDeepFloor ? deepFloor : upperFloor;
                const int tileSrc = 176;
                const int drawTile = 160;
                g.InterpolationMode = InterpolationMode.NearestNeighbor;
                using (ImageAttributes ia = MakeTintAttributes(spec.FloorTint, spec.FloorBrightness))
                {
                    for (int ty = 0; ty < H / drawTile + 2; ty++)
                    {
                        for (int tx = 0; tx < W / drawTile + 2; tx++)
                        {
                            int idx = (spec.Floor * 7 + tx * 5 + ty * 3 + tx * ty * 2) % 24;
                            int cx = idx % 8;
                            int cy = idx / 8;
                            int sx = 8 + cx * (176 + 16);
                            int sy = 8 + cy * (176 + 16);
                            g.DrawImage(
                                srcAtlas,
                                new Rectangle(tx * drawTile, ty * drawTile, drawTile + 1, drawTile + 1),
                                sx, sy, tileSrc, tileSrc,
                                GraphicsUnit.Pixel, ia
                            );
                        }
                    }
                }
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            }

            // Subtle, organic floor atmosphere (NO flat vector boxes or circles!)
            switch (spec.OuterTheme)
            {
                case "bastion":
                    DrawProp(g, propSheet, PropBloodPool, 420, 490, 0.42f, Color.FromArgb(255, 170, 90, 96), 0.34f);
                    DrawProp(g, propSheet, PropBloodPool, 845, 240, 0.36f, Color.FromArgb(255, 170, 90, 96), 0.30f);
                    break;
                case "crypt":
                    using (LinearGradientBrush runner = new LinearGradientBrush(new Rectangle(576, 60, 128, 600), Color.FromArgb(72, 138, 20, 32), Color.FromArgb(44, 96, 14, 24), LinearGradientMode.Vertical))
                        g.FillRectangle(runner, 576, 60, 128, 600);
                    DrawRadialGlow(g, 390, 210, 145, 115, Color.FromArgb(44, 235, 62, 68));
                    DrawRadialGlow(g, 890, 210, 145, 115, Color.FromArgb(44, 235, 62, 68));
                    break;
                case "ossuary":
                    DrawRadialGlow(g, 330, 360, 145, 105, Color.FromArgb(52, 235, 58, 66));
                    DrawRadialGlow(g, 950, 360, 145, 105, Color.FromArgb(52, 235, 58, 66));
                    DrawProp(g, propSheet, PropBloodPool, 640, 360, 0.48f, Color.FromArgb(255, 160, 72, 82), 0.28f);
                    break;
                case "gatehouse":
                    DrawProp(g, propSheet, PropBloodPool, 535, 430, 0.46f, Color.FromArgb(255, 175, 86, 92), 0.38f);
                    DrawProp(g, propSheet, PropBloodPool, 745, 260, 0.40f, Color.FromArgb(255, 175, 86, 92), 0.32f);
                    DrawRadialGlow(g, 640, 96, 210, 115, Color.FromArgb(52, 230, 42, 58));
                    break;
                case "deep_mist":
                    DrawRadialGlow(g, 290, 310, 220, 170, Color.FromArgb(42, 120, 202, 250));
                    DrawRadialGlow(g, 930, 430, 220, 160, Color.FromArgb(36, 112, 190, 242));
                    break;
                case "sunken":
                    DrawRadialGlow(g, 280, 250, 165, 95, Color.FromArgb(38, 72, 152, 212));
                    DrawRadialGlow(g, 960, 470, 175, 100, Color.FromArgb(38, 72, 152, 212));
                    DrawRadialGlow(g, 640, 360, 150, 85, Color.FromArgb(28, 86, 164, 218));
                    break;
                case "crimson_rift":
                    DrawRadialGlow(g, 195, 355, 190, 145, Color.FromArgb(58, 255, 34, 62));
                    DrawRadialGlow(g, 1085, 355, 190, 145, Color.FromArgb(58, 255, 34, 62));
                    break;
                case "echo_hall":
                    using (LinearGradientBrush nave = new LinearGradientBrush(new Rectangle(575, 60, 130, 600), Color.FromArgb(56, 112, 24, 48), Color.FromArgb(36, 80, 18, 36), LinearGradientMode.Vertical))
                        g.FillRectangle(nave, 575, 60, 130, 600);
                    DrawRadialGlow(g, 190, 250, 145, 105, Color.FromArgb(42, 114, 198, 252));
                    DrawRadialGlow(g, 1090, 250, 145, 105, Color.FromArgb(42, 114, 198, 252));
                    DrawRadialGlow(g, 190, 465, 145, 105, Color.FromArgb(42, 114, 198, 252));
                    DrawRadialGlow(g, 1090, 465, 145, 105, Color.FromArgb(42, 114, 198, 252));
                    break;
                case "chained_abyss":
                    DrawRadialGlow(g, 220, 450, 185, 135, Color.FromArgb(54, 252, 68, 42));
                    DrawRadialGlow(g, 1050, 250, 185, 135, Color.FromArgb(54, 252, 68, 42));
                    break;
                case "sanctum":
                    // Asset 50 already has the hand-painted crimson ritual circle — just subtle soft crimson hearth glow!
                    DrawRadialGlow(g, 640, 355, 290, 220, Color.FromArgb(34, 240, 34, 68));
                    break;
            }

            // Soft dark contact shadow cast inward from the irregular perimeter walls
            using (Pen innerAo1 = new Pen(Color.FromArgb(145, 4, 2, 8), 34f) { LineJoin = LineJoin.Round })
                g.DrawPath(innerAo1, polyPath);
            using (Pen innerAo2 = new Pen(Color.FromArgb(190, 4, 2, 8), 14f) { LineJoin = LineJoin.Round })
                g.DrawPath(innerAo2, polyPath);

            // Soft welcoming glow at north exit threshold & south arrival
            DrawRadialGlow(g, 640, 68, 108, 44, Color.FromArgb(55, spec.RimGlow.R, spec.RimGlow.G, spec.RimGlow.B));
            DrawRadialGlow(g, 640, 622, 92, 38, Color.FromArgb(34, spec.RimGlow.R, spec.RimGlow.G, spec.RimGlow.B));

            g.Restore(clipState);

            // REAL PIXEL-ART STONE MASONRY WALLS tiled & rotated cleanly along EVERY irregular edge!
            Bitmap wallSheet = spec.UseDeepFloor ? deepWall : upperWall;
            DrawTexturedIrregularWalls(g, spec, wallSheet, propSheet);
        }
    }

    private static void DrawTexturedIrregularWalls(Graphics g, FloorSpec spec, Bitmap wallSheet, Bitmap propSheet)
    {
        int n = spec.Poly.Length;
        const float wallDepth = 30f;
        const float tileSpan = 66f;

        using (ImageAttributes ia = MakeTintAttributes(spec.WallTint, 0.96f))
        {
            for (int i = 0; i < n; i++)
            {
                PointF a = spec.Poly[i];
                PointF b = spec.Poly[(i + 1) % n];
                if (IsExitEdge(a, b)) continue;

                float dx = b.X - a.X;
                float dy = b.Y - a.Y;
                float len = (float)Math.Sqrt(dx * dx + dy * dy);
                if (len < 1f) continue;

                float angleDeg = (float)(Math.Atan2(dy, dx) * 180.0 / Math.PI);
                GraphicsState st = g.Save();
                g.TranslateTransform(a.X, a.Y);
                g.RotateTransform(angleDeg);

                // Clip tightly to the exact edge segment strip (outward is -Y in rotated CW coordinates)
                g.SetClip(new RectangleF(-2f, -wallDepth, len + 4f, wallDepth + 4f));

                int count = Math.Max(1, (int)Math.Ceiling(len / tileSpan));
                float actualW = (len + 4f) / count;
                for (int k = 0; k < count; k++)
                {
                    Rectangle crop = WallStripCrops[(spec.Floor + i * 3 + k) % WallStripCrops.Length];
                    g.DrawImage(
                        wallSheet,
                        new Rectangle((int)(-2f + k * actualW), (int)(-wallDepth), (int)Math.Ceiling(actualW) + 1, (int)wallDepth + 2),
                        crop.X, crop.Y, crop.Width, crop.Height,
                        GraphicsUnit.Pixel, ia
                    );
                }

                // Crisp dark pixel outline on outer & inner masonry seams
                using (Pen darkOuter = new Pen(Color.FromArgb(230, 6, 4, 10), 2.5f))
                {
                    g.DrawLine(darkOuter, -2f, -wallDepth, len + 2f, -wallDepth);
                    g.DrawLine(darkOuter, -2f, 1f, len + 2f, 1f);
                }
                using (Pen subtleRim = new Pen(Color.FromArgb(88, spec.RimGlow.R, spec.RimGlow.G, spec.RimGlow.B), 1.6f))
                    g.DrawLine(subtleRim, -2f, -wallDepth + 1.5f, len + 2f, -wallDepth + 1.5f);

                g.Restore(st);
            }
        }

        // Pixel-art stone pillar caps at every vertex so irregular angles meet with real masonry!
        for (int i = 0; i < n; i++)
        {
            PointF v = spec.Poly[i];
            float capScale = (v.Y <= 60f && (Math.Abs(v.X - 548f) < 6f || Math.Abs(v.X - 732f) < 6f)) ? 0.28f : 0.23f;
            DrawProp(g, propSheet, CornerStoneCrop, v.X, v.Y - 4f, capScale, spec.WallTint, 1.0f);
        }
    }

    private static Bitmap MakeObstacleCanvas(Action<Graphics> drawAction)
    {
        Bitmap bmp = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.CompositingQuality = CompositingQuality.HighQuality;
            drawAction(g);
        }
        return bmp;
    }

    // Crisp pixel-grid rasterizer helper for custom pixel-art details (snaps to 4px grid!)
    private static void DrawPixelRect(Graphics g, Color color, int gx, int gy, int gw, int gh, int px = 4)
    {
        using (SolidBrush b = new SolidBrush(color))
            g.FillRectangle(b, gx * px, gy * px, gw * px, gh * px);
    }

    private static void DrawGroundShadow(Graphics g, float cx, float cy, float rx, float ry, Color? rimTint = null)
    {
        if (rimTint.HasValue)
            DrawRadialGlow(g, cx, cy, rx * 1.25f, ry * 1.35f, rimTint.Value);
        DrawRadialGlow(g, cx, cy, rx, ry, Color.FromArgb(185, 5, 3, 8));
    }

    private static void DrawEnergyCrack(Graphics g, PointF[] pts, Color outerGlow, Color hotCore)
    {
        using (Pen p1 = new Pen(outerGlow, 7f) { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        using (Pen p2 = new Pen(Color.FromArgb(215, outerGlow.R, outerGlow.G, outerGlow.B), 3.4f) { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        using (Pen p3 = new Pen(hotCore, 1.6f) { LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round })
        {
            g.DrawLines(p1, pts);
            g.DrawLines(p2, pts);
            g.DrawLines(p3, pts);
        }
    }

    private static void GenerateObstacles(string obstacleDir, Bitmap propSheet, Bitmap bossAura, Bitmap deepWall)
    {
        Directory.CreateDirectory(obstacleDir);

        Action<string, Action<Graphics>> save = (name, fn) => {
            using (Bitmap b = MakeObstacleCanvas(fn))
                b.Save(Path.Combine(obstacleDir, name), ImageFormat.Png);
        };

        // FLOOR 01 — Outer Bastion
        save("Floor 01 — Ruined Bastion Pillar.png", g => {
            DrawGroundShadow(g, 128, 208, 72, 28, Color.FromArgb(48, 190, 52, 62));
            DrawProp(g, propSheet, PropRubble, 108, 196, 0.36f, Color.FromArgb(255, 200, 192, 194));
            DrawProp(g, propSheet, PropPillarBroken, 132, 122, 0.56f, Color.FromArgb(255, 232, 220, 220));
        });
        save("Floor 01 — Bastion Barricade.png", g => {
            DrawGroundShadow(g, 128, 206, 82, 28);
            DrawProp(g, propSheet, PropBarrel, 82, 166, 0.42f, Color.FromArgb(255, 225, 212, 205));
            DrawProp(g, propSheet, PropCrate, 146, 162, 0.56f, Color.FromArgb(255, 232, 216, 206));
            DrawProp(g, propSheet, PropBrokenSword, 188, 178, 0.32f, Color.FromArgb(255, 220, 210, 215), 1f, 24f);
        });

        // FLOOR 02 — Watchman's Crypt
        save("Floor 02 — Crypt Brazier Pedestal.png", g => {
            DrawGroundShadow(g, 128, 208, 74, 28, Color.FromArgb(95, 245, 56, 64));
            DrawProp(g, propSheet, PropBrazier, 128, 150, 0.58f, Color.FromArgb(255, 242, 215, 215));
            DrawRadialGlow(g, 128, 84, 62, 54, Color.FromArgb(135, 255, 68, 52));
            DrawProp(g, propSheet, PropWallTorch, 128, 92, 0.40f, Color.FromArgb(255, 255, 235, 215));
        });
        save("Floor 02 — Fallen Crypt Stone.png", g => {
            DrawGroundShadow(g, 128, 208, 78, 28, Color.FromArgb(55, 195, 42, 52));
            DrawProp(g, propSheet, PropPillarShort, 122, 136, 0.56f, Color.FromArgb(255, 224, 198, 200));
            DrawProp(g, propSheet, PropSkullPile, 166, 192, 0.34f, Color.FromArgb(255, 228, 204, 202));
        });

        // FLOOR 03 — Ossuary Bridge
        save("Floor 03 — Ossuary Skull Mound.png", g => {
            DrawGroundShadow(g, 128, 202, 86, 30, Color.FromArgb(85, 215, 34, 48));
            DrawProp(g, propSheet, PropBloodPool, 128, 196, 0.52f, Color.FromArgb(255, 205, 85, 95), 0.72f);
            DrawProp(g, propSheet, PropSkeletonHeap, 122, 166, 0.62f, Color.FromArgb(255, 236, 206, 206));
            DrawProp(g, propSheet, PropSkullPile, 134, 138, 0.54f, Color.FromArgb(255, 248, 224, 222));
        });
        save("Floor 03 — Bridge Flame Pillar.png", g => {
            DrawGroundShadow(g, 128, 210, 68, 28, Color.FromArgb(95, 240, 52, 64));
            DrawProp(g, propSheet, PropPillarBanner, 128, 126, 0.54f, Color.FromArgb(255, 238, 210, 214));
            DrawRadialGlow(g, 128, 42, 48, 38, Color.FromArgb(145, 255, 62, 58));
            DrawProp(g, propSheet, PropWallTorch, 128, 48, 0.28f, Color.FromArgb(255, 255, 230, 215));
        });

        // FLOOR 04 — The Iron Gatehouse (crisp pixel-art portcullis barricade built on 4px grid + pixel chains!)
        save("Floor 04 — Iron Gate Barricade.png", g => {
            DrawGroundShadow(g, 128, 206, 92, 28, Color.FromArgb(85, 225, 36, 52));
            Color outline = Color.FromArgb(255, 16, 12, 20);
            Color ironDark = Color.FromArgb(255, 42, 38, 50);
            Color ironMid = Color.FromArgb(255, 76, 72, 88);
            Color ironHi = Color.FromArgb(255, 134, 128, 148);
            Color rust = Color.FromArgb(255, 110, 48, 54);
            // Horizontal pixel-art crossbeams
            int[] beamYs = { 26, 40 };
            foreach (int by in beamYs)
            {
                DrawPixelRect(g, outline, 9, by, 46, 5);
                DrawPixelRect(g, ironDark, 10, by + 1, 44, 3);
                DrawPixelRect(g, ironMid, 10, by + 1, 44, 1);
                DrawPixelRect(g, ironHi, 11, by + 1, 42, 1);
            }
            // Six jagged pixel-art iron spikes
            for (int i = 0; i < 6; i++)
            {
                int bx = 12 + i * 7;
                DrawPixelRect(g, outline, bx + 1, 12, 2, 3);
                DrawPixelRect(g, outline, bx, 15, 4, 37);
                DrawPixelRect(g, ironDark, bx + 1, 14, 2, 37);
                DrawPixelRect(g, ironMid, bx + 1, 15, 2, 34);
                DrawPixelRect(g, ironHi, bx + 1, 14, 1, 34);
                if (i % 2 == 0) DrawPixelRect(g, rust, bx + 2, 22 + (i * 3), 1, 4);
                // Rivet studs
                DrawPixelRect(g, ironHi, bx + 1, 27, 1, 1);
                DrawPixelRect(g, ironHi, bx + 1, 41, 1, 1);
            }
            DrawPixelChainLine(g, propSheet, new PointF(42, 116), new PointF(214, 174), 0.34f, Color.FromArgb(255, 198, 178, 188));
        });
        save("Floor 04 — Fallen Knight Relics.png", g => {
            DrawGroundShadow(g, 128, 204, 84, 28, Color.FromArgb(72, 205, 36, 50));
            DrawProp(g, propSheet, PropRubble, 126, 178, 0.56f, Color.FromArgb(255, 205, 198, 206));
            DrawProp(g, propSheet, PropCrackedShield, 112, 148, 0.52f, Color.FromArgb(255, 240, 220, 224), 1f, -12f);
            DrawProp(g, propSheet, PropBrokenSword, 164, 146, 0.44f, Color.FromArgb(255, 232, 224, 230), 1f, 18f);
        });

        // FLOOR 05 — Threshold of the Deep
        save("Floor 05 — Abyssal Monolith.png", g => {
            DrawGroundShadow(g, 128, 210, 76, 28, Color.FromArgb(115, 96, 192, 255));
            DrawProp(g, propSheet, PropPillarBroken, 128, 120, 0.58f, Color.FromArgb(255, 148, 202, 242));
            DrawEnergyCrack(g, Pts(126, 86, 118, 112, 134, 134, 122, 162, 130, 184), Color.FromArgb(115, 86, 208, 255), Color.FromArgb(245, 224, 248, 255));
        });
        save("Floor 05 — Deep Mist Tombstone.png", g => {
            DrawGroundShadow(g, 128, 210, 72, 28, Color.FromArgb(125, 112, 212, 255));
            DrawProp(g, propSheet, PropHoodedStatue, 128, 120, 0.54f, Color.FromArgb(255, 158, 212, 248));
            DrawRadialGlow(g, 122, 56, 10, 8, Color.FromArgb(220, 155, 238, 255));
            DrawRadialGlow(g, 134, 56, 10, 8, Color.FromArgb(220, 155, 238, 255));
        });

        // FLOOR 06 — Sunken Catacombs (pixel-art stone-textured carved sarcophagus!)
        save("Floor 06 — Sunken Sarcophagus.png", g => {
            DrawRadialGlow(g, 128, 198, 104, 42, Color.FromArgb(120, 46, 122, 182));
            DrawGroundShadow(g, 128, 194, 86, 28);
            Rectangle bodyRect = new Rectangle(48, 130, 160, 68);
            Rectangle lidRect = new Rectangle(58, 96, 140, 38);
            using (ImageAttributes iaBody = MakeTintAttributes(Color.FromArgb(255, 120, 174, 214), 0.78f))
            using (ImageAttributes iaLid  = MakeTintAttributes(Color.FromArgb(255, 148, 204, 240), 0.96f))
            {
                g.DrawImage(deepWall, bodyRect, 170, 14, 132, 118, GraphicsUnit.Pixel, iaBody);
                g.DrawImage(deepWall, lidRect, 474, 14, 132, 118, GraphicsUnit.Pixel, iaLid);
            }
            using (Pen outPen = new Pen(Color.FromArgb(255, 10, 16, 24), 4f))
            using (Pen hiPen = new Pen(Color.FromArgb(210, 146, 206, 242), 2f))
            {
                g.DrawRectangle(outPen, bodyRect);
                g.DrawRectangle(outPen, lidRect);
                g.DrawLine(hiPen, lidRect.Left + 2, lidRect.Top + 2, lidRect.Right - 2, lidRect.Top + 2);
                g.DrawLine(hiPen, bodyRect.Left + 2, bodyRect.Top + 2, bodyRect.Right - 2, bodyRect.Top + 2);
            }
            DrawProp(g, propSheet, PropSkullPile, 184, 186, 0.28f, Color.FromArgb(255, 148, 202, 232), 0.94f);
            DrawProp(g, propSheet, PropRubble, 70, 192, 0.24f, Color.FromArgb(255, 122, 176, 212), 0.88f);
            DrawRadialGlow(g, 128, 96, 36, 30, Color.FromArgb(125, 120, 218, 255));
        });
        save("Floor 06 — Flooded Stone Pillar.png", g => {
            DrawRadialGlow(g, 128, 208, 94, 36, Color.FromArgb(115, 62, 146, 204));
            DrawGroundShadow(g, 128, 204, 68, 24);
            DrawProp(g, propSheet, PropPillarIntact, 128, 118, 0.56f, Color.FromArgb(255, 144, 196, 226));
            DrawProp(g, propSheet, PropRubble, 134, 202, 0.32f, Color.FromArgb(255, 118, 174, 206), 0.85f);
        });

        // FLOOR 07 — The Crimson Rift (authentic pixel-art obsidian spire + Asset 39 crimson boss aura!)
        save("Floor 07 — Crimson Rift Crystal.png", g => {
            DrawGroundShadow(g, 128, 208, 86, 30, Color.FromArgb(165, 255, 28, 62));
            DrawProp(g, bossAura, new Rectangle(0, 0, bossAura.Width, bossAura.Height), 128, 148, 0.145f, Color.FromArgb(255, 255, 120, 142), 0.88f);
            DrawProp(g, propSheet, PropPillarBroken, 128, 122, 0.58f, Color.FromArgb(255, 138, 56, 74));
            DrawEnergyCrack(g, Pts(126, 62, 119, 96, 133, 122, 121, 152, 130, 186), Color.FromArgb(135, 255, 28, 64), Color.FromArgb(255, 255, 205, 212));
        });
        save("Floor 07 — Shattered Basalt Rocks.png", g => {
            DrawGroundShadow(g, 128, 202, 88, 30, Color.FromArgb(155, 255, 24, 54));
            DrawProp(g, propSheet, PropRubble, 128, 168, 0.68f, Color.FromArgb(255, 160, 88, 102));
            DrawEnergyCrack(g, Pts(78, 174, 106, 158, 136, 170, 176, 154), Color.FromArgb(135, 255, 28, 60), Color.FromArgb(255, 255, 205, 212));
        });

        // FLOOR 08 — Hall of Echoing Graves
        save("Floor 08 — Echoing Grave Monument.png", g => {
            DrawGroundShadow(g, 128, 212, 78, 28, Color.FromArgb(125, 112, 206, 255));
            DrawProp(g, propSheet, PropKnightStatue, 128, 118, 0.52f, Color.FromArgb(255, 186, 204, 232));
            DrawProp(g, propSheet, PropBrokenSword, 176, 186, 0.28f, Color.FromArgb(255, 185, 218, 245), 1f, 12f);
            DrawRadialGlow(g, 128, 62, 34, 24, Color.FromArgb(115, 120, 216, 255));
        });
        save("Floor 08 — Haunted Nave Pillar.png", g => {
            DrawGroundShadow(g, 128, 212, 70, 28, Color.FromArgb(105, 205, 56, 112));
            DrawProp(g, propSheet, PropPillarBanner, 128, 120, 0.56f, Color.FromArgb(255, 196, 174, 216));
            DrawRadialGlow(g, 128, 174, 52, 34, Color.FromArgb(75, 115, 208, 255));
        });

        // FLOOR 09 — The Chained Abyss
        save("Floor 09 — Abyssal Chain Anchor.png", g => {
            DrawGroundShadow(g, 128, 208, 84, 28, Color.FromArgb(150, 255, 68, 38));
            DrawProp(g, propSheet, PropPillarShort, 128, 134, 0.58f, Color.FromArgb(255, 178, 114, 108));
            DrawPixelChainLine(g, propSheet, new PointF(68, 112), new PointF(188, 154), 0.34f, Color.FromArgb(255, 224, 152, 134));
            DrawPixelChainLine(g, propSheet, new PointF(74, 168), new PointF(184, 132), 0.34f, Color.FromArgb(255, 224, 152, 134));
        });
        save("Floor 09 — Volcanic Spire Rock.png", g => {
            DrawGroundShadow(g, 128, 208, 80, 28, Color.FromArgb(155, 255, 76, 40));
            DrawProp(g, propSheet, PropPillarBroken, 128, 120, 0.56f, Color.FromArgb(255, 168, 100, 94));
            DrawEnergyCrack(g, Pts(120, 74, 134, 112, 122, 152, 132, 190), Color.FromArgb(135, 255, 72, 36), Color.FromArgb(255, 255, 222, 152));
        });

        // FLOOR 10 — Sanctum of the Hollow Warden
        save("Floor 10 — Sanctum Ritual Brazier.png", g => {
            DrawGroundShadow(g, 128, 208, 82, 30, Color.FromArgb(165, 255, 36, 68));
            DrawProp(g, propSheet, PropBrazier, 128, 148, 0.58f, Color.FromArgb(255, 202, 152, 168));
            DrawRadialGlow(g, 128, 82, 60, 52, Color.FromArgb(155, 255, 36, 72));
            DrawProp(g, propSheet, PropWallTorch, 128, 88, 0.38f, Color.FromArgb(255, 255, 198, 214));
        });
        save("Floor 10 — Obsidian Throne Pillar.png", g => {
            DrawGroundShadow(g, 128, 212, 74, 28, Color.FromArgb(145, 245, 34, 68));
            DrawProp(g, propSheet, PropPillarBanner, 128, 120, 0.56f, Color.FromArgb(255, 178, 138, 156));
            DrawRadialGlow(g, 128, 132, 38, 62, Color.FromArgb(72, 255, 34, 68));
        });
    }

    public static void Run(string assetsRoot)
    {
        string mapDir = Path.Combine(assetsRoot, "FLOOR MAP ASSETS");
        string obstacleDir = Path.Combine(assetsRoot, "FLOOR OBSTACLE ASSETS");
        Directory.CreateDirectory(mapDir);
        Directory.CreateDirectory(obstacleDir);

        string envDir = Path.Combine(assetsRoot, "DUNGEON ENVIRONMENT ASSETS");
        string vfxDir = Path.Combine(assetsRoot, "VISUAL EFFECTS ASSETS");
        using (Bitmap upperFloor = new Bitmap(Path.Combine(envDir, "Asset 27 — Upper dungeon floor tileset.png")))
        using (Bitmap deepFloor  = new Bitmap(Path.Combine(envDir, "Asset 28 — Deep dungeon floor tileset.png")))
        using (Bitmap upperWall  = new Bitmap(Path.Combine(envDir, "Asset 29 - Dungeon Walls and Corners.png")))
        using (Bitmap deepWall   = new Bitmap(Path.Combine(envDir, "Asset 30 — Deep dungeon walls.png")))
        using (Bitmap propSheet  = new Bitmap(Path.Combine(envDir, "Asset 33 - Dungeon Pillars and Props.png")))
        using (Bitmap bossArena  = new Bitmap(Path.Combine(assetsRoot, "Floor 5 Reveal Cutscenes", "Asset 50 — Floor 5 boss arena background.png")))
        using (Bitmap embersOv   = new Bitmap(Path.Combine(vfxDir, "Cutscene Embers and Mist Overlay.png")))
        using (Bitmap bossAura   = new Bitmap(Path.Combine(vfxDir, "Asset 39 — Boss Aura.png")))
        {
            foreach (FloorSpec spec in GetSpecs())
            {
                using (Bitmap map = new Bitmap(W, H, PixelFormat.Format32bppArgb))
                {
                    using (Graphics g = Graphics.FromImage(map))
                    {
                        g.SmoothingMode = SmoothingMode.HighQuality;
                        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        g.CompositingQuality = CompositingQuality.HighQuality;

                        PaintOuterCutsceneBackdrop(g, spec, assetsRoot, propSheet);
                        PaintWalkableFloorAndTexturedWalls(g, spec, upperFloor, deepFloor, upperWall, deepWall, bossArena, propSheet);
                    }

                    // Tie the outer chasm & irregular silhouette together with subtle pixel-art ember/mist wisps
                    BlendAdditiveEmbers(map, embersOv, 0.42f, spec.RimGlow);

                    string outPath = Path.Combine(mapDir, spec.MapFile);
                    map.Save(outPath, ImageFormat.Png);
                }
            }

            GenerateObstacles(obstacleDir, propSheet, bossAura, deepWall);
        }
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing
$assetsRoot = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS"
[FloorAssetGeneratorV2]::Run($assetsRoot)
Write-Output "Regenerated all 10 pixel-art irregular floor maps and 20 pixel-art obstacles."
