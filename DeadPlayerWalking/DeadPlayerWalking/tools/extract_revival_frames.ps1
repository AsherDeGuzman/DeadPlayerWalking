$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sourcePath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\PLAYER ASSETS\REVIVAL OF PREVIOUS SELF CHARACTER.jpg"
$outputPath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\PLAYER ASSETS\Previous Self Revival.png"

$frameWidth = 688
$frameHeight = 768
# Align every frame's R.I.P. tombstone to (leftX=47, topY=350) so there is zero frame-to-frame jitter.
$frameOffsets = @(
    @(0, 0),    # F1
    @(1, 0),    # F2
    @(0, 0),    # F3
    @(1, 0),    # F4
    @(-3, -12), # F5
    @(1, -12),  # F6
    @(1, -12),  # F7
    @(1, -12)   # F8
)

$code = @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class RevivalExtractor
{
    public static void Extract(string sourcePath, string outputPath, int frameWidth, int frameHeight, int[] offsetX, int[] offsetY)
    {
        using (var source = new Bitmap(sourcePath))
        using (var output = new Bitmap(frameWidth * 3, frameHeight * 3, PixelFormat.Format32bppArgb))
        {
            var srcRect = new Rectangle(0, 0, source.Width, source.Height);
            var srcData = source.LockBits(srcRect, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            byte[] srcBytes = new byte[Math.Abs(srcData.Stride) * source.Height];
            Marshal.Copy(srcData.Scan0, srcBytes, 0, srcBytes.Length);
            int srcStride = srcData.Stride;
            source.UnlockBits(srcData);

            var outRect = new Rectangle(0, 0, output.Width, output.Height);
            var outData = output.LockBits(outRect, ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
            byte[] outBytes = new byte[Math.Abs(outData.Stride) * output.Height];
            int outStride = outData.Stride;

            byte[] frame6Bytes = null;

            for (int f = 0; f < 8; f++)
            {
                int col = f % 4;
                int row = f / 4;
                int cellX = col * frameWidth;
                int cellY = row * frameHeight;
                int dx = offsetX[f];
                int dy = offsetY[f];

                byte[] buf = new byte[frameWidth * frameHeight * 4];
                // Fill with pure white initially so shifted margins become clean background.
                for (int i = 0; i < buf.Length; i += 4)
                {
                    buf[i] = 255; buf[i + 1] = 255; buf[i + 2] = 255; buf[i + 3] = 255;
                }

                for (int y = 0; y < frameHeight; y++)
                {
                    int sy = y - dy;
                    if (sy < 0 || sy >= frameHeight) continue;
                    for (int x = 0; x < frameWidth; x++)
                    {
                        int sx = x - dx;
                        if (sx < 0 || sx >= frameWidth) continue;
                        // Clear top-left F1..F8 label box before transparency extraction.
                        if (sx < 130 && sy < 95) continue;

                        int sIdx = (cellY + sy) * srcStride + (cellX + sx) * 4;
                        int dIdx = (y * frameWidth + x) * 4;
                        buf[dIdx] = srcBytes[sIdx];
                        buf[dIdx + 1] = srcBytes[sIdx + 1];
                        buf[dIdx + 2] = srcBytes[sIdx + 2];
                        buf[dIdx + 3] = 255;
                    }
                }

                RemoveWhiteBackground(buf, frameWidth, frameHeight);

                if (f == 5)
                {
                    frame6Bytes = (byte[])buf.Clone();
                }

                CopyFrameToSheet(buf, frameWidth, frameHeight, outBytes, outStride, (f % 3) * frameWidth, (f / 3) * frameHeight);
            }

            // Build frame 9 (index 8): the clean leftover R.I.P. tombstone and its grass base from F6 (no smoke or character).
            byte[] graveBuf = new byte[frameWidth * frameHeight * 4];
            for (int y = 330; y < frameHeight; y++)
            {
                for (int x = 0; x < 248; x++)
                {
                    int idx = (y * frameWidth + x) * 4;
                    byte a = frame6Bytes[idx + 3];
                    if (a == 0) continue;
                    // Exclude flying debris/smoke to the right of the tombstone upper edge.
                    if (y < 626 && x > 218) continue;
                    if (y < 360 && x > 180) continue;
                    // Softly round off the right edge of the grass mound so it blends into the dungeon floor.
                    if (y >= 626 && x >= 210)
                    {
                        double dyNorm = (y - 664.0) / 42.0;
                        double maxX = 244.0 - dyNorm * dyNorm * 22.0;
                        if (x >= maxX) continue;
                        if (x >= maxX - 18.0)
                        {
                            double t = (maxX - x) / 18.0;
                            a = (byte)Math.Max(0, Math.Min(255, (int)(a * t)));
                        }
                    }
                    graveBuf[idx] = frame6Bytes[idx];
                    graveBuf[idx + 1] = frame6Bytes[idx + 1];
                    graveBuf[idx + 2] = frame6Bytes[idx + 2];
                    graveBuf[idx + 3] = a;
                }
            }
            CopyFrameToSheet(graveBuf, frameWidth, frameHeight, outBytes, outStride, 2 * frameWidth, 2 * frameHeight);

            Marshal.Copy(outBytes, 0, outData.Scan0, outBytes.Length);
            output.UnlockBits(outData);
            using (var fs = new System.IO.FileStream(outputPath, System.IO.FileMode.Create, System.IO.FileAccess.Write))
            {
                output.Save(fs, ImageFormat.Png);
            }
        }
    }

    private static bool IsNearWhite(byte b, byte g, byte r)
    {
        int max = Math.Max(r, Math.Max(g, b));
        int min = Math.Min(r, Math.Min(g, b));
        // Pure/near-white neutral pixels (handles JPEG compression near sprites without touching cyan/red glow)
        return min >= 232 && (max - min) <= 18;
    }

    private static void RemoveWhiteBackground(byte[] buf, int w, int h)
    {
        int total = w * h;
        bool[] visited = new bool[total];
        bool[] isBg = new bool[total];
        int[] queue = new int[total];

        // 1. Find all connected components of near-white pixels.
        // Mark components touching frame border OR enclosed neutral-white holes with area >= 36 px and pure-white core.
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

            while (head < tail)
            {
                int p = queue[head++];
                comp.Add(p);
                int x = p % w;
                int y = p / w;
                if (x == 0 || y == 0 || x == w - 1 || y == h - 1) touchesBorder = true;

                int pi = p * 4;
                if (buf[pi] >= 248 && buf[pi + 1] >= 248 && buf[pi + 2] >= 248) pureWhiteCount++;

                if (x > 0 && !visited[p - 1])
                {
                    int ni = (p - 1) * 4;
                    if (IsNearWhite(buf[ni], buf[ni + 1], buf[ni + 2])) { visited[p - 1] = true; queue[tail++] = p - 1; }
                }
                if (x + 1 < w && !visited[p + 1])
                {
                    int ni = (p + 1) * 4;
                    if (IsNearWhite(buf[ni], buf[ni + 1], buf[ni + 2])) { visited[p + 1] = true; queue[tail++] = p + 1; }
                }
                if (y > 0 && !visited[p - w])
                {
                    int ni = (p - w) * 4;
                    if (IsNearWhite(buf[ni], buf[ni + 1], buf[ni + 2])) { visited[p - w] = true; queue[tail++] = p - w; }
                }
                if (y + 1 < h && !visited[p + w])
                {
                    int ni = (p + w) * 4;
                    if (IsNearWhite(buf[ni], buf[ni + 1], buf[ni + 2])) { visited[p + w] = true; queue[tail++] = p + w; }
                }
            }

            // Border-connected white OR large enclosed pure-white background pockets (between legs, inside smoke loops).
            if (touchesBorder || (comp.Count >= 40 && pureWhiteCount >= 20))
            {
                for (int i = 0; i < comp.Count; i++)
                {
                    isBg[comp[i]] = true;
                    buf[comp[i] * 4 + 3] = 0;
                }
            }
        }

        // 2. Defringe 1px anti-aliased bright neutral-white halo pixels bordering transparent background.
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
                    // Neutral bright JPEG fringe pixel
                    if (min >= 195 && (max - min) <= 24)
                    {
                        toFade.Add(p);
                    }
                }
            }
            for (int i = 0; i < toFade.Count; i++)
            {
                int pi = toFade[i] * 4;
                int lum = (buf[pi] + buf[pi + 1] + buf[pi + 2]) / 3;
                if (lum >= 220)
                {
                    buf[pi + 3] = 0;
                }
                else
                {
                    // Soften alpha for mid-bright fringe
                    buf[pi + 3] = (byte)Math.Max(0, Math.Min(255, (235 - lum) * 4));
                }
            }
        }
    }

    private static void CopyFrameToSheet(byte[] frame, int w, int h, byte[] sheet, int sheetStride, int destX, int destY)
    {
        for (int y = 0; y < h; y++)
        {
            int srcRow = y * w * 4;
            int dstRow = (destY + y) * sheetStride + destX * 4;
            Buffer.BlockCopy(frame, srcRow, sheet, dstRow, w * 4);
        }
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
$ox = [int[]]@($frameOffsets | ForEach-Object { $_[0] })
$oy = [int[]]@($frameOffsets | ForEach-Object { $_[1] })
[RevivalExtractor]::Extract($sourcePath, $outputPath, $frameWidth, $frameHeight, $ox, $oy)
Write-Output "Wrote $outputPath"
