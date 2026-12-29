import sys, os, json
from PIL import Image, ImageDraw
# usage: sheet.py <name> <Y_OFF> <video_x0> <video_y0> <video_x1> <video_y1> [startFrame] [endFrame] [step] [cols]
name=sys.argv[1]; Y_OFF=float(sys.argv[2]); vx0=float(sys.argv[3]); vy0=float(sys.argv[4]); vx1=float(sys.argv[5]); vy1=float(sys.argv[6])
start=int(sys.argv[7]) if len(sys.argv)>7 else 1
end=int(sys.argv[8]) if len(sys.argv)>8 else 9999
step=int(sys.argv[9]) if len(sys.argv)>9 else 1
cols=int(sys.argv[10]) if len(sys.argv)>10 else 4
d=f'/tmp/mx-nav-main/rec_{name}'
files=sorted(f for f in os.listdir(d) if f.endswith('.png'))
files=[f for f in files if start <= int(f[2:5]) <= end]
files=files[::step]
sc=1206/402.0; nav_left=21.0*sc; sl=360.0*sc/960.0; ctop=639.0
lx0=int(round(nav_left+vx0*sl)); lx1=int(round(nav_left+vx1*sl))
ly0=int(round(ctop+(vy0-Y_OFF)*sl)); ly1=int(round(ctop+(vy1-Y_OFF)*sl))
W=470
thumbs=[]
for f in files:
    im=Image.open(os.path.join(d,f)).convert('RGB').crop((lx0,ly0,lx1,ly1))
    im=im.resize((W,int(im.height*W/im.width)))
    dr=ImageDraw.Draw(im); dr.rectangle((0,0,58,18),fill=(0,0,0)); dr.text((3,2),f[2:5],fill=(255,255,0))
    thumbs.append(im)
if not thumbs: print('no frames'); sys.exit(1)
th=thumbs[0].height; rows=(len(thumbs)+cols-1)//cols
sheet=Image.new('RGB',(W*cols, th*rows),(0,0,0))
for i,t in enumerate(thumbs): sheet.paste(t,((i%cols)*W,(i//cols)*th))
out=f'/tmp/mx-nav-main/sheet_{name}.jpg'
sheet.save(out,quality=88)
print('ok',out,sheet.size,'frames',len(thumbs))
