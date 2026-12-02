Add-Type -AssemblyName System.Drawing

$csharp = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class QolAndTutorialAssetGenerator
{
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

    private static Graphics CreateHighQualityGraphics(Bitmap bmp)
    {
        Graphics g = Graphics.FromImage(bmp);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.Clear(Color.Transparent);
        return g;
    }

    public static void GenerateForgeLock(string outPath)
    {
        using (Bitmap bmp = new Bitmap(128, 128, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHighQualityGraphics(bmp))
        {
            // Subtle crimson seal aura
            DrawRadialGlow(g, 64f, 68f, 54f, 54f, Color.FromArgb(95, 255, 64, 90));

            // Heavy wrought-iron shackle
            using (Pen shackleShadow = new Pen(Color.FromArgb(200, 14, 10, 18), 16f))
            using (Pen shackleOuter = new Pen(Color.FromArgb(255, 92, 78, 96), 12f))
            using (Pen shackleHi = new Pen(Color.FromArgb(215, 190, 178, 196), 3.5f))
            {
                shackleShadow.StartCap = LineCap.Round; shackleShadow.EndCap = LineCap.Round;
                shackleOuter.StartCap = LineCap.Round; shackleOuter.EndCap = LineCap.Round;
                shackleHi.StartCap = LineCap.Round; shackleHi.EndCap = LineCap.Round;
                g.DrawArc(shackleShadow, 36f, 16f, 56f, 64f, 180f, 180f);
                g.DrawArc(shackleOuter, 36f, 16f, 56f, 64f, 180f, 180f);
                g.DrawArc(shackleHi, 39f, 19f, 50f, 58f, 200f, 140f);
            }

            // Gothic angular lock body (octagonal iron plate)
            PointF[] body = new PointF[] {
                new PointF(28f, 56f),
                new PointF(100f, 56f),
                new PointF(106f, 64f),
                new PointF(104f, 104f),
                new PointF(92f, 116f),
                new PointF(36f, 116f),
                new PointF(24f, 104f),
                new PointF(22f, 64f),
            };
            using (LinearGradientBrush bg = new LinearGradientBrush(
                new RectangleF(22f, 54f, 84f, 64f),
                Color.FromArgb(255, 62, 46, 60),
                Color.FromArgb(255, 24, 16, 28),
                90f))
            {
                g.FillPolygon(bg, body);
            }
            using (Pen border = new Pen(Color.FromArgb(255, 185, 142, 128), 3f))
            {
                g.DrawPolygon(border, body);
            }

            // Inner recessed gothic frame
            PointF[] inner = new PointF[] {
                new PointF(34f, 63f),
                new PointF(94f, 63f),
                new PointF(97f, 101f),
                new PointF(88f, 109f),
                new PointF(40f, 109f),
                new PointF(31f, 101f),
            };
            using (Pen innerPen = new Pen(Color.FromArgb(190, 255, 76, 102), 2f))
            {
                g.DrawPolygon(innerPen, inner);
            }

            // Corner rivets
            float[,] rivets = { { 33f, 64f }, { 95f, 64f }, { 33f, 103f }, { 95f, 103f } };
            using (SolidBrush rivetBrush = new SolidBrush(Color.FromArgb(230, 224, 186, 152)))
            {
                for (int i = 0; i < 4; i++)
                    g.FillEllipse(rivetBrush, rivets[i, 0] - 2.5f, rivets[i, 1] - 2.5f, 5f, 5f);
            }

            // Glowing crimson keyhole
            DrawRadialGlow(g, 64f, 84f, 22f, 22f, Color.FromArgb(150, 255, 64, 92));
            using (SolidBrush khBrush = new SolidBrush(Color.FromArgb(255, 255, 86, 112)))
            {
                g.FillEllipse(khBrush, 56f, 70f, 16f, 16f);
                PointF[] slot = new PointF[] {
                    new PointF(60f, 82f),
                    new PointF(68f, 82f),
                    new PointF(71f, 102f),
                    new PointF(57f, 102f),
                };
                g.FillPolygon(khBrush, slot);
            }
            using (SolidBrush khCore = new SolidBrush(Color.FromArgb(230, 255, 224, 214)))
            {
                g.FillEllipse(khCore, 60f, 74f, 8f, 8f);
            }

            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    public static void GenerateForgeUnlockedSeal(string outPath)
    {
        using (Bitmap bmp = new Bitmap(128, 128, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHighQualityGraphics(bmp))
        {
            DrawRadialGlow(g, 64f, 64f, 60f, 60f, Color.FromArgb(145, 255, 198, 92));
            DrawRadialGlow(g, 64f, 64f, 38f, 38f, Color.FromArgb(175, 255, 76, 102));

            // 8-point radiant star seal
            PointF[] star = new PointF[16];
            for (int i = 0; i < 16; i++)
            {
                double ang = (Math.PI * 2.0 * i / 16.0) - Math.PI / 2.0;
                float r = (i % 2 == 0) ? 54f : 24f;
                star[i] = new PointF(64f + (float)Math.Cos(ang) * r, 64f + (float)Math.Sin(ang) * r);
            }
            using (LinearGradientBrush starBrush = new LinearGradientBrush(
                new RectangleF(10f, 10f, 108f, 108f),
                Color.FromArgb(255, 255, 226, 148),
                Color.FromArgb(255, 232, 68, 96),
                60f))
            {
                g.FillPolygon(starBrush, star);
            }
            using (Pen starEdge = new Pen(Color.FromArgb(230, 255, 246, 214), 2.2f))
            {
                g.DrawPolygon(starEdge, star);
            }

            // Inner crimson medallion
            using (SolidBrush coreBg = new SolidBrush(Color.FromArgb(255, 34, 16, 28)))
            using (Pen coreRing = new Pen(Color.FromArgb(255, 255, 212, 130), 3.2f))
            {
                g.FillEllipse(coreBg, 38f, 38f, 52f, 52f);
                g.DrawEllipse(coreRing, 38f, 38f, 52f, 52f);
            }

            // Soul flame diamond inside medallion
            PointF[] flame = new PointF[] {
                new PointF(64f, 44f),
                new PointF(77f, 64f),
                new PointF(64f, 84f),
                new PointF(51f, 64f),
            };
            using (LinearGradientBrush flameBrush = new LinearGradientBrush(
                new RectangleF(50f, 44f, 28f, 40f),
                Color.FromArgb(255, 160, 238, 255),
                Color.FromArgb(255, 76, 184, 255),
                90f))
            {
                g.FillPolygon(flameBrush, flame);
            }
            using (SolidBrush spark = new SolidBrush(Color.FromArgb(245, 255, 255, 255)))
            {
                g.FillEllipse(spark, 60f, 58f, 8f, 8f);
            }

            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    public static void GenerateExitArrow(string outPath)
    {
        using (Bitmap bmp = new Bitmap(96, 96, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHighQualityGraphics(bmp))
        {
            // Pointing RIGHT (+X) so rotation = angle works cleanly in Godot
            DrawRadialGlow(g, 52f, 48f, 40f, 36f, Color.FromArgb(140, 255, 206, 102));

            // Back echo chevron
            PointF[] backChev = new PointF[] {
                new PointF(14f, 24f),
                new PointF(34f, 48f),
                new PointF(14f, 72f),
                new PointF(26f, 72f),
                new PointF(46f, 48f),
                new PointF(26f, 24f),
            };
            using (SolidBrush backBrush = new SolidBrush(Color.FromArgb(190, 255, 86, 112)))
            {
                g.FillPolygon(backBrush, backChev);
            }

            // Main forged gold-crimson arrow
            PointF[] mainArrow = new PointF[] {
                new PointF(34f, 16f),
                new PointF(84f, 48f),
                new PointF(34f, 80f),
                new PointF(48f, 48f),
            };
            using (LinearGradientBrush arrowBrush = new LinearGradientBrush(
                new RectangleF(34f, 16f, 52f, 64f),
                Color.FromArgb(255, 255, 232, 152),
                Color.FromArgb(255, 255, 92, 108),
                0f))
            {
                g.FillPolygon(arrowBrush, mainArrow);
            }
            using (Pen arrowEdge = new Pen(Color.FromArgb(255, 255, 248, 224), 2.6f))
            {
                g.DrawPolygon(arrowEdge, mainArrow);
            }

            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    public static void GenerateNotificationPip(string outPath)
    {
        using (Bitmap bmp = new Bitmap(48, 48, PixelFormat.Format32bppArgb))
        using (Graphics g = CreateHighQualityGraphics(bmp))
        {
            DrawRadialGlow(g, 24f, 24f, 22f, 22f, Color.FromArgb(180, 255, 210, 90));
            PointF[] diamond = new PointF[] {
                new PointF(24f, 6f),
                new PointF(42f, 24f),
                new PointF(24f, 42f),
                new PointF(6f, 24f),
            };
            using (LinearGradientBrush b = new LinearGradientBrush(
                new RectangleF(6f, 6f, 36f, 36f),
                Color.FromArgb(255, 255, 246, 186),
                Color.FromArgb(255, 255, 168, 48),
                45f))
            {
                g.FillPolygon(b, diamond);
            }
            using (Pen p = new Pen(Color.FromArgb(255, 255, 255, 240), 2f))
            {
                g.DrawPolygon(p, diamond);
            }
            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing

$root = Split-Path -Parent $PSScriptRoot
[QolAndTutorialAssetGenerator]::GenerateForgeLock((Join-Path $root "ASSETS\UI ASSETS\Menus\Icon — Forge Lock.png"))
[QolAndTutorialAssetGenerator]::GenerateForgeUnlockedSeal((Join-Path $root "ASSETS\UI ASSETS\Menus\Icon — Forge Unlocked Seal.png"))
[QolAndTutorialAssetGenerator]::GenerateExitArrow((Join-Path $root "ASSETS\UI ASSETS\HUD\Hud Exit Arrow.png"))
[QolAndTutorialAssetGenerator]::GenerateNotificationPip((Join-Path $root "ASSETS\UI ASSETS\HUD\Hud Notification Pip.png"))
Write-Host "Generated QoL and Tutorial UI icons successfully."
