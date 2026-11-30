$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sourcePath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\SKILL ASSETS\SKILLS.jpg"
$outputPath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\SKILL ASSETS\Skill Animations.png"
$previewPath = "C:\Users\Mark\.gemini\antigravity\brain\da735967-cd98-4e4f-b1b0-5a68077f9d00\scratch\skill_sheet_dark_preview.png"

$code = @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class SkillExtractor
{
    private const int CellW = 320;
    private const int CellH = 360;
    private const int AnchorX = 160;
    private const int FootY = 348;

    public static void Extract(string sourcePath, string outputPath, string previewPath)
    {
        using (var source = new Bitmap(sourcePath))
        {
            int sw = source.Width, sh = source.Height;
            var srcData = source.LockBits(new Rectangle(0, 0, sw, sh), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            byte[] src = new byte[Math.Abs(srcData.Stride) * sh];
            Marshal.Copy(srcData.Scan0, src, 0, src.Length);
            int srcStride = srcData.Stride;
            source.UnlockBits(srcData);

            // Ground baselines (2px above dark horizontal divider lines in SKILLS.jpg)
            int[] yGrounds = { 357, 755, 1149, 1553, 1934, 2340 };
            int[] yTops    = {  88, 408,  880, 1272, 1672, 2036 };

            // Exact per-frame X boundaries measured from zero-density valleys and 2D overlap masks
            int[][] splits = new int[][] {
                // Row 0: Quick Draw & Fire (F5 muzzle flash extends to ~1185 in y<=210; F6 cloak starts at 1144 in y>210)
                new int[] { 20, 235, 452, 697, 922, 1143, 1358, 1571, 1775 },
                // Row 1: Volley (F4 top bolts extend to x=946 in y<500; F6 bolts extend to 1370)
                new int[] { 20, 263, 492, 688, 894, 1125, 1370, 1576, 1775 },
                // Row 2: Shadow Shot (F3 crossbow tip to 696 in y<1005; F4 cloak starts at 684 in y>=1005; F5 orb ends 1142 in y<1038; F6 starts 1126 in y>=1038)
                new int[] { 20, 254, 480, 683, 936, 1143, 1352, 1580, 1775 },
                // Row 3: Quick Slash (F4 arc ends 922 in y<1455; F5 cloak starts 918 in y>=1455)
                new int[] { 20, 226, 441, 670, 922, 1149, 1352, 1580, 1775 },
                // Row 4: Spinning Blade (F4 arc ends 903; F5 cloak starts 904)
                new int[] { 20, 245, 451, 662, 903, 1156, 1367, 1575, 1775 },
                // Row 5: Ground Impact (F5 crater ends 1127; F6 starts 1128)
                new int[] { 20, 236, 457, 657, 866, 1127, 1382, 1573, 1775 },
            };

            // Purposeful subtle animation offsets (lunge on impact, slight recoil on follow-through)
            int[][] intentionalDx = new int[][] {
                new int[] { 0,  0,  2,  4,  8, -4,  0, 0 }, // Quick Draw
                new int[] { 0,  0,  0, -2,  0, -2,  0, 0 }, // Volley
                new int[] { 0,  0,  2, 10,  4, -6, -2, 0 }, // Shadow Shot
                new int[] { 0, -4,  4, 14, 10,  4,  0, 0 }, // Quick Slash
                new int[] { 0,  0,  2,  4,  4,  2,  0, 0 }, // Spinning Blade
                new int[] { 0,  0,  4,  6,  8,  4,  0, 0 }, // Ground Impact
            };

            using (var output = new Bitmap(CellW * 8, CellH * 6, PixelFormat.Format32bppArgb))
            using (var preview = new Bitmap(CellW * 8, CellH * 6, PixelFormat.Format32bppArgb))
            {
                var outData = output.LockBits(new Rectangle(0, 0, output.Width, output.Height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
                byte[] outBytes = new byte[Math.Abs(outData.Stride) * output.Height];
                int outStride = outData.Stride;

                var prevData = preview.LockBits(new Rectangle(0, 0, preview.Width, preview.Height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
                byte[] prevBytes = new byte[Math.Abs(prevData.Stride) * preview.Height];
                int prevStride = prevData.Stride;

                // Fill preview with dark dungeon checkerboard + crosshairs so halos/alignment are unmistakable
                for (int py = 0; py < preview.Height; py++)
                {
                    for (int px = 0; px < preview.Width; px++)
                    {
                        int pi = py * prevStride + px * 4;
                        bool checker = (((px / 16) + (py / 16)) % 2) == 0;
                        byte bg = checker ? (byte)28 : (byte)36;
                        int cx = px % CellW;
                        int cy = py % CellH;
                        if (cx == AnchorX || cy == FootY)
                        {
                            prevBytes[pi] = 60; prevBytes[pi + 1] = 110; prevBytes[pi + 2] = 60; prevBytes[pi + 3] = 255;
                        }
                        else if (cx == 0 || cy == 0)
                        {
                            prevBytes[pi] = 70; prevBytes[pi + 1] = 45; prevBytes[pi + 2] = 55; prevBytes[pi + 3] = 255;
                        }
                        else
                        {
                            prevBytes[pi] = bg; prevBytes[pi + 1] = bg; prevBytes[pi + 2] = (byte)(bg + 4); prevBytes[pi + 3] = 255;
                        }
                    }
                }

                // Store cleaned Row 2 F4 buffer so we can composite it cleanly into Row 2 F5!
                byte[] shadowShotF4 = null;

                for (int r = 0; r < 6; r++)
                {
                    int yTop = yTops[r];
                    int yGround = yGrounds[r];

                    for (int c = 0; c < 8; c++)
                    {
                        int x0 = splits[r][c];
                        int x1 = splits[r][c + 1];
                        int bx0 = x0, bx1 = x1;

                        // Extend crop box for special 2D non-overlapping extensions
                        Func<int, int, bool> exclude = null;
                        if (r == 0 && c == 4) // Quick Draw F5: include muzzle flash extending up to x=1192 for y<=202
                        {
                            x1 = 1192;
                            bx1 = 1090;
                            exclude = (x, y) => x > 1138 && y > 202;
                        }
                        else if (r == 0 && c == 5) // Quick Draw F6: exclude F5 muzzle flash at top-left
                        {
                            exclude = (x, y) => x < 1194 && y <= 202;
                        }
                        else if (r == 1 && c <= 2) // Volley F1..F3: exclude Row 1 title text at top-left
                        {
                            exclude = (x, y) => x < 815 && y < 480;
                        }
                        else if (r == 1 && c == 3) // Volley F4: include top-right flying bolts up to x=948 for y<500
                        {
                            x1 = 948;
                            bx1 = 890;
                            exclude = (x, y) => (x < 815 && y < 476) || (x > 894 && y >= 500);
                        }
                        else if (r == 1 && c == 4) // Volley F5: exclude F4's top-left flying bolts
                        {
                            exclude = (x, y) => x < 952 && y < 520;
                        }
                        else if (r == 2 && c == 2) // Shadow Shot F3: include crossbow tip to x=698 for y<1008
                        {
                            x1 = 698;
                            bx1 = 665;
                            exclude = (x, y) => x > 682 && y >= 1008;
                        }
                        else if (r == 2 && c == 3) // Shadow Shot F4: exclude F3 crossbow tip at top-left
                        {
                            exclude = (x, y) => x < 700 && y < 1008;
                        }
                        else if (r == 2 && c == 4) // Shadow Shot F5 (floating shadow orb only in source)
                        {
                            exclude = (x, y) => y >= 1042;
                        }
                        else if (r == 2 && c == 5) // Shadow Shot F6: include cloak starting at x=1124 for y>=1040, exclude orb above
                        {
                            x0 = 1124;
                            exclude = (x, y) => x < 1145 && y < 1040;
                        }
                        else if (r == 3 && c == 3) // Quick Slash F4: include slash arc cleanly, exclude F5 cloak at bottom-right
                        {
                            x1 = 928;
                            bx1 = 840; // Character body is left of slash arc
                            exclude = (x, y) => x >= 917 && y >= 1455;
                        }
                        else if (r == 3 && c == 4) // Quick Slash F5: include cloak from x=917 for y>=1455
                        {
                            x0 = 916;
                            exclude = (x, y) => x <= 924 && y < 1455;
                        }
                        else if (r == 4 && c == 4) // Spinning Blade F5: keep body center on character, not right slash arc
                        {
                            bx1 = 1045;
                        }

                        // Extract into temporary tight buffer
                        int rw = x1 - x0 + 1;
                        int rh = yGround - yTop + 1;
                        byte[] raw = new byte[rw * rh * 4];
                        for (int i = 0; i < raw.Length; i += 4)
                        {
                            raw[i] = 255; raw[i + 1] = 255; raw[i + 2] = 255; raw[i + 3] = 255;
                        }

                        for (int y = yTop; y <= yGround; y++)
                        {
                            for (int x = x0; x <= x1; x++)
                            {
                                if (exclude != null && exclude(x, y)) continue;
                                int sIdx = y * srcStride + x * 4;
                                int dIdx = ((y - yTop) * rw + (x - x0)) * 4;
                                raw[dIdx] = src[sIdx];
                                raw[dIdx + 1] = src[sIdx + 1];
                                raw[dIdx + 2] = src[sIdx + 2];
                                raw[dIdx + 3] = 255;
                            }
                        }

                        bool preserveBrightArcs = (r == 3 && (c == 3 || c == 4)) || (r == 4 && (c == 3 || c == 4));
                        RemoveWhiteBackground(raw, rw, rh, preserveBrightArcs);
                        if (r == 4 && c == 2)
                        {
                            // True alpha-unpremultiply for Row 4 F3 horizontal spin motion blur (removes white JPEG blur fringe)
                            DemattMotionBlur(raw, rw, rh);
                        }
                        if (r == 2 && (c == 0 || c == 6))
                        {
                            // Soften bright JPEG halos on shadow smoke edges
                            SoftenSmokeFringe(raw, rw, rh);
                        }

                        // Measure character dark-body center X (weighted by dark armor/hood/leg pixels)
                        double bodySumX = 0, bodyWeight = 0;
                        int minOpaqueX = rw, maxOpaqueX = -1, minOpaqueY = rh, maxOpaqueY = -1;
                        for (int y = 0; y < rh; y++)
                        {
                            for (int x = 0; x < rw; x++)
                            {
                                int idx = (y * rw + x) * 4;
                                if (raw[idx + 3] < 30) continue;
                                if (x < minOpaqueX) minOpaqueX = x;
                                if (x > maxOpaqueX) maxOpaqueX = x;
                                if (y < minOpaqueY) minOpaqueY = y;
                                if (y > maxOpaqueY) maxOpaqueY = y;

                                int absX = x0 + x;
                                if (absX < bx0 || absX > bx1) continue;
                                int b = raw[idx], g = raw[idx + 1], rr = raw[idx + 2];
                                int lum = (rr + g + b) / 3;
                                // Dark character pixels (hood/armor/cloak/boots) anchor the character robustly
                                if (lum < 115)
                                {
                                    // Slightly favor torso/legs (lower 70% of character) over raised arms/swords
                                    double wgt = (y > rh * 0.28) ? 1.5 : 0.7;
                                    bodySumX += x * wgt;
                                    bodyWeight += wgt;
                                }
                            }
                        }

                        double bodyCx = bodyWeight > 50 ? (bodySumX / bodyWeight) : (minOpaqueX + maxOpaqueX) * 0.5;
                        int targetCx = AnchorX + intentionalDx[r][c];
                        int shiftX = (int)Math.Round(targetCx - bodyCx);
                        int shiftY = FootY - (rh - 1);

                        // Clamp shiftX only if sprite would actually go outside CellW
                        if (minOpaqueX + shiftX < 2) shiftX = 2 - minOpaqueX;
                        if (maxOpaqueX + shiftX > CellW - 3) shiftX = (CellW - 3) - maxOpaqueX;
                        if (minOpaqueY + shiftY < 2) shiftY = 2 - minOpaqueY;

                        byte[] cell = new byte[CellW * CellH * 4];

                        if (r == 2 && c == 4 && shadowShotF4 != null)
                        {
                            // SPECIAL FIX for Shadow Shot F5:
                            // Composite F4's firing character (recoiled back 24px) + F5's shadow projectile launching cleanly from their hand!
                            BlitOnto(cell, shadowShotF4, CellW, CellH, -24, 0);
                            int orbSrcMinX = minOpaqueX;
                            int orbDx = (AnchorX + 36) - orbSrcMinX;
                            int orbDy = (FootY - 150) - ((minOpaqueY + maxOpaqueY) / 2);
                            if (maxOpaqueX + orbDx > CellW - 2) orbDx = (CellW - 2) - maxOpaqueX;
                            BlitOnto(cell, raw, rw, rh, orbDx, orbDy);
                        }
                        else
                        {
                            BlitOnto(cell, raw, rw, rh, shiftX, shiftY);
                        }

                        if (r == 2 && c == 3)
                        {
                            shadowShotF4 = (byte[])cell.Clone();
                        }

                        CopyToSheet(cell, CellW, CellH, outBytes, outStride, c * CellW, r * CellH, false);
                        CopyToSheet(cell, CellW, CellH, prevBytes, prevStride, c * CellW, r * CellH, true);
                    }
                }

                Marshal.Copy(outBytes, 0, outData.Scan0, outBytes.Length);
                output.UnlockBits(outData);
                using (var fs = new System.IO.FileStream(outputPath, System.IO.FileMode.Create, System.IO.FileAccess.Write))
                    output.Save(fs, ImageFormat.Png);

                Marshal.Copy(prevBytes, 0, prevData.Scan0, prevBytes.Length);
                preview.UnlockBits(prevData);
                if (!string.IsNullOrEmpty(previewPath))
                {
                    System.IO.Directory.CreateDirectory(System.IO.Path.GetDirectoryName(previewPath));
                    using (var fs = new System.IO.FileStream(previewPath, System.IO.FileMode.Create, System.IO.FileAccess.Write))
                        preview.Save(fs, ImageFormat.Png);
                }
            }
        }
    }

    private static bool IsNearWhite(byte b, byte g, byte r)
    {
        int max = Math.Max(r, Math.Max(g, b));
        int min = Math.Min(r, Math.Min(g, b));
        return min >= 232 && (max - min) <= 18;
    }

    private static void RemoveWhiteBackground(byte[] buf, int w, int h, bool preserveBrightArcs)
    {
        int total = w * h;
        bool[] visited = new bool[total];
        int[] queue = new int[total];
        List<int> comp = new List<int>(4096);

        for (int start = 0; start < total; start++)
        {
            if (visited[start]) continue;
            int idx0 = start * 4;
            if (!IsNearWhite(buf[idx0], buf[idx0 + 1], buf[idx0 + 2])) continue;

            comp.Clear();
            int head = 0, tail = 0;
            queue[tail++] = start;
            visited[start] = true;
            bool touchesBorder = false;
            int pureWhiteCount = 0;
            long borderLumSum = 0;
            int borderPixCount = 0;

            while (head < tail)
            {
                int p = queue[head++];
                comp.Add(p);
                int x = p % w;
                int y = p / w;
                if (x == 0 || y == 0 || x == w - 1 || y == h - 1) touchesBorder = true;

                int pi = p * 4;
                if (buf[pi] >= 246 && buf[pi + 1] >= 246 && buf[pi + 2] >= 246) pureWhiteCount++;

                int[] neighbors = new int[4];
                int nCount = 0;
                if (x > 0) neighbors[nCount++] = p - 1;
                if (x + 1 < w) neighbors[nCount++] = p + 1;
                if (y > 0) neighbors[nCount++] = p - w;
                if (y + 1 < h) neighbors[nCount++] = p + w;

                for (int k = 0; k < nCount; k++)
                {
                    int np = neighbors[k];
                    int ni = np * 4;
                    if (IsNearWhite(buf[ni], buf[ni + 1], buf[ni + 2]))
                    {
                        if (!visited[np])
                        {
                            visited[np] = true;
                            queue[tail++] = np;
                        }
                    }
                    else
                    {
                        borderLumSum += (buf[ni] + buf[ni + 1] + buf[ni + 2]) / 3;
                        borderPixCount++;
                    }
                }
            }

            double avgBorderLum = borderPixCount > 0 ? (double)borderLumSum / borderPixCount : 255.0;
            double pureRatio = comp.Count > 0 ? (double)pureWhiteCount / comp.Count : 0.0;

            // Remove exterior white OR enclosed pure-white holes surrounded by darker sprite pixels
            // (On slash-arc frames, require darker border or larger pure-white pocket so silver arcs stay solid!)
            bool isEnclosedBg =
                comp.Count >= 22
                && pureWhiteCount >= 12
                && pureRatio >= 0.45
                && (preserveBrightArcs ? (avgBorderLum < 155.0 || (comp.Count >= 140 && pureRatio >= 0.72 && avgBorderLum < 185.0)) : (avgBorderLum < 195.0));

            if (touchesBorder || isEnclosedBg)
            {
                for (int i = 0; i < comp.Count; i++)
                {
                    buf[comp[i] * 4 + 3] = 0;
                }
            }
        }

        // Remove tiny stray isolated 1-4px JPEG dust speckles left floating alone
        bool[] vis2 = new bool[total];
        for (int start = 0; start < total; start++)
        {
            if (vis2[start] || buf[start * 4 + 3] == 0) continue;
            comp.Clear();
            int head = 0, tail = 0;
            queue[tail++] = start;
            vis2[start] = true;
            while (head < tail)
            {
                int p = queue[head++];
                comp.Add(p);
                int x = p % w, y = p / w;
                if (x > 0 && !vis2[p - 1] && buf[(p - 1) * 4 + 3] > 0) { vis2[p - 1] = true; queue[tail++] = p - 1; }
                if (x + 1 < w && !vis2[p + 1] && buf[(p + 1) * 4 + 3] > 0) { vis2[p + 1] = true; queue[tail++] = p + 1; }
                if (y > 0 && !vis2[p - w] && buf[(p - w) * 4 + 3] > 0) { vis2[p - w] = true; queue[tail++] = p - w; }
                if (y + 1 < h && !vis2[p + w] && buf[(p + w) * 4 + 3] > 0) { vis2[p + w] = true; queue[tail++] = p + w; }
            }
            if (comp.Count <= 4)
            {
                for (int i = 0; i < comp.Count; i++) buf[comp[i] * 4 + 3] = 0;
            }
        }

        // Two-pass gentle anti-alias halo defringing on neutral bright JPEG fringe pixels
        for (int pass = 0; pass < 2; pass++)
        {
            List<int> toFade = new List<int>();
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    int p = y * w + x;
                    int pi = p * 4;
                    if (buf[pi + 3] == 0) continue;
                    bool adjTransparent =
                        buf[(p - 1) * 4 + 3] == 0 ||
                        buf[(p + 1) * 4 + 3] == 0 ||
                        buf[(p - w) * 4 + 3] == 0 ||
                        buf[(p + w) * 4 + 3] == 0;
                    if (!adjTransparent) continue;
                    byte b = buf[pi], g = buf[pi + 1], r = buf[pi + 2];
                    int max = Math.Max(r, Math.Max(g, b));
                    int min = Math.Min(r, Math.Min(g, b));
                    int lum = (r + g + b) / 3;
                    int minThresh = preserveBrightArcs ? 212 : 192;
                    if (min >= minThresh && (max - min) <= 22 && lum >= minThresh)
                    {
                        toFade.Add(p);
                    }
                }
            }
            for (int i = 0; i < toFade.Count; i++)
            {
                int pi = toFade[i] * 4;
                int lum = (buf[pi] + buf[pi + 1] + buf[pi + 2]) / 3;
                if (lum >= 224)
                    buf[pi + 3] = 0;
                else
                    buf[pi + 3] = (byte)Math.Max(0, Math.Min(255, (236 - lum) * 5));
            }
        }
    }

    private static void DemattMotionBlur(byte[] buf, int w, int h)
    {
        // Motion blur in Row 4 F3 was blended over pure white (255,255,255).
        // Recover true alpha and un-matte RGB from white so it composites seamlessly onto dark dungeon floors!
        for (int i = 0; i < w * h * 4; i += 4)
        {
            if (buf[i + 3] == 0) continue;
            int b = buf[i], g = buf[i + 1], r = buf[i + 2];
            int lum = (r + g + b) / 3;
            int sat = Math.Max(r, Math.Max(g, b)) - Math.Min(r, Math.Min(g, b));
            if (lum > 115 && sat < 35)
            {
                // Estimate coverage alpha from brightness against white background
                double a = Math.Max(0.0, Math.Min(1.0, (238.0 - lum) / 135.0));
                if (a < 0.06)
                {
                    buf[i + 3] = 0;
                    continue;
                }
                // Un-premultiply color from white background
                double ur = Math.Max(18.0, Math.Min(140.0, (r - 255.0 * (1.0 - a)) / a));
                double ug = Math.Max(14.0, Math.Min(130.0, (g - 255.0 * (1.0 - a)) / a));
                double ub = Math.Max(20.0, Math.Min(140.0, (b - 255.0 * (1.0 - a)) / a));
                buf[i] = (byte)ub;
                buf[i + 1] = (byte)ug;
                buf[i + 2] = (byte)ur;
                buf[i + 3] = (byte)(a * 255.0);
            }
        }
    }

    private static void SoftenSmokeFringe(byte[] buf, int w, int h)
    {
        for (int i = 0; i < w * h * 4; i += 4)
        {
            if (buf[i + 3] == 0) continue;
            int b = buf[i], g = buf[i + 1], r = buf[i + 2];
            int lum = (r + g + b) / 3;
            int sat = Math.Max(r, Math.Max(g, b)) - Math.Min(r, Math.Min(g, b));
            if (lum > 165 && sat < 24)
            {
                double a = Math.Max(0.0, Math.Min(1.0, (232.0 - lum) / 75.0));
                buf[i] = (byte)(b * 0.55);
                buf[i + 1] = (byte)(g * 0.55);
                buf[i + 2] = (byte)(r * 0.55);
                buf[i + 3] = (byte)(buf[i + 3] * a);
            }
        }
    }

    private static void BlitOnto(byte[] dst, byte[] src, int sw, int sh, int dx, int dy)
    {
        for (int y = 0; y < sh; y++)
        {
            int ty = y + dy;
            if (ty < 0 || ty >= CellH) continue;
            for (int x = 0; x < sw; x++)
            {
                int tx = x + dx;
                if (tx < 0 || tx >= CellW) continue;
                int si = (y * sw + x) * 4;
                byte sa = src[si + 3];
                if (sa == 0) continue;
                int di = (ty * CellW + tx) * 4;
                if (sa == 255 || dst[di + 3] == 0)
                {
                    dst[di] = src[si]; dst[di + 1] = src[si + 1]; dst[di + 2] = src[si + 2]; dst[di + 3] = sa;
                }
                else
                {
                    float a = sa / 255f;
                    float da = dst[di + 3] / 255f;
                    float outA = a + da * (1f - a);
                    if (outA > 0f)
                    {
                        dst[di]     = (byte)Math.Min(255, (src[si] * a + dst[di] * da * (1f - a)) / outA);
                        dst[di + 1] = (byte)Math.Min(255, (src[si + 1] * a + dst[di + 1] * da * (1f - a)) / outA);
                        dst[di + 2] = (byte)Math.Min(255, (src[si + 2] * a + dst[di + 2] * da * (1f - a)) / outA);
                        dst[di + 3] = (byte)Math.Min(255, outA * 255f);
                    }
                }
            }
        }
    }

    private static void CopyToSheet(byte[] frame, int w, int h, byte[] sheet, int sheetStride, int destX, int destY, bool alphaBlend)
    {
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                int si = (y * w + x) * 4;
                int di = (destY + y) * sheetStride + (destX + x) * 4;
                if (!alphaBlend)
                {
                    sheet[di] = frame[si]; sheet[di + 1] = frame[si + 1]; sheet[di + 2] = frame[si + 2]; sheet[di + 3] = frame[si + 3];
                }
                else
                {
                    float a = frame[si + 3] / 255f;
                    if (a <= 0f) continue;
                    sheet[di]     = (byte)(frame[si] * a + sheet[di] * (1f - a));
                    sheet[di + 1] = (byte)(frame[si + 1] * a + sheet[di + 1] * (1f - a));
                    sheet[di + 2] = (byte)(frame[si + 2] * a + sheet[di + 2] * (1f - a));
                    sheet[di + 3] = 255;
                }
            }
        }
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[SkillExtractor]::Extract($sourcePath, $outputPath, $previewPath)
Write-Output "Wrote $outputPath (2560x2160, 8x6 @ 320x360)"
