# Rebuild the active raster brand assets. Requires Windows System.Drawing.
# The AI-generated source is preserved; exports only resize and package it.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$zapRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $zapRoot 'assets/icons/zap_logo_v2_source.png'
$source = [System.Drawing.Bitmap]::new($sourcePath)
try {
    $left=$source.Width; $top=$source.Height; $right=0; $bottom=0
    for ($y=0; $y -lt $source.Height; $y++) {
        for ($x=0; $x -lt $source.Width; $x++) {
            if ($source.GetPixel($x,$y).A -gt 8) {
                $left=[Math]::Min($left,$x); $top=[Math]::Min($top,$y)
                $right=[Math]::Max($right,$x); $bottom=[Math]::Max($bottom,$y)
            }
        }
    }
    if ($right -le $left) { throw 'Source has no visible logo.' }
    $crop=[System.Drawing.Rectangle]::new($left,$top,$right-$left+1,$bottom-$top+1)
    $mark=$source.Clone($crop,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
} finally { $source.Dispose() }
$ivory=[System.Drawing.ColorTranslator]::FromHtml('#FAF9F7')
function Export-ZapImage([int]$Size,[double]$Ratio,[string]$Path,[bool]$Tile=$false,[bool]$Round=$false,[bool]$Mono=$false) {
    $bmp=[System.Drawing.Bitmap]::new($Size,$Size,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g=[System.Drawing.Graphics]::FromImage($bmp)
    try {
        $g.Clear([System.Drawing.Color]::Transparent)
        $g.SmoothingMode='AntiAlias'; $g.InterpolationMode='HighQualityBicubic'; $g.PixelOffsetMode='HighQuality'
        if ($Tile) {
            $brush=[System.Drawing.SolidBrush]::new($ivory)
            try {
                if ($Round) {
                    $shape=[System.Drawing.Drawing2D.GraphicsPath]::new()
                    $d=[single]($Size*.44); $last=[single]($Size-$d)
                    $shape.AddArc(0,0,$d,$d,180,90); $shape.AddArc($last,0,$d,$d,270,90)
                    $shape.AddArc($last,$last,$d,$d,0,90); $shape.AddArc(0,$last,$d,$d,90,90)
                    $shape.CloseFigure(); $g.FillPath($brush,$shape); $shape.Dispose()
                } else { $g.FillRectangle($brush,0,0,$Size,$Size) }
            } finally { $brush.Dispose() }
        }
        $scale=$Size*$Ratio/[Math]::Max($mark.Width,$mark.Height)
        $w=[single]($mark.Width*$scale); $h=[single]($mark.Height*$scale)
        $dest=[System.Drawing.RectangleF]::new(($Size-$w)/2,($Size-$h)/2,$w,$h)
        $g.DrawImage($mark,$dest)
    } finally { $g.Dispose() }
    if ($Mono) {
        for ($y=0;$y -lt $Size;$y++) { for ($x=0;$x -lt $Size;$x++) {
            $a=$bmp.GetPixel($x,$y).A
            $bmp.SetPixel($x,$y,[System.Drawing.Color]::FromArgb($a,255,255,255))
        } }
    }
    try { $bmp.Save($Path,[System.Drawing.Imaging.ImageFormat]::Png) } finally { $bmp.Dispose() }
}
try {
    Export-ZapImage 1024 .82 (Join-Path $zapRoot 'assets/icons/zap_logo_v2_mark.png')
    Export-ZapImage 1024 .66 (Join-Path $zapRoot 'assets/icons/zap_logo_v2.png') $true
    $densities=@(@('mdpi',48,108),@('hdpi',72,162),@('xhdpi',96,216),@('xxhdpi',144,324),@('xxxhdpi',192,432))
    foreach ($density in $densities) {
        $folder=Join-Path $zapRoot ('android/app/src/main/res/mipmap-'+$density[0])
        Export-ZapImage $density[1] .66 (Join-Path $folder 'ic_launcher.png') $true
        Export-ZapImage $density[2] .46 (Join-Path $folder 'ic_launcher_foreground.png')
        Export-ZapImage $density[2] .46 (Join-Path $folder 'ic_launcher_monochrome.png') $false $false $true
        $bg=[System.Drawing.Bitmap]::new($density[2],$density[2]); $g=[System.Drawing.Graphics]::FromImage($bg)
        $g.Clear($ivory); $g.Dispose()
        $bg.Save((Join-Path $folder 'ic_launcher_background.png'),[System.Drawing.Imaging.ImageFormat]::Png); $bg.Dispose()
    }
    # ICO embeds lossless PNG representations at each native Windows size.
    $entries=@(); $sizes=@(16,24,32,48,64,128,256)
    foreach ($size in $sizes) {
        $temp=Join-Path $zapRoot "assets/icons/zap_windows_$size.png"
        Export-ZapImage $size .66 $temp $true $true
        $entries+=,[System.IO.File]::ReadAllBytes($temp)
        Remove-Item -LiteralPath $temp
    }
    $icoPath=Join-Path $zapRoot 'windows/runner/resources/app_icon.ico'
    $writer=[System.IO.BinaryWriter]::new([System.IO.File]::Create($icoPath))
    try {
        $writer.Write([uint16]0); $writer.Write([uint16]1); $writer.Write([uint16]$sizes.Count)
        $offset=6+16*$sizes.Count
        for ($i=0;$i -lt $sizes.Count;$i++) {
            $dimension=if ($sizes[$i] -eq 256) {0} else {$sizes[$i]}
            $writer.Write([byte]$dimension); $writer.Write([byte]$dimension)
            $writer.Write([byte]0); $writer.Write([byte]0); $writer.Write([uint16]1); $writer.Write([uint16]32)
            $writer.Write([uint32]$entries[$i].Length); $writer.Write([uint32]$offset); $offset+=$entries[$i].Length
        }
        foreach ($entry in $entries) { $writer.Write([byte[]]$entry) }
    } finally { $writer.Dispose() }
} finally { $mark.Dispose() }
Write-Output 'Generated blue app mark, launcher tile, 20 Android resources, and seven Windows icon sizes.'
