# usage: test-touch.py tap X Y | swipe X1 Y1 X2 Y2 [ms]   (fractions 0..1 of the panel, unrotated)
import sys,time,libevdev as L
from libevdev import EV_ABS as A, EV_KEY as K, EV_SYN as S, InputEvent as I
d=L.Device(); d.name='surface-test-touch'; W,H=2160,1440
d.enable(L.INPUT_PROP_DIRECT); d.enable(K.BTN_TOUCH)
for c,m,r in ((A.ABS_X,W,9),(A.ABS_Y,H,9),(A.ABS_MT_POSITION_X,W,9),(A.ABS_MT_POSITION_Y,H,9),(A.ABS_MT_SLOT,9,0),(A.ABS_MT_TRACKING_ID,65535,0)):
    d.enable(c,L.InputAbsInfo(minimum=0,maximum=m,resolution=r))
u=d.create_uinput_device(); time.sleep(1.5)
def pos(x,y,new=False):
    x,y=int(x*W),int(y*H); e=[I(A.ABS_MT_SLOT,0)]
    if new: e+=[I(A.ABS_MT_TRACKING_ID,1),I(K.BTN_TOUCH,1)]
    u.send_events(e+[I(A.ABS_MT_POSITION_X,x),I(A.ABS_MT_POSITION_Y,y),I(A.ABS_X,x),I(A.ABS_Y,y),I(S.SYN_REPORT,0)])
def up(): u.send_events([I(A.ABS_MT_TRACKING_ID,-1),I(K.BTN_TOUCH,0),I(S.SYN_REPORT,0)])
a=[float(v) for v in sys.argv[2:]]
pos(a[0],a[1],True)
if sys.argv[1]=='tap': time.sleep(.08)
else:
    n=25; ms=a[4] if len(a)>4 else 300
    for i in range(1,n+1): time.sleep(ms/1000/n); pos(a[0]+(a[2]-a[0])*i/n,a[1]+(a[3]-a[1])*i/n)
up(); time.sleep(.5)
