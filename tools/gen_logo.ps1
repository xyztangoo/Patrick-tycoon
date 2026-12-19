# Generates the PILLARS BATTLE lobby logo (transparent PNG) using System.Drawing.
# Usage: powershell -ExecutionPolicy Bypass -File gen_logo.ps1 <out.png>
param([string]$Out = "T_PillarsLogo.png", [string]$Top = "POWER")
Add-Type -AssemblyName System.Drawing

$W = 2048; $H = 880
$bmp = New-Object System.Drawing.Bitmap($W, $H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)

function Get-FontFamily {
    foreach ($n in @('Impact', 'Arial Black', 'Segoe UI Black')) {
        $f = New-Object System.Drawing.FontFamily($n) -ErrorAction SilentlyContinue
        if ($f) { return $f }
    }
    return [System.Drawing.FontFamily]::GenericSansSerif
}
$fam = Get-FontFamily

function New-TextPath([string]$text, [float]$size, [float]$cx, [float]$top, [float]$skew) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fmt = New-Object System.Drawing.StringFormat
    $p.AddString($text, $fam, [int][System.Drawing.FontStyle]::Regular, $size, (New-Object System.Drawing.PointF(0, 0)), $fmt)
    $b = $p.GetBounds()
    $m = New-Object System.Drawing.Drawing2D.Matrix
    $m.Translate($cx - $b.Width / 2 - $b.X, $top - $b.Y)
    $p.Transform($m)
    if ($skew -ne 0) {
        $b2 = $p.GetBounds()
        $s = New-Object System.Drawing.Drawing2D.Matrix(1, 0, $skew, 1, (-$skew * ($b2.Y + $b2.Height)), 0)
        $p.Transform($s)
    }
    return $p
}

function Draw-Word($path, [System.Drawing.Color]$top, [System.Drawing.Color]$bottom, [System.Drawing.Color]$side, [int]$depth) {
    # extrusion (3D side): dark outline of the deepest copy, then side-colored layers up to the face
    $outline = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 20, 22, 34), 44)
    $outline.LineJoin = 'Round'
    $sideBrush = New-Object System.Drawing.SolidBrush($side)
    $deep = $path.Clone()
    $m = New-Object System.Drawing.Drawing2D.Matrix; $m.Translate(0, $depth)
    $deep.Transform($m)
    $g.DrawPath($outline, $deep)
    for ($i = $depth; $i -ge 1; $i -= 2) {
        $layer = $path.Clone()
        $ml = New-Object System.Drawing.Drawing2D.Matrix; $ml.Translate(0, $i)
        $layer.Transform($ml)
        $g.FillPath($sideBrush, $layer)
    }
    $outline2 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 20, 22, 34), 26)
    $outline2.LineJoin = 'Round'
    $g.DrawPath($outline2, $path)
    $b = $path.GetBounds()
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.PointF(0, $b.Top)), (New-Object System.Drawing.PointF(0, $b.Bottom)), $top, $bottom)
    $g.FillPath($grad, $path)
    # glossy highlight on the upper part
    $clip = New-Object System.Drawing.Region($path)
    $g.SetClip($clip, 'Replace')
    $hl = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 255, 255, 255))
    $g.FillRectangle($hl, $b.Left, $b.Top, $b.Width, $b.Height * 0.38)
    $g.ResetClip()
}

# white outer sticker border behind everything
$battle = New-TextPath $Top 300 ($W / 2) 70 -0.12
$pillars = New-TextPath 'PILLARS' 430 ($W / 2) 360 -0.12
$sticker = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 90)
$sticker.LineJoin = 'Round'
$tmp1 = $battle.Clone(); $tmp2 = $pillars.Clone()
$mm = New-Object System.Drawing.Drawing2D.Matrix; $mm.Translate(0, 22)
$tmp1.Transform($mm); $tmp2.Transform($mm)
$g.DrawPath($sticker, $tmp1); $g.DrawPath($sticker, $tmp2)
$g.DrawPath($sticker, $battle); $g.DrawPath($sticker, $pillars)

Draw-Word $pillars ([System.Drawing.Color]::FromArgb(255, 255, 255, 255)) ([System.Drawing.Color]::FromArgb(255, 205, 212, 228)) ([System.Drawing.Color]::FromArgb(255, 120, 128, 150)) 26
Draw-Word $battle ([System.Drawing.Color]::FromArgb(255, 255, 236, 60)) ([System.Drawing.Color]::FromArgb(255, 255, 130, 10)) ([System.Drawing.Color]::FromArgb(255, 190, 70, 0)) 22

$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "OK $Out"

