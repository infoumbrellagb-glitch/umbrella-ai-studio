"""Sokak lambalarının yere/duvara düşen ışığını tek dokuya pişirir (dünya xz -> parlaklık)."""
import json,numpy as np,os
from PIL import Image
from scipy.ndimage import gaussian_filter
V=os.path.dirname(os.path.abspath(__file__))+'/../oyun/varliklar/dunya/'; J=json.load(open(V+'dunya.json')); N=1024; S=760/N
z,x=np.mgrid[0:N,0:N]; X=x*S-380+S/2; Z=z*S-380+S/2; E=np.zeros((N,N))
def ek(px,py,pz,g,rm):
    i0,i1=[int(np.clip((q+380)/S,0,N)) for q in(px-rm,px+rm)]; j0,j1=[int(np.clip((q+380)/S,0,N)) for q in(pz-rm,pz+rm)]
    r2=(X[j0:j1,i0:i1]-px)**2+(Z[j0:j1,i0:i1]-pz)**2; E[j0:j1,i0:i1]+=g*py**3/(r2+py*py)**1.5*np.clip(1-r2/rm**2,0,1)
for l in J['lambalar']: ek(l[0],l[1]*.85,l[2],1.,26)
for l in J['isiklar']:
    if l[5]!='ic': ek(l[0],max(2.2,min(l[1],4)),l[2],.8*float(l[3]),float(l[4])*1.6)
h=np.array(Image.open(V+'harita.png').convert('RGB').resize((N,N),Image.BILINEAR)).astype(int); bina=(np.abs(h-[74,80,84]).sum(2)<16)|(np.abs(h-[176,128,54]).sum(2)<40)
W=np.clip(E*gaussian_filter((~bina).astype(float),.6)/1.6,0,1); Image.fromarray((W*255).astype(np.uint8)).save(V+'doku/lamba.png')
