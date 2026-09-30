from pathlib import Path
from PIL import Image, ImageDraw
root=Path(__file__).resolve().parents[1]
# Shared geometry: a file tab, Z transfer stroke, arrow, and speed lines.
points=[(132,80),(189,80),(219,110),(219,137),(439,137),(204,354),(377,354),(377,302),(460,367),(377,432),(377,391),(85,391),(348,173),(139,173),(132,166)]
color='#A49BE8'
bg='#F2EEFF'

def mark(size, inset=0, monochrome=False):
    scale=4
    image=Image.new('RGBA',(size*scale,size*scale))
    draw=ImageDraw.Draw(image)
    def pt(x,y): return ((inset+x/512*(size-2*inset))*scale,(inset+y/512*(size-2*inset))*scale)
    draw.polygon([pt(x,y) for x,y in points],fill='#FFFFFF' if monochrome else color)
    for box in [(77,111,122,127),(52,137,122,153)]:
        draw.rounded_rectangle((*pt(box[0],box[1]),*pt(box[2],box[3])),radius=8/512*(size-2*inset)*scale,fill='#FFFFFF' if monochrome else color)
    return image.resize((size,size),Image.Resampling.LANCZOS)

def icon(size):
    image=Image.new('RGBA',(size,size),bg)
    image.alpha_composite(mark(size,inset=size*.12))
    return image

assets=root/'assets/icons'
mark(1024).save(assets/'zap_logo_mark_transparent.png')
icon(1024).save(assets/'zap_logo.png')
path='M132 80 H189 L219 110 V137 H439 L204 354 H377 V302 L460 367 L377 432 V391 H85 L348 173 H139 L132 166 Z'
shape=f'<path d="{path}" fill="{color}"/><rect x="77" y="111" width="45" height="16" rx="8" fill="{color}"/><rect x="52" y="137" width="70" height="16" rx="8" fill="{color}"/>'
(assets/'zap_logo_mark.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{shape}</svg>\n')
(assets/'zap_logo.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><rect width="512" height="512" rx="112" fill="{bg}"/><g transform="translate(61.44 61.44) scale(.76)">{shape}</g></svg>\n')
for density,legacy,adaptive in [('mdpi',48,108),('hdpi',72,162),('xhdpi',96,216),('xxhdpi',144,324),('xxxhdpi',192,432)]:
    folder=root/f'android/app/src/main/res/mipmap-{density}'
    icon(legacy).save(folder/'ic_launcher.png')
    Image.new('RGBA',(adaptive,adaptive),bg).save(folder/'ic_launcher_background.png')
    mark(adaptive,inset=adaptive*.25).save(folder/'ic_launcher_foreground.png')
    mark(adaptive,inset=adaptive*.25,monochrome=True).save(folder/'ic_launcher_monochrome.png')
# Windows uses a transparent rounded silhouette and multi-resolution ICO.
win=icon(256)
mask=Image.new('L',(1024,1024)); ImageDraw.Draw(mask).rounded_rectangle((0,0,1023,1023),radius=224,fill=255)
win.putalpha(mask.resize((256,256),Image.Resampling.LANCZOS))
win.save(root/'windows/runner/resources/app_icon.ico',sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
print('Generated app PNGs, editable SVGs, Android adaptive/themed/legacy icons, and Windows ICO.')

