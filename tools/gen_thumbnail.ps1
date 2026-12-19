# Generates the POWER PILLARS island thumbnail (1920x1080) using System.Drawing.
# Usage: powershell -ExecutionPolicy Bypass -File gen_thumbnail.ps1 <logo.png> <out.png>
param([string]$Logo = "..\assets\T_PillarsLogo.png", [string]$Out = "..\assets\Thumbnail_PowerPillars.png")
Add-Type -AssemblyName System.Drawing

$W = 1920; $H = 1080
$bmp = New-Object System.Drawing.Bitmap($W, $H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.InterpolationMode = 'HighQualityBicubic'
$g.PixelOffsetMode = 'HighQuality'

function C([int]$r, [int]$gg, [int]$b, [int]$a = 255) { [System.Drawing.Color]::FromArgb($a, $r, $gg, $b) }
function Shade($col, [float]$k) {
    if ($k -ge 0) { C ([int]($col.R + (255 - $col.R) * $k)) ([int]($col.G + (255 - $col.G) * $k)) ([int]($col.B + (255 - $col.B) * $k)) }
    else { $k = -$k; C ([int]($col.R * (1 - $k))) ([int]($col.G * (1 - $k))) ([int]($col.B * (1 - $k))) }
}
function LinBrush($x1, $y1, $x2, $y2, $c1, $c2) {
    New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.PointF($x1, $y1)), (New-Object System.Drawing.PointF($x2, $y2)), $c1, $c2)
}

# ---------- sky ----------
$sky = LinBrush 0 0 0 $H (C 18 104 240) (C 120 214 255)
$g.FillRectangle($sky, 0, 0, $W, $H)

# light burst behind the logo
$cx = 960; $cy = 430
$rays = 28
for ($i = 0; $i -lt $rays; $i++) {
    $a1 = (2 * [Math]::PI / $rays) * $i
    $a2 = $a1 + (2 * [Math]::PI / $rays) * 0.5
    $pts = @(
        (New-Object System.Drawing.PointF($cx, $cy)),
        (New-Object System.Drawing.PointF(($cx + 2200 * [Math]::Cos($a1)), ($cy + 2200 * [Math]::Sin($a1)))),
        (New-Object System.Drawing.PointF(($cx + 2200 * [Math]::Cos($a2)), ($cy + 2200 * [Math]::Sin($a2))))
    )
    $g.FillPolygon((New-Object System.Drawing.SolidBrush((C 255 255 255 22))), $pts)
}
$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse($cx - 900, $cy - 520, 1800, 1040)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
$glow.CenterColor = C 255 255 235 150
$glow.SurroundColors = @((C 255 255 255 0))
$g.FillPath($glow, $glowPath)

# ---------- clouds ----------
function Cloud([float]$x, [float]$y, [float]$s, [int]$alpha = 255) {
    $puffs = @(@(-1.0, 0.15, 0.55), @(-0.5, -0.2, 0.75), @(0.15, -0.35, 0.9), @(0.8, -0.1, 0.7), @(1.25, 0.2, 0.5), @(0.1, 0.25, 0.8))
    foreach ($p in $puffs) {
        $r = $p[2] * $s
        $px = $x + $p[0] * $s; $py = $y + $p[1] * $s + $r * 0.18
        $g.FillEllipse((New-Object System.Drawing.SolidBrush((C 120 170 230 ([int]($alpha * 0.55))))), $px - $r, $py - $r, 2 * $r, 2 * $r)
    }
    foreach ($p in $puffs) {
        $r = $p[2] * $s
        $px = $x + $p[0] * $s; $py = $y + $p[1] * $s
        $b = LinBrush 0 ($py - $r) 0 ($py + $r) (C 255 255 255 $alpha) (C 205 228 250 $alpha)
        $g.FillEllipse($b, $px - $r, $py - $r, 2 * $r, 2 * $r)
    }
}
# distant clouds
Cloud 180 690 150 200
Cloud 760 720 130 190
Cloud 1300 700 160 200
Cloud 1800 680 140 200
Cloud 120 120 90 170
Cloud 1820 140 100 170

