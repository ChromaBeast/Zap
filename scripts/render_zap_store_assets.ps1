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
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#FAF9F7'))
    $g.SmoothingMode='AntiAlias'; $g.InterpolationMode='HighQualityBicubic'; $g.PixelOffsetMode='HighQuality'
    $g.TextRenderingHint='AntiAliasGridFit'
    return @{Bitmap=$bmp;Graphics=$g}
}
function Draw-Text($G,[string]$Text,[single]$Size,[single]$X,[single]$Y,[string]$Color='#1A1916',[bool]$Bold=$false) {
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
        @('01-files','Choose your files.','Photos, documents, and more.'),
        @('02-connect','Nearby or far away.','Local and remote connections.'),
        @('03-qr','Connect with a QR.','Open your code. Connect another device.')
    )
    foreach($scene in $videoScenes){
        $art=New-Art 1920 1080;$g=$art.Graphics
        $g.DrawImage($logo,145,112,86,86)
        Draw-Text $g 'Zap' 48 254 130 '#1A1916' $true
        Draw-Text $g $scene[1] 76 160 408 '#1A1916' $true
        Draw-Text $g $scene[2] 32 164 530 '#6B6860'
        $pen=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#3D8EFF'),5)
        $g.DrawLine($pen,164,625,224,625);$pen.Dispose()
        Save-Art $art ('video/'+$scene[0]+'.png')
    }
    foreach($sceneName in @('00-intro','04-outro')){
        $art=New-Art 1920 1080;$g=$art.Graphics
        $g.DrawImage($logo,640,338,216,216)
        Draw-Text $g 'Zap' 132 901 369 '#1A1916' $true
        Draw-Text $g 'Your files. Anywhere.' 42 744 612 '#6B6860'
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
            Draw-Text $g 'Zap' 33 164 68 '#1A1916' $true
            Draw-Text $g $shot.title 62 88 158 '#1A1916' $true
            Draw-Text $g $shot.caption 26 92 246 '#6B6860'
            $screen=[System.Drawing.Bitmap]::new($rawPath)
            try{
                $crop=[System.Drawing.Rectangle]::new([int]$shot.x,[int]$shot.y,[int]$shot.width,[int]$shot.height)
                $scale=[Math]::Min(904/$shot.width,1480/$shot.height)
                $w=[single]($shot.width*$scale);$h=[single]($shot.height*$scale)
                $dest=[System.Drawing.RectangleF]::new((1080-$w)/2,360,$w,$h)
                $g.DrawImage($screen,$dest,$crop,[System.Drawing.GraphicsUnit]::Pixel)
            }finally{$screen.Dispose()}
            Save-Art $art ('screenshots/'+$shot.output)
        }
    }
}finally{$logo.Dispose();$fonts.Dispose()}
Write-Output 'Rendered branded store composition assets.'
