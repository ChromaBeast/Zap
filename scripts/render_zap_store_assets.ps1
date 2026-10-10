# Render store compositions from genuine Android captures and the active Zap logo.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$zapRoot=Split-Path -Parent $PSScriptRoot
$assetRoot=Join-Path $zapRoot 'assets/banners/play-store'
$fonts=[System.Drawing.Text.PrivateFontCollection]::new()
$fonts.AddFontFile((Join-Path $zapRoot 'assets/fonts/GoogleSans-Regular.ttf'))
$fonts.AddFontFile((Join-Path $zapRoot 'assets/fonts/GoogleSans-Bold.ttf'))
$family=$fonts.Families[0]
$logo=[System.Drawing.Image]::FromFile((Join-Path $zapRoot 'assets/icons/zap_logo_v2_mark.png'))
function New-Art([int]$W,[int]$H) {
    $bmp=[System.Drawing.Bitmap]::new($W,$H,[System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g=[System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#111110'))
    $g.SmoothingMode='AntiAlias'; $g.InterpolationMode='HighQualityBicubic'; $g.PixelOffsetMode='HighQuality'
    $g.TextRenderingHint='AntiAliasGridFit'
    # Match Eclipse's quiet blue ambient light without competing with the UI.
    $glowPath=[System.Drawing.Drawing2D.GraphicsPath]::new()
    $glowPath.AddEllipse([single]($W*0.08),[single](-$H*0.42),[single]($W*1.65),[single]($H*1.1))
    $glow=[System.Drawing.Drawing2D.PathGradientBrush]::new($glowPath)
    $glow.CenterColor=[System.Drawing.ColorTranslator]::FromHtml('#1C324D')
    $glow.SurroundColors=@([System.Drawing.ColorTranslator]::FromHtml('#111110'))
    $glow.CenterPoint=[System.Drawing.PointF]::new([single]($W*0.91),[single]($H*0.09))
    $g.FillPath($glow,$glowPath)
    $glow.Dispose();$glowPath.Dispose()
    return @{Bitmap=$bmp;Graphics=$g}
}
function Draw-Text($G,[string]$Text,[single]$Size,[single]$X,[single]$Y,[string]$Color='#F4F2EE',[bool]$Bold=$false) {
    $style=if($Bold){[System.Drawing.FontStyle]::Bold}else{[System.Drawing.FontStyle]::Regular}
    $font=[System.Drawing.Font]::new($family,$Size,$style,[System.Drawing.GraphicsUnit]::Pixel)
    $brush=[System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($Color))
    try {$G.DrawString($Text,$font,$brush,$X,$Y,[System.Drawing.StringFormat]::GenericTypographic)}finally{$font.Dispose();$brush.Dispose()}
}
function Save-Art($Art,[string]$Name) {
    try{$Art.Bitmap.Save((Join-Path $assetRoot $Name),[System.Drawing.Imaging.ImageFormat]::Png)}finally{$Art.Graphics.Dispose();$Art.Bitmap.Dispose()}
}
try {
    # The three landscape backgrounds receive live Android footage in FFmpeg.
    $videoScenes=@(
        @('01-recipients','Choose a recipient.','Friends, devices, or a nearby receiver.'),
        @('02-files','Then choose files.','Photos, documents, and more.'),
        @('03-qr','Connect with a QR.','Open your code. Connect another device.')
    )
    foreach($scene in $videoScenes){
        $art=New-Art 1920 1080;$g=$art.Graphics
        $g.DrawImage($logo,145,112,86,86)
        Draw-Text $g 'Zap' 48 254 130 '#F4F2EE' $true
        Draw-Text $g $scene[1] 76 160 408 '#F4F2EE' $true
        Draw-Text $g $scene[2] 32 164 530 '#B5B9C3'
        $pen=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#3D8EFF'),5)
        $g.DrawLine($pen,164,625,224,625);$pen.Dispose()
        Save-Art $art ('video/'+$scene[0]+'.png')
    }
    foreach($sceneName in @('00-intro','04-outro')){
        $art=New-Art 1920 1080;$g=$art.Graphics
        $g.DrawImage($logo,640,338,216,216)
        Draw-Text $g 'Zap' 132 901 369 '#F4F2EE' $true
        Draw-Text $g 'Your files. Anywhere.' 42 744 612 '#B5B9C3'
        Save-Art $art ('video/'+$sceneName+'.png')
    }
    $configPath=Join-Path $assetRoot 'screenshots/capture-manifest.json'
    if(Test-Path -LiteralPath $configPath){
        $shots=Get-Content -LiteralPath $configPath -Raw|ConvertFrom-Json
        foreach($shot in $shots){
            $rawPath=Join-Path $assetRoot ('screenshots/raw/'+$shot.source)
            if(-not(Test-Path -LiteralPath $rawPath)){Write-Output ('Pending capture: '+$shot.source);continue}
            $art=New-Art 1080 1920;$g=$art.Graphics
            $g.DrawImage($logo,82,54,68,68)
            Draw-Text $g 'Zap' 33 164 68 '#F4F2EE' $true
            $titleY=160
            foreach($line in $shot.title.Split('|')){
                Draw-Text $g $line 88 88 $titleY '#F4F2EE' $true
                $titleY+=104
            }
            Draw-Text $g $shot.caption 30 92 389 '#B5B9C3'
            $screen=[System.Drawing.Bitmap]::new($rawPath)
            try{
                $crop=[System.Drawing.Rectangle]::new([int]$shot.x,[int]$shot.y,[int]$shot.width,[int]$shot.height)
                $scale=[Math]::Min(904/$shot.width,1360/$shot.height)
                $w=[single]($shot.width*$scale);$h=[single]($shot.height*$scale)
                $dest=[System.Drawing.RectangleF]::new((1080-$w)/2,500,$w,$h)
                $g.DrawImage($screen,$dest,$crop,[System.Drawing.GraphicsUnit]::Pixel)
            }finally{$screen.Dispose()}
            if($shot.note){Draw-Text $g $shot.note 34 92 1700 '#B5B9C3'}
            Save-Art $art ('screenshots/'+$shot.output)
        }
    }
}finally{$logo.Dispose();$fonts.Dispose()}
Write-Output 'Rendered branded store composition assets.'
