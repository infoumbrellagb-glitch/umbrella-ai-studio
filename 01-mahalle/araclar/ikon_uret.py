from PIL import Image,ImageDraw,ImageFont,ImageFilter
import numpy as np,os
V=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/'); F=V+'yazi/'
def zemin(w,h):
    y=np.linspace(0,1,h)[:,None];x=np.linspace(-1,1,w)[None]; a=np.zeros((h,w,3)); a[:]=[8,9,14]; g=np.exp(-((x*1.1)**2+((y-.62)*1.9)**2)*2.2)[...,None]; a+=g*np.array([190,96,22]); a+=np.random.default_rng(1).normal(0,3,(h,w,1)); im=Image.fromarray(np.clip(a,0,255).astype('u1')); d=ImageDraw.Draw(im); r=np.random.default_rng(7); x0=0; b=int(h*.74)
    while x0<w:
        q=int(r.integers(int(h*.07),int(h*.15))); t=int(b-r.integers(int(h*.10),int(h*.34))*(1 if abs(x0-w/2)>w*.2 else .55)); d.rectangle([x0,t,x0+q,h],fill=(9,9,12)); 
        for yy in range(t+int(h*.02),b,int(h*.035)):
            for xx in range(x0+int(h*.012),x0+q-int(h*.02),int(h*.03)):
                if r.random()<.28: d.rectangle([xx,yy,xx+int(h*.012),yy+int(h*.018)],fill=(236,170,84))
        if r.random()<.6: d.rectangle([x0+q//3,t-int(h*.03),x0+q//3+int(h*.03),t],fill=(9,9,12))
        x0+=q
    d.rectangle([0,b,w,h],fill=(12,11,13)); return im
def yaz(im,t,f,sz,cy,fill,sp=0):
    fo=ImageFont.truetype(F+f,sz); d=ImageDraw.Draw(im); b=d.textbbox((0,0),t,font=fo); x=(im.width-(b[2]-b[0]))/2-b[0]; y=cy-(b[3]-b[1])/2-b[1]; g=Image.new('L',im.size,0); ImageDraw.Draw(g).text((x,y),t,font=fo,fill=255); im.paste(Image.new('RGB',im.size,(0,0,0)),mask=g.filter(ImageFilter.GaussianBlur(sz/18)).point(lambda v:int(v*.9))); d.text((x,y),t,font=fo,fill=fill)
fs=os.listdir(F); an=next(f for f in fs if 'anton' in f and f.endswith('ttf')); bc=next(f for f in fs if '700' in f and f.endswith('ttf'))
i=zemin(1024,1024); yaz(i,'01',an,620,440,(244,240,230)); yaz(i,'MAHALLE',an,168,866,(238,150,40)); i.save(V+'ikon.png')
s=zemin(1950,900); yaz(s,'01',an,360,360,(244,240,230)); yaz(s,'MAHALLE',an,120,620,(238,150,40)); s.save(V+'acilis.png')