# ---------- pillars ----------
function Pillar([float]$x, [float]$baseY, [float]$w, [float]$h, $col, [float]$angle) {
    $st = $g.Save()
    $g.TranslateTransform($x, $baseY)
    $g.RotateTransform($angle)
    $sw = $w * 0.72
    # shaft (cylinder shading)
    $shaft = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.PointF((-$sw / 2), 0)), (New-Object System.Drawing.PointF(($sw / 2), 0)), (Shade $col -0.45), (Shade $col -0.5))
    $blend = New-Object System.Drawing.Drawing2D.ColorBlend(4)
    $blend.Colors = @((Shade $col -0.45), (Shade $col 0.45), $col, (Shade $col -0.55))
    $blend.Positions = @(0.0, 0.3, 0.6, 1.0)
    $shaft.InterpolationColors = $blend
    $g.FillRectangle($shaft, -$sw / 2, -$h, $sw, $h)
    # flutes
    $fp = New-Object System.Drawing.Pen((Shade $col -0.35), [Math]::Max(2, $sw * 0.025))
    for ($i = 1; $i -lt 6; $i++) {
        $fx = -$sw / 2 + $sw * $i / 6
        $g.DrawLine($fp, $fx, -$h + $w * 0.1, $fx, 0)
    }
    # echinus (rounded collar)
    $ew = $w * 0.86; $eh = $w * 0.16
    $eb = LinBrush (-$ew / 2) 0 ($ew / 2) 0 (Shade $col 0.25) (Shade $col -0.45)
    $g.FillEllipse($eb, -$ew / 2, -$h - $eh * 0.6, $ew, $eh)
    # abacus (top slab) - front face + top face in perspective
    $aw = $w; $ah = $w * 0.2; $topY = -$h - $eh * 0.4 - $ah
    $front = LinBrush 0 $topY 0 ($topY + $ah) (Shade $col 0.1) (Shade $col -0.3)
    $g.FillRectangle($front, -$aw / 2, $topY, $aw, $ah)
    $depth = $w * 0.22
    $top = @(
        (New-Object System.Drawing.PointF((-$aw / 2), $topY)),
        (New-Object System.Drawing.PointF(($aw / 2), $topY)),
        (New-Object System.Drawing.PointF(($aw / 2 - $depth * 0.6), ($topY - $depth))),
        (New-Object System.Drawing.PointF((-$aw / 2 + $depth * 0.6), ($topY - $depth)))
    )
    $g.FillPolygon((New-Object System.Drawing.SolidBrush((Shade $col 0.4))), $top)
    $ol = New-Object System.Drawing.Pen((Shade $col -0.6), [Math]::Max(2, $w * 0.018))
    $g.DrawPolygon($ol, $top)
    $g.DrawRectangle($ol, -$aw / 2, $topY, $aw, $ah)
    # highlight streak
    $g.FillRectangle((New-Object System.Drawing.SolidBrush((C 255 255 255 70))), -$sw * 0.22, -$h + $w * 0.1, $sw * 0.07, $h - $w * 0.1)
    $g.Restore($st)
}

$red = C 235 40 50; $blue = C 30 110 245; $yellow = C 255 205 20; $green = C 40 200 70
$purple = C 165 60 235; $orange = C 255 130 20; $cyan = C 30 210 230; $pink = C 255 80 170

# back row (smaller, behind the clouds line)
Pillar 470 860 150 420 $orange -4
Pillar 1450 860 150 420 $purple 4
Pillar 690 900 120 330 $cyan -2
Pillar 1230 900 120 330 $pink 2
# front clouds
Cloud 330 1000 210
Cloud 960 1040 230
Cloud 1600 1000 210
# big front pillars at the edges, leaning outwards
Pillar 150 1200 300 820 $red -9
Pillar 1770 1200 300 820 $blue 9
Pillar 390 1250 240 640 $yellow -5
Pillar 1530 1250 240 640 $green 5
Cloud 80 1080 170
Cloud 1840 1080 170

# ---------- lucky block ----------
function LuckyBlock([float]$x, [float]$y, [float]$s, [float]$angle) {
    $st = $g.Save()
    $g.TranslateTransform($x, $y)
    $g.RotateTransform($angle)
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddEllipse(-$s * 1.3, -$s * 1.3, $s * 2.6, $s * 2.6)
    $gb = New-Object System.Drawing.Drawing2D.PathGradientBrush($gp)
    $gb.CenterColor = C 255 240 120 200
    $gb.SurroundColors = @((C 255 220 80 0))
    $g.FillPath($gb, $gp)
    $d = $s * 0.28
    $topF = @((New-Object System.Drawing.PointF((-$s / 2), (-$s / 2))), (New-Object System.Drawing.PointF(($s / 2), (-$s / 2))), (New-Object System.Drawing.PointF(($s / 2 + $d), (-$s / 2 - $d))), (New-Object System.Drawing.PointF((-$s / 2 + $d), (-$s / 2 - $d))))
    $sideF = @((New-Object System.Drawing.PointF(($s / 2), (-$s / 2))), (New-Object System.Drawing.PointF(($s / 2 + $d), (-$s / 2 - $d))), (New-Object System.Drawing.PointF(($s / 2 + $d), ($s / 2 - $d))), (New-Object System.Drawing.PointF(($s / 2), ($s / 2))))
    $g.FillPolygon((New-Object System.Drawing.SolidBrush((C 255 236 120))), $topF)
    $g.FillPolygon((New-Object System.Drawing.SolidBrush((C 205 130 10))), $sideF)
    $fb = LinBrush 0 (-$s / 2) 0 ($s / 2) (C 255 210 40) (C 240 150 10)
    $g.FillRectangle($fb, -$s / 2, -$s / 2, $s, $s)
    $ol = New-Object System.Drawing.Pen((C 90 45 5), ($s * 0.045))
    $ol.LineJoin = 'Round'
    $g.DrawRectangle($ol, -$s / 2, -$s / 2, $s, $s)
    $g.DrawPolygon($ol, $topF); $g.DrawPolygon($ol, $sideF)
    # rivets
    foreach ($c in @(@(-1, -1), @(1, -1), @(-1, 1), @(1, 1))) {
        $g.FillEllipse((New-Object System.Drawing.SolidBrush((C 150 80 5))), $c[0] * $s * 0.38 - $s * 0.035, $c[1] * $s * 0.38 - $s * 0.035, $s * 0.07, $s * 0.07)
    }
    # question mark
    $qp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fam = New-Object System.Drawing.FontFamily('Arial Black')
    $qp.AddString('?', $fam, 1, ($s * 0.85), (New-Object System.Drawing.PointF(0, 0)), (New-Object System.Drawing.StringFormat))
    $qb = $qp.GetBounds()
    $m = New-Object System.Drawing.Drawing2D.Matrix
    $m.Translate(-$qb.X - $qb.Width / 2, -$qb.Y - $qb.Height / 2)
    $qp.Transform($m)
    $g.DrawPath((New-Object System.Drawing.Pen((C 90 45 5), ($s * 0.09))), $qp)
    $g.FillPath((New-Object System.Drawing.SolidBrush((C 255 255 255))), $qp)
    $g.Restore($st)
}

