#!/usr/bin/env python3
"""Draws all the artwork from code. usage: make-art.py OUTDIR MONTSERRAT_BLACK_OTF [LEFT RIGHT]  (needs Pillow)
Startup screen and logo: a dark and a light half. Wallpapers: one lit horizon."""
import sys, os, re, math
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops
INK,DEEP,WARM,PAPER,ORANGE,BLUE=(0x1c,0x14,0x0f),(0x12,0x0c,0x08),(0x4f,0x2d,0x16),(0xf7,0xf7,0xf6),(0xf2,0x6b,0x21),(0x35,0x7a,0xd1)
HOT=(0xff,0xb0,0x66); PEN=[((0,0),(22,-46)),((34,12),(78,-20)),((46,44),(96,40))]
hx=lambda c:'#%02x%02x%02x'%c
blur=lambda m,r:m.filter(ImageFilter.GaussianBlur(r))
def paint(im,m,c,k=1): im.paste(Image.new('RGB',im.size,c),(0,0),m if k==1 else m.point(lambda v:int(v*k)))
def field(size,f,q=8):   # smooth mask from f(x,y) in 0..1
    W,H=size; s=(W//q,H//q); m=Image.new('L',s); m.putdata([int(255*min(1,max(0,f((x+.5)*q,(y+.5)*q)))) for y in range(s[1]) for x in range(s[0])])
    return m.resize(size,Image.BICUBIC)
def grain(im,a=3):       # hides banding in dark gradients
    n=Image.effect_noise(im.size,a).convert('L'); return ImageChops.add(im,Image.merge('RGB',(n,)*3),1,-128)
def penmask(size,x,y,s,w,ss=3):
    m=Image.new('L',(size[0]*ss,size[1]*ss)); d=ImageDraw.Draw(m); r=w*s*ss/2
    for l in PEN:
        a,b=[((x+px*s)*ss,(y+py*s)*ss) for px,py in l]
        d.line([a,b],fill=255,width=round(2*r)); [d.ellipse([p[0]-r,p[1]-r,p[0]+r,p[1]+r],fill=255) for p in(a,b)]
    return m.resize(size,Image.LANCZOS)
def halves(size,cut,gw,gh):
    W,H=size; im=Image.new('RGB',size,INK)
    paint(im,field(size,lambda x,y:x/cut),DEEP); paint(im,field(size,lambda x,y:(1-math.hypot(x,H-y)/(W*.55))**1.5 if math.hypot(x,H-y)<W*.55 else 0),WARM)
    g2=lambda x,y:.6*math.exp(-3.2*((cut-x)/gw)**2*2)*math.exp(-3.2*((y-H/2)/(gh/2))**2)
    paint(im,field(size,g2),ORANGE); im=grain(im,2); ImageDraw.Draw(im).rectangle([cut,0,W,H],fill=PAPER); return im
def spaced(d,x,y,s,f,c,sp):
    for i,h in enumerate(s): d.text((x,y),h,font=f,fill=c,anchor='ls'); x+=f.getlength(s[i:i+2])-f.getlength(s[i+1:i+2])+sp
    return x-sp
def splash(font,A,B):
    S=(2160,1440); im=halves(S,1386,560,1100); d=ImageDraw.Draw(im); f=ImageFont.truetype(font,150)
    w=spaced(ImageDraw.Draw(Image.new('RGB',(8,8))),0,0,A,f,PAPER,1); spaced(d,1362-w,773,A,f,PAPER,1); spaced(d,1412,773,B,f,INK,1)
    p=Image.new('RGBA',S,BLUE+(0,)); p.putalpha(penmask(S,1658,655,.95,14)); return im,p.crop(p.getbbox()),p.getbbox()
def logo(font,letter):
    S=(512,512); im=halves(S,256,190,400); f=ImageFont.truetype(font,390); m=Image.new('L',S); ImageDraw.Draw(m).text((256,393),letter,font=f,fill=255,anchor='ms')
    l=Image.new('L',S); ImageDraw.Draw(l).rectangle([0,0,255,512],fill=255)
    paint(im,ImageChops.multiply(m,l),PAPER); paint(im,ImageChops.multiply(m,ImageChops.invert(l)),INK); paint(im,penmask(S,408,112,.6,18),BLUE)
    a=Image.new('L',(2048,2048)); ImageDraw.Draw(a).rounded_rectangle([0,0,2047,2047],464,fill=255)
    im=im.convert('RGBA'); im.putalpha(a.resize(S,Image.LANCZOS)); one=Image.new('RGBA',S,PAPER+(0,)); one.putalpha(m); return im,one
def horizon(size,cx,cy,r,light=False):
    W,H=size; top=cy-r
    ring=lambda rad,w,ss=2:(lambda m:(ImageDraw.Draw(m).ellipse([(cx-rad-w/2)*ss,(cy-rad-w/2)*ss,(cx+rad+w/2)*ss,(cy+rad+w/2)*ss],outline=255,width=round(w*ss)),m.resize(size,Image.LANCZOS))[1])(Image.new('L',(W*ss,H*ss)))
    fade=field(size,lambda x,y:math.exp(-((x-cx)/(W*.30))**2)); im=Image.new('RGB',size,PAPER if light else INK)
    if light: im=Image.new('RGB',size,(255,255,255)); paint(im,field(size,lambda x,y:y/top),(0xeb,0xe8,0xe4))
    else: paint(im,field(size,lambda x,y:1-y/(H*.55)),DEEP); paint(im,field(size,lambda x,y:(y/top)**2*math.exp(-((x-cx)/(W*.42))**2)),(0x3a,0x1f,0x0f))
    for o,k in((110,.34),(250,.20),(430,.11)): paint(im,ImageChops.multiply(ring(r+o,2),fade),(0xb9,0xb2,0xaa) if light else ORANGE,min(1,k*(2 if light else 1)))
    paint(im,ImageChops.multiply(blur(ring(r,110),46),fade),ORANGE,.5 if light else .85)
    paint(im,ImageChops.multiply(blur(ring(r,16),9),fade),HOT)
    im=grain(im); disc=Image.new('L',(W*2,H*2)); ImageDraw.Draw(disc).ellipse([(cx-r)*2,(cy-r)*2,(cx+r)*2,(cy+r)*2],fill=255)
    disc=disc.resize(size,Image.LANCZOS); paint(im,disc,(255,255,255) if light else DEEP)
    inner=ImageChops.multiply(ImageChops.multiply(blur(ring(r,110),46),fade),disc); paint(im,inner,ORANGE,.10)
    paint(im,ImageChops.multiply(ring(r,3),fade),(0xff,0xd2,0xa6)); return im
T='<rect width="512" height="512" rx="116" fill="%s"/>'
def icons():
    I,P,O,B,W=map(hx,(INK,PAPER,ORANGE,BLUE,WARM))
    bar=lambda y,x,c:f'<rect x="112" y="{y-13}" width="288" height="26" rx="13" fill="{I}"/><circle cx="{x}" cy="{y}" r="36" fill="{c}" stroke="{P}" stroke-width="12"/>'
    return {'org.gnome.Nautilus':T%P+f'<path d="M104 172a34 34 0 0 1 34-34h82a34 34 0 0 1 26 12l24 28h104a34 34 0 0 1 34 34v60H104z" fill="{O}"/><rect x="104" y="212" width="304" height="170" rx="34" fill="{I}"/>',
     'org.gnome.Console':T%W+f'<path d="M142 174l84 82-84 82" fill="none" stroke="{P}" stroke-width="44" stroke-linecap="round" stroke-linejoin="round"/><path d="M270 346h104" stroke="{O}" stroke-width="44" stroke-linecap="round"/>',
     'org.gnome.Settings':T%P+bar(156,316,O)+bar(256,196,B)+bar(356,286,O)}
if __name__=='__main__':
    O,F=sys.argv[1:3]; A,B=sys.argv[3:5] if len(sys.argv)>4 else ('STORMITY','OS')
    os.makedirs(O+'/icons',exist_ok=True); j=lambda n:os.path.join(O,n)
    im,pen,box=splash(F,A,B); im.save(j('splash.png'),optimize=True); pen.save(j('splash-pen.png')); open(j('splash-pen.pos'),'w').write('%d %d\n'%box[:2])
    a,b=logo(F,A[0]); a.save(j('logo.png'),optimize=True); b.save(j('logo-one-colour.png'),optimize=True)
    for n,b in icons().items(): open(j(f'icons/{n}.svg'),'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">{b}</svg>\n')
    Z=(2160,1440)
    horizon(Z,1080,2909,1958).save(j('wallpaper-dark.png'),optimize=True)
    horizon(Z,1080,2909,1958,True).save(j('wallpaper-light.png'),optimize=True)
    # lock screen: lower, so the line passes between the keypad and the Unlock button
    horizon(Z,1080,3160,1958).save(j('lockscreen.png'),optimize=True)
