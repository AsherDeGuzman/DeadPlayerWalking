$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$assetDir = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\PICKUPS AND GAMEPLAY ASSETS"
$hudElementsPath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\UI ASSETS\Asset 43 — HUD elements.png"
$chestSinglePath = Join-Path $assetDir "Asset 53 — Dungeon chest.png"
$chestAnimPath   = Join-Path $assetDir "Asset 54 — Dungeon chest animation.png"
$scrapSinglePath = Join-Path $assetDir "Asset 55 — Gold scrap pickup.png"
$scrapAnimPath   = Join-Path $assetDir "Asset 56 — Gold scrap animation.png"
$previewPath     = "C:\Users\Mark\.gemini\antigravity\brain\da735967-cd98-4e4f-b1b0-5a68077f9d00\scratch\new_pickups_preview.png"

$code = @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class PickupAssetBuilder
{
    private static Color Hex(string hex, int a = 255)
    {
        int r = Convert.ToInt32(hex.Substring(0, 2), 16);
        int g = Convert.ToInt32(hex.Substring(2, 2), 16);
        int b = Convert.ToInt32(hex.Substring(4, 2), 16);
        return Color.FromArgb(a, r, g, b);
    }

    private static void SetPx(Bitmap b, int x, int y, Color c)
    {
        if (x < 0 || y < 0 || x >= b.Width || y >= b.Height) return;
        if (c.A == 255) { b.SetPixel(x, y, c); return; }
        if (c.A == 0) return;
        var d = b.GetPixel(x, y);
        float sa = c.A / 255f;
        float da = d.A / 255f;
        float oa = sa + da * (1f - sa);
        if (oa <= 0f) return;
        int rr = (int)Math.Min(255, (c.R * sa + d.R * da * (1f - sa)) / oa);
        int gg = (int)Math.Min(255, (c.G * sa + d.G * da * (1f - sa)) / oa);
        int bb = (int)Math.Min(255, (c.B * sa + d.B * da * (1f - sa)) / oa);
        b.SetPixel(x, y, Color.FromArgb((int)Math.Min(255, oa * 255f), rr, gg, bb));
    }

    private static void AddOutline(Bitmap b, Color outlineColor)
    {
        int w = b.Width, h = b.Height;
        bool[,] solid = new bool[w, h];
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
                solid[x, y] = b.GetPixel(x, y).A >= 220;

        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                if (solid[x, y]) continue;
                bool adj =
                    (x > 0 && solid[x - 1, y]) ||
                    (x + 1 < w && solid[x + 1, y]) ||
                    (y > 0 && solid[x, y - 1]) ||
                    (y + 1 < h && solid[x, y + 1]);
                if (adj) b.SetPixel(x, y, outlineColor);
            }
    }

    private static void DrawSparkle(Bitmap b, int cx, int cy, int arm, Color core, Color glow)
    {
        SetPx(b, cx, cy, core);
        for (int d = 1; d <= arm; d++)
        {
            int a = Math.Max(70, 255 - d * 55);
            Color c = (d == 1) ? core : Color.FromArgb(a, glow.R, glow.G, glow.B);
            SetPx(b, cx - d, cy, c);
            SetPx(b, cx + d, cy, c);
            SetPx(b, cx, cy - d, c);
            SetPx(b, cx, cy + d, c);
        }
        if (arm >= 2)
        {
            Color diag = Color.FromArgb(140, glow.R, glow.G, glow.B);
            SetPx(b, cx - 1, cy - 1, diag);
            SetPx(b, cx + 1, cy - 1, diag);
            SetPx(b, cx - 1, cy + 1, diag);
            SetPx(b, cx + 1, cy + 1, diag);
        }
    }

    private static Bitmap ScaleNearest(Bitmap src, int scale)
    {
        var dst = new Bitmap(src.Width * scale, src.Height * scale, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(dst))
        {
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.Clear(Color.Transparent);
            g.DrawImage(src, new Rectangle(0, 0, dst.Width, dst.Height));
        }
        return dst;
    }

    private static Bitmap DrawChestFrame64(int frame)
    {
        // 64x64 pixel-art gothic dungeon reward chest
        // frame 0: closed | frame 1: unlocking/cracked glow | frame 2: half open rays | frame 3: fully open radiant
        var bmp = new Bitmap(64, 64, PixelFormat.Format32bppArgb);

        Color outline   = Hex("0d090e");
        Color woodDark  = Hex("26150e");
        Color woodMid   = Hex("462819");
        Color woodLit   = Hex("663c24");
        Color woodHi    = Hex("804e30");
        Color ironDark  = Hex("1c1922");
        Color ironMid   = Hex("363140");
        Color ironLit   = Hex("595368");
        Color ironHi    = Hex("847d96");
        Color goldDark  = Hex("704914");
        Color goldMid   = Hex("ba8226");
        Color goldLit   = Hex("ecc04b");
        Color goldHi    = Hex("fff09c");
        Color rubyDark  = Hex("680d1e");
        Color rubyMid   = Hex("c41c36");
        Color rubyLit   = Hex("ff4c64");
        Color rubyHi    = Hex("ffc4cc");
        Color interior  = Hex("170b12");

        int left = 11, right = 52; // 42px wide chest body
        int bodyTop = 34, bodyBot = 55;
        int shakeX = (frame == 1) ? 1 : 0;

        // 0. Soft radial warm glow behind chest on frames 1..3
        if (frame >= 1)
        {
            double maxR = (frame == 1) ? 16.0 : ((frame == 2) ? 25.0 : 28.0);
            int glowCy = (frame == 1) ? 33 : ((frame == 2) ? 27 : 25);
            double peakA = (frame == 1) ? 0.35 : ((frame == 2) ? 0.62 : 0.72);
            for (int y = 4; y < 58; y++)
                for (int x = 4; x < 60; x++)
                {
                    double dist = Math.Sqrt((x - 32.0) * (x - 32.0) + (y - glowCy) * (y - glowCy));
                    if (dist < maxR)
                    {
                        double t = 1.0 - dist / maxR;
                        int a = (int)(t * t * peakA * 255.0);
                        Color gc = (t > 0.55) ? Color.FromArgb(a, 255, 224, 128) : Color.FromArgb(a, 255, 110, 82);
                        SetPx(bmp, x, y, gc);
                    }
                }
        }

        // 1. Open lid back-flap (behind interior) for frames 2 and 3
        if (frame >= 2)
        {
            int lidTop = (frame == 2) ? 15 : 8;
            int lidBot = 33;
            for (int y = lidTop; y <= lidBot; y++)
            {
                int inset = (y < lidTop + 3) ? (lidTop + 3 - y) : 0;
                int x0 = left + 1 + inset;
                int x1 = right - 1 - inset;
                for (int x = x0; x <= x1; x++)
                {
                    bool isRim = (x <= x0 + 2 || x >= x1 - 2 || y <= lidTop + 2);
                    bool isStrap = (x >= 18 && x <= 21) || (x >= 42 && x <= 45);
                    if (isRim)
                    {
                        Color c = (y == lidTop) ? ironHi : ((y <= lidTop + 2) ? ironLit : ironMid);
                        SetPx(bmp, x, y, c);
                    }
                    else if (isStrap)
                    {
                        SetPx(bmp, x, y, (x == 19 || x == 43) ? goldLit : goldDark);
                    }
                    else
                    {
                        // Shaded curved underside of open arched lid catching golden reflection
                        int dy = lidBot - y;
                        Color c = (dy < 6) ? Hex("5a2e1f") : ((dy < 12) ? woodDark : interior);
                        if (frame == 3 && dy < 9 && x > 18 && x < 45) c = Hex("6e3920");
                        SetPx(bmp, x, y, c);
                    }
                }
            }
            // Gold lip highlight at the top of the open lid
            for (int x = left + 4; x <= right - 4; x++)
                SetPx(bmp, x, lidTop + 1, (x % 3 == 0) ? goldHi : goldMid);
        }

        // 2. Chest Base Body (front face with weathered oak planks + iron corner brackets + vertical gold-trimmed straps)
        for (int y = bodyTop; y <= bodyBot; y++)
        {
            for (int x = left; x <= right; x++)
            {
                int px = x + shakeX;
                bool isLeftWall  = (x <= left + 3);
                bool isRightWall = (x >= right - 3);
                bool isBottomRim = (y >= bodyBot - 2);
                bool isTopRim    = (y <= bodyTop + 1);
                bool isStrapL    = (x >= 18 && x <= 21);
                bool isStrapR    = (x >= 42 && x <= 45);

                if (isBottomRim || isLeftWall || isRightWall)
                {
                    Color c = ironMid;
                    if (x == left || x == right || y == bodyBot) c = ironDark;
                    else if (x == left + 1 || y == bodyBot - 2) c = ironLit;
                    // Corner gold trim rivets
                    if ((x == left + 2 || x == right - 2) && (y == bodyTop + 3 || y == bodyBot - 3))
                        c = goldLit;
                    SetPx(bmp, px, y, c);
                }
                else if (isTopRim)
                {
                    SetPx(bmp, px, y, (y == bodyTop) ? ironHi : ironDark);
                }
                else if (isStrapL || isStrapR)
                {
                    bool center = (x == 19 || x == 20 || x == 43 || x == 44);
                    Color c = center ? ironLit : ironDark;
                    if (y == bodyTop + 4 || y == bodyBot - 5) c = goldHi; // Rivets
                    else if (x == 18 || x == 21 || x == 42 || x == 45) c = goldDark;
                    SetPx(bmp, px, y, c);
                }
                else
                {
                    // Horizontal wooden planks with realistic pixel grain & top overhang shadow
                    int relY = y - bodyTop;
                    bool plankSeam = (relY == 7 || relY == 13 || relY == 18);
                    if (plankSeam)
                    {
                        SetPx(bmp, px, y, woodDark);
                    }
                    else
                    {
                        int grain = ((x * 7 + y * 13) ^ (x * 3)) & 7;
                        Color c = woodMid;
                        if (relY <= 3) c = woodDark; // Under-lid cast shadow
                        else if (grain == 0 || relY == 8 || relY == 14) c = woodLit;
                        else if (grain == 1 && relY > 4 && relY < 16) c = woodHi;
                        else if (grain >= 6) c = woodDark;
                        // Subtle edge darkening
                        if (x < left + 6 || x > right - 6) c = woodDark;
                        SetPx(bmp, px, y, c);
                    }
                }
            }
        }

        // 3. Chest Interior Glow / Golden Light Rays for frames 2 and 3
        if (frame >= 2)
        {
            for (int y = bodyTop - 3; y <= bodyTop + 1; y++)
                for (int x = left + 4; x <= right - 4; x++)
                {
                    int dx = Math.Abs(x - 32);
                    Color c = (dx < 8) ? goldHi : ((dx < 13) ? goldLit : ((dx < 16) ? goldMid : Hex("8c4c18")));
                    if (y == bodyTop + 1) c = (dx < 10) ? goldMid : goldDark;
                    SetPx(bmp, x, y, c);
                }

            // Upward light rays bursting out of the open chest
            int rayTop = (frame == 2) ? 10 : 5;
            for (int y = rayTop; y <= bodyTop - 2; y++)
            {
                double hFrac = (double)(bodyTop - 2 - y) / Math.Max(1, bodyTop - 2 - rayTop);
                int spread = (int)(12 + hFrac * (frame == 3 ? 12 : 8));
                for (int x = 32 - spread; x <= 32 + spread; x++)
                {
                    int dx = Math.Abs(x - 32);
                    // Three distinct stylized pixel rays
                    bool inRay = (dx <= 2 + (int)(hFrac * 3)) ||
                                 (Math.Abs(dx - (int)(6 + hFrac * 6)) <= 1);
                    if (!inRay) continue;
                    int a = (int)((1.0 - hFrac * 0.82) * (frame == 3 ? 215 : 185));
                    Color rc = (hFrac < 0.35) ? Color.FromArgb(a, 255, 246, 178) : Color.FromArgb(a, 255, 198, 76);
                    SetPx(bmp, x, y, rc);
                }
            }
        }

        // 4. Closed / Cracked Arched Lid for frames 0 and 1
        if (frame <= 1)
        {
            int lidLift = (frame == 1) ? -2 : 0;
            int lidTop = 19 + lidLift;
            int lidBot = 34 + lidLift;

            // If frame 1 (cracked open), paint glowing golden-crimson seam right underneath the lifted lid!
            if (frame == 1)
            {
                for (int x = left + 2; x <= right - 2; x++)
                {
                    int dx = Math.Abs(x - 32);
                    SetPx(bmp, x, 33, (dx < 10) ? goldHi : goldLit);
                    SetPx(bmp, x, 34, (dx < 12) ? goldLit : rubyLit);
                }
            }

            for (int y = lidTop; y <= lidBot; y++)
            {
                int dy = y - lidTop;
                int archInset = (dy == 0) ? 4 : ((dy == 1) ? 2 : ((dy == 2) ? 1 : 0));
                int x0 = left + archInset;
                int x1 = right - archInset;
                for (int x = x0; x <= x1; x++)
                {
                    int px = x + shakeX;
                    bool isSideIron = (x <= x0 + 2 || x >= x1 - 2);
                    bool isTopIron  = (dy <= 1);
                    bool isBotIron  = (y >= lidBot - 1);
                    bool isStrapL   = (x >= 18 && x <= 21);
                    bool isStrapR   = (x >= 42 && x <= 45);

                    if (isTopIron || isBotIron || isSideIron)
                    {
                        Color c = ironMid;
                        if (dy == 0) c = ironHi;
                        else if (dy == 1) c = ironLit;
                        else if (y == lidBot) c = ironDark;
                        else if (x == x0 || x == x1) c = ironDark;
                        else if (x == x0 + 1 || x == x1 - 1) c = ironLit;
                        if (dy == 2 && (x == x0 + 2 || x == x1 - 2)) c = goldLit;
                        SetPx(bmp, px, y, c);
                    }
                    else if (isStrapL || isStrapR)
                    {
                        bool isEdge = (x == 18 || x == 21 || x == 42 || x == 45);
                        Color c = isEdge ? goldMid : ((dy < 5) ? ironHi : ironLit);
                        if (dy == 4 || dy == 10) c = goldHi; // Rivets
                        SetPx(bmp, px, y, c);
                    }
                    else
                    {
                        // Curved wooden top planks (brighter near crest, darker toward seam)
                        bool seam = (dy == 5 || dy == 10);
                        if (seam) SetPx(bmp, px, y, woodDark);
                        else
                        {
                            int grain = ((x * 5 + y * 11) ^ (y * 3)) & 7;
                            Color c = (dy < 5) ? woodHi : ((dy < 10) ? woodLit : woodMid);
                            if (grain == 0 && dy < 9) c = Hex("945c38");
                            else if (grain >= 6) c = woodDark;
                            SetPx(bmp, px, y, c);
                        }
                    }
                }
            }
        }

        // 5. Iconic Gothic Center Lock Plate + Glowing Crimson Ruby Diamond Clasp!
        int claspCx = 32 + shakeX;
        int claspCy = (frame <= 1) ? (35 + ((frame == 1) ? -1 : 0)) : 37;
        // Gold & iron diamond lock housing
        for (int dy = -5; dy <= 5; dy++)
            for (int dx = -5; dx <= 5; dx++)
            {
                int md = Math.Abs(dx) + Math.Abs(dy);
                if (md > 6) continue;
                Color c;
                if (md == 6) c = outline;
                else if (md == 5) c = (dy < 0) ? goldHi : goldDark;
                else if (md == 4) c = (dy < 0) ? goldLit : goldMid;
                else if (md == 3) c = ironDark;
                else
                {
                    // Inner crimson ruby gem (glows brighter on frames 1..3!)
                    bool bright = (frame >= 1);
                    if (dx <= 0 && dy <= 0 && md <= 1) c = rubyHi;
                    else if (dy <= 0) c = bright ? Hex("ff667c") : rubyLit;
                    else c = bright ? rubyLit : rubyMid;
                    if (md == 2 && dy > 0) c = rubyDark;
                }
                SetPx(bmp, claspCx + dx, claspCy + dy, c);
            }

        // 6. Crisp black pixel-art outer outline around the solid chest silhouette
        AddOutline(bmp, outline);

        // 7. Crisp pixel-art sparkles on top (after outline so sparkles stay bright and clean!)
        if (frame == 0)
        {
            DrawSparkle(bmp, 31, 34, 1, rubyHi, rubyLit);
        }
        else if (frame == 1)
        {
            DrawSparkle(bmp, 15, 31, 2, goldHi, goldLit);
            DrawSparkle(bmp, 49, 29, 2, goldHi, goldLit);
            DrawSparkle(bmp, 32, 23, 1, goldHi, goldLit);
        }
        else if (frame == 2)
        {
            DrawSparkle(bmp, 22, 13, 3, goldHi, goldLit);
            DrawSparkle(bmp, 43, 15, 2, goldHi, goldLit);
            DrawSparkle(bmp, 32, 9,  2, Hex("ffffff"), goldHi);
            DrawSparkle(bmp, 14, 24, 1, goldHi, rubyLit);
            DrawSparkle(bmp, 51, 25, 1, goldHi, rubyLit);
        }
        else if (frame == 3)
        {
            DrawSparkle(bmp, 18, 12, 3, Hex("ffffff"), goldHi);
            DrawSparkle(bmp, 46, 11, 3, Hex("ffffff"), goldHi);
            DrawSparkle(bmp, 32, 6,  3, Hex("ffffff"), goldLit);
            DrawSparkle(bmp, 11, 22, 2, goldHi, goldLit);
            DrawSparkle(bmp, 53, 21, 2, goldHi, goldLit);
            DrawSparkle(bmp, 26, 20, 1, rubyHi, rubyLit);
            DrawSparkle(bmp, 39, 19, 1, rubyHi, rubyLit);
        }

        return bmp;
    }

    private static Bitmap ExtractGoldCoin48(string hudElementsPath)
    {
        // Extract the official pixel-art gold skull coin from Asset 43 (center 1031,188, radius ~43)
        // and clean it onto a 48x48 pixel-art canvas with crisp gothic dark outline
        var coin48 = new Bitmap(48, 48, PixelFormat.Format32bppArgb);
        using (var src = new Bitmap(hudElementsPath))
        {
            int cx = 1031, cy = 188;
            double srcR = 42.5;
            double dstR = 14.5; // Centered at (24, 24) leaving generous space for sparkle halo
            for (int y = 0; y < 48; y++)
            {
                for (int x = 0; x < 48; x++)
                {
                    double dx = x - 23.5;
                    double dy = y - 23.5;
                    double dist = Math.Sqrt(dx * dx + dy * dy);
                    if (dist > dstR) continue;
                    int sx = (int)Math.Round(cx + dx * (srcR / dstR));
                    int sy = (int)Math.Round(cy + dy * (srcR / dstR));
                    if (sx < 0 || sy < 0 || sx >= src.Width || sy >= src.Height) continue;
                    Color c = src.GetPixel(sx, sy);
                    // Boost golden vibrancy slightly so it pops on dark dungeon floors
                    int rr = Math.Min(255, (int)(c.R * 1.08));
                    int gg = Math.Min(255, (int)(c.G * 1.05));
                    int bb = Math.Max(0, (int)(c.B * 0.92));
                    // Darken outermost 1px bevel for crisp gothic coin rim
                    if (dist > dstR - 1.1)
                    {
                        rr = (int)(rr * 0.62);
                        gg = (int)(gg * 0.56);
                        bb = (int)(bb * 0.45);
                    }
                    coin48.SetPixel(x, y, Color.FromArgb(255, rr, gg, bb));
                }
            }
        }
        AddOutline(coin48, Hex("0d090e"));
        return coin48;
    }

    private static Bitmap DrawScrapFrame48(Bitmap baseCoin, int frame)
    {
        // 6-frame gleaming gold scrap pickup animation with diagonal specular sheen & twinkling golden sparkles
        var bmp = new Bitmap(48, 48, PixelFormat.Format32bppArgb);
        int[] bobY = { 0, -1, -2, -2, -1, 0 };
        double[] glowStrength = { 0.18, 0.34, 0.55, 0.68, 0.40, 0.20 };
        int dyOff = bobY[frame];

        // 1. Soft warm golden aura behind coin (matching Asset 35's glow style!)
        double maxR = 20.5;
        for (int y = 2; y < 46; y++)
            for (int x = 2; x < 46; x++)
            {
                double dist = Math.Sqrt((x - 23.5) * (x - 23.5) + (y - (23.5 + dyOff)) * (y - (23.5 + dyOff)));
                if (dist < maxR && dist > 11.0)
                {
                    double t = 1.0 - (dist - 11.0) / (maxR - 11.0);
                    int a = (int)(t * t * glowStrength[frame] * 255.0);
                    SetPx(bmp, x, y, Color.FromArgb(a, 255, 204, 74));
                }
            }

        // 2. Blit coin with diagonal metallic glint sweep across frames 1..4
        double shinePos = -20.0 + frame * 11.0; // Sweeps diagonally across coin face
        for (int y = 0; y < 48; y++)
        {
            int ty = y + dyOff;
            if (ty < 0 || ty >= 48) continue;
            for (int x = 0; x < 48; x++)
            {
                Color c = baseCoin.GetPixel(x, y);
                if (c.A == 0) continue;
                int rr = c.R, gg = c.G, bb = c.B;
                // Only apply specular glint to gold pixels (not dark outline)
                if (frame >= 1 && frame <= 4 && (rr + gg) > 150)
                {
                    double diag = (x - 23.5) + (y - 23.5) * 0.75;
                    double dShine = Math.Abs(diag - shinePos);
                    if (dShine < 3.2)
                    {
                        double boost = (1.0 - dShine / 3.2) * (frame == 3 ? 0.85 : 0.65);
                        rr = Math.Min(255, (int)(rr + (255 - rr) * boost));
                        gg = Math.Min(255, (int)(gg + (252 - gg) * boost));
                        bb = Math.Min(255, (int)(bb + (210 - bb) * boost));
                    }
                }
                bmp.SetPixel(x, ty, Color.FromArgb(c.A, rr, gg, bb));
            }
        }

        // 3. Pixel-art golden star sparkles matching Asset 35
        Color wht = Hex("ffffff");
        Color gHi = Hex("fff09e");
        Color gMd = Hex("ffc94d");
        if (frame == 1)
        {
            DrawSparkle(bmp, 11, 13 + dyOff, 1, gHi, gMd);
            DrawSparkle(bmp, 37, 32 + dyOff, 1, gHi, gMd);
        }
        else if (frame == 2)
        {
            DrawSparkle(bmp, 9,  16 + dyOff, 2, wht, gHi);
            DrawSparkle(bmp, 38, 13 + dyOff, 2, gHi, gMd);
            DrawSparkle(bmp, 36, 35 + dyOff, 1, gHi, gMd);
        }
        else if (frame == 3)
        {
            DrawSparkle(bmp, 8,  14 + dyOff, 3, wht, gHi);
            DrawSparkle(bmp, 39, 12 + dyOff, 2, wht, gHi);
            DrawSparkle(bmp, 38, 34 + dyOff, 3, wht, gMd);
            DrawSparkle(bmp, 11, 35 + dyOff, 2, gHi, gMd);
            DrawSparkle(bmp, 24, 6  + dyOff, 1, wht, gHi);
        }
        else if (frame == 4)
        {
            DrawSparkle(bmp, 10, 14 + dyOff, 2, gHi, gMd);
            DrawSparkle(bmp, 37, 33 + dyOff, 2, gHi, gMd);
            DrawSparkle(bmp, 38, 15 + dyOff, 1, gHi, gMd);
        }
        else if (frame == 5)
        {
            DrawSparkle(bmp, 13, 34 + dyOff, 1, gHi, gMd);
        }

        return bmp;
    }

    public static void BuildAll(
        string hudElementsPath,
        string chestSinglePath,
        string chestAnimPath,
        string scrapSinglePath,
        string scrapAnimPath,
        string previewPath)
    {
        // Build 4-frame chest strip (each frame 256x256, strip 1024x256)
        Bitmap[] chestFrames = new Bitmap[4];
        for (int f = 0; f < 4; f++)
        {
            using (var f64 = DrawChestFrame64(f))
                chestFrames[f] = ScaleNearest(f64, 4);
        }

        chestFrames[0].Save(chestSinglePath, ImageFormat.Png);
        using (var chestStrip = new Bitmap(256 * 4, 256, PixelFormat.Format32bppArgb))
        {
            using (var g = Graphics.FromImage(chestStrip))
            {
                g.Clear(Color.Transparent);
                for (int f = 0; f < 4; f++)
                    g.DrawImage(chestFrames[f], f * 256, 0);
            }
            chestStrip.Save(chestAnimPath, ImageFormat.Png);
        }

        // Build 6-frame gold scrap strip (each frame 192x192, strip 1152x192)
        Bitmap[] scrapFrames = new Bitmap[6];
        using (var baseCoin = ExtractGoldCoin48(hudElementsPath))
        {
            for (int f = 0; f < 6; f++)
            {
                using (var f48 = DrawScrapFrame48(baseCoin, f))
                    scrapFrames[f] = ScaleNearest(f48, 4);
            }
        }

        scrapFrames[0].Save(scrapSinglePath, ImageFormat.Png);
        using (var scrapStrip = new Bitmap(192 * 6, 192, PixelFormat.Format32bppArgb))
        {
            using (var g = Graphics.FromImage(scrapStrip))
            {
                g.Clear(Color.Transparent);
                for (int f = 0; f < 6; f++)
                    g.DrawImage(scrapFrames[f], f * 192, 0);
            }
            scrapStrip.Save(scrapAnimPath, ImageFormat.Png);
        }

        // Build dark dungeon checkerboard preview so we can visually inspect every frame!
        int pw = 1152, ph = 256 + 192 + 24;
        using (var prev = new Bitmap(pw, ph, PixelFormat.Format32bppArgb))
        {
            for (int y = 0; y < ph; y++)
                for (int x = 0; x < pw; x++)
                {
                    bool chk = (((x / 16) + (y / 16)) % 2) == 0;
                    prev.SetPixel(x, y, chk ? Color.FromArgb(255, 28, 26, 34) : Color.FromArgb(255, 36, 33, 42));
                }
            using (var g = Graphics.FromImage(prev))
            {
                for (int f = 0; f < 4; f++) g.DrawImage(chestFrames[f], f * 256, 0);
                for (int f = 0; f < 6; f++) g.DrawImage(scrapFrames[f], f * 192, 256 + 24);
            }
            System.IO.Directory.CreateDirectory(System.IO.Path.GetDirectoryName(previewPath));
            prev.Save(previewPath, ImageFormat.Png);
        }

        for (int f = 0; f < 4; f++) chestFrames[f].Dispose();
        for (int f = 0; f < 6; f++) scrapFrames[f].Dispose();
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[PickupAssetBuilder]::BuildAll($hudElementsPath, $chestSinglePath, $chestAnimPath, $scrapSinglePath, $scrapAnimPath, $previewPath)
Write-Output "Generated Chest & Gold Scrap assets in $assetDir"