# ---------- lightning bolts (POWER) ----------
function Bolt([float]$x, [float]$y, [float]$s, [float]$angle) {
    $st = $g.Save()
    $g.TranslateTransform($x, $y)
    $g.RotateTransform($angle)
    $raw = @(@(-0.1, -1.0), @(0.55, -1.0), @(0.2, -0.2), @(0.6, -0.2), @(-0.3, 1.0), @(-0.05, 0.15), @(-0.45, 0.15))
    $pts = foreach ($p in $raw) { New-Object System.Drawing.PointF(($p[0] * $s), ($p[1] * $s)) }
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddEllipse(-$s * 1.1, -$s * 1.1, $s * 2.2, $s * 2.2)
    $gb = New-Object System.Drawing.Drawing2D.PathGradientBrush($gp)
    $gb.CenterColor = C 255 255 160 150
    $gb.SurroundColors = @((C 255 255 160 0))
    $g.FillPath($gb, $gp)
    $ol = New-Object System.Drawing.Pen((C 25 25 40), ($s * 0.12))
    $ol.LineJoin = 'Round'
    $g.DrawPolygon($ol, $pts)
    $fb = LinBrush 0 (-$s) 0 $s (C 255 250 150) (C 255 160 0)
    $g.FillPolygon($fb, $pts)
    $g.Restore($st)
}

function Sparkle([float]$x, [float]$y, [float]$s) {
    $pts = @(
        (New-Object System.Drawing.PointF($x, ($y - $s))), (New-Object System.Drawing.PointF(($x + $s * 0.22), ($y - $s * 0.22))),
        (New-Object System.Drawing.PointF(($x + $s), $y)), (New-Object System.Drawing.PointF(($x + $s * 0.22), ($y + $s * 0.22))),
        (New-Object System.Drawing.PointF($x, ($y + $s))), (New-Object System.Drawing.PointF(($x - $s * 0.22), ($y + $s * 0.22))),
        (New-Object System.Drawing.PointF(($x - $s), $y)), (New-Object System.Drawing.PointF(($x - $s * 0.22), ($y - $s * 0.22)))
    )
    $g.FillPolygon((New-Object System.Drawing.SolidBrush((C 255 255 255 235))), $pts)
}

LuckyBlock 960 930 170 -6
Bolt 250 330 150 -14
Bolt 1680 330 150 14

# ---------- logo ----------
$logoImg = [System.Drawing.Image]::FromFile((Resolve-Path $Logo))
# crop the transparent margins of the source logo (content approx. x 320..1750, y 55..765 of 2048x880)
$src = New-Object System.Drawing.Rectangle(300, 40, 1470, 745)
$lw = 1380; $lh = [int]($lw * $src.Height / $src.Width)
$lx = [int](($W - $lw) / 2); $ly = 70
# soft shadow
$ia = New-Object System.Drawing.Imaging.ImageAttributes
$cm = New-Object System.Drawing.Imaging.ColorMatrix
$cm.Matrix00 = 0; $cm.Matrix11 = 0; $cm.Matrix22 = 0; $cm.Matrix33 = 0.35
$ia.SetColorMatrix($cm)
$g.DrawImage($logoImg, (New-Object System.Drawing.Rectangle(($lx + 14), ($ly + 22), $lw, $lh)), $src.X, $src.Y, $src.Width, $src.Height, 'Pixel', $ia)
$g.DrawImage($logoImg, (New-Object System.Drawing.Rectangle($lx, $ly, $lw, $lh)), $src, 'Pixel')
$logoImg.Dispose()

Sparkle 520 150 34
Sparkle 1420 110 28
Sparkle 1500 640 24
Sparkle 420 650 22
Sparkle 1150 820 26
Sparkle 760 830 20

# ---------- save ----------
$outFull = [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $Out))
$bmp.Save($outFull, [System.Drawing.Imaging.ImageFormat]::Png)
$jpgCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]92)
$bmp.Save([System.IO.Path]::ChangeExtension($outFull, '.jpg'), $jpgCodec, $ep)
$g.Dispose(); $bmp.Dispose()
Write-Output "saved $outFull"

