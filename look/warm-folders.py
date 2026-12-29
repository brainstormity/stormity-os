"""Recolours the standard blue folder icons to the accent colour. usage: warm-folders.py '#RRGGBB' SRCDIR OUTDIR"""
import sys, os, re, colorsys
acc, src, out = sys.argv[1:]
H = colorsys.rgb_to_hls(*[int(acc[i:i+2], 16)/255 for i in (1, 3, 5)])[0]
os.makedirs(out, exist_ok=True)

def warm(m):
    h, l, s = colorsys.rgb_to_hls(*[int(m[1][i:i+2], 16)/255 for i in (0, 2, 4)])
    if s < .15 or not .52 < h < .68: return m[0]
    return '#%02x%02x%02x' % tuple(round(255*x) for x in colorsys.hls_to_rgb(H, max(0, l - .04), min(1, s*1.1)))

for n in os.listdir(src):
    if n.startswith(('folder', 'user-')):
        a = open(os.path.join(src, n)).read(); b = re.sub(r'#([0-9a-fA-F]{6})\b', warm, a)
        if a != b: open(os.path.join(out, n), 'w').write(b)
