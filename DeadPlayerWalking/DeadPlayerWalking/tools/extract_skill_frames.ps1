$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sourcePath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\SKILL ASSETS\SKILLS.jpg"
$outputPath = "C:\Github\DeadPlayerWalking\DeadPlayerWalking\DeadPlayerWalking\ASSETS\SKILL ASSETS\Skill Animations.png"
$frameWidth = 224
$frameHeight = 420
$rowStarts = @(82, 500, 875, 1290, 1657, 2042)
$rowHeights = @(270, 255, 280, 265, 280, 300)
$source = [System.Drawing.Bitmap]::new($sourcePath)
$output = [System.Drawing.Bitmap]::new($frameWidth * 8, $frameHeight * 6, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($output)
$graphics.Clear([System.Drawing.Color]::Transparent)

for ($row = 0; $row -lt $rowStarts.Count; $row++) {
    for ($column = 0; $column -lt 8; $column++) {
        $frame = [System.Drawing.Bitmap]::new($frameWidth, $frameHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $frameGraphics = [System.Drawing.Graphics]::FromImage($frame)
        $frameGraphics.DrawImage(
            $source,
            [System.Drawing.Rectangle]::new(0, $frameHeight - $rowHeights[$row], $frameWidth, $rowHeights[$row]),
            [System.Drawing.Rectangle]::new($column * $frameWidth, $rowStarts[$row], $frameWidth, $rowHeights[$row]),
            [System.Drawing.GraphicsUnit]::Pixel
        )
        $frameGraphics.Dispose()

        $points = [System.Collections.Generic.Queue[System.Drawing.Point]]::new()
        for ($x = 0; $x -lt $frameWidth; $x++) {
            $points.Enqueue([System.Drawing.Point]::new($x, 0))
            $points.Enqueue([System.Drawing.Point]::new($x, $frameHeight - 1))
        }
        for ($y = 1; $y -lt ($frameHeight - 1); $y++) {
            $points.Enqueue([System.Drawing.Point]::new(0, $y))
            $points.Enqueue([System.Drawing.Point]::new($frameWidth - 1, $y))
        }

        while ($points.Count -gt 0) {
            $point = $points.Dequeue()
            $pixel = $frame.GetPixel($point.X, $point.Y)
            $is_white_background = $pixel.R -ge 238 -and $pixel.G -ge 238 -and $pixel.B -ge 238
            $is_black_background = $pixel.R -le 3 -and $pixel.G -le 3 -and $pixel.B -le 3
            if ($pixel.A -eq 0 -or (-not $is_white_background -and -not $is_black_background)) {
                continue
            }
            $frame.SetPixel($point.X, $point.Y, [System.Drawing.Color]::Transparent)
            if ($point.X -gt 0) { $points.Enqueue([System.Drawing.Point]::new($point.X - 1, $point.Y)) }
            if ($point.X -lt ($frameWidth - 1)) { $points.Enqueue([System.Drawing.Point]::new($point.X + 1, $point.Y)) }
            if ($point.Y -gt 0) { $points.Enqueue([System.Drawing.Point]::new($point.X, $point.Y - 1)) }
            if ($point.Y -lt ($frameHeight - 1)) { $points.Enqueue([System.Drawing.Point]::new($point.X, $point.Y + 1)) }
        }

        $graphics.DrawImage($frame, $column * $frameWidth, $row * $frameHeight)
        $frame.Dispose()
    }
}

$output.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$output.Dispose()
$source.Dispose()
Write-Output "Wrote $outputPath"
