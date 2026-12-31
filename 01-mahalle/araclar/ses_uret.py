"""Replikleri seslendirir (Piper Türkçe sesleri, sherpa-onnx) + WORLD ile karakter tonu/formantı + dudak verisi.
Önbellek: /home/user/tools/tts/onbellek  Çıktı: oyun/varliklar/ses/replik/*.ogg, agiz.json, agiz.bin"""
import json,os,sys,hashlib,subprocess,glob,numpy as np,re
from multiprocessing import Pool
K=os.path.dirname(os.path.abspath(__file__)); V=K+'/../oyun/varliklar/'; T=os.environ.get('TTS','/home/user/tools/tts/'); ON=T+'onbellek/'; os.makedirs(ON,exist_ok=True); OUT=V+'ses/replik/'
kisi=json.load(open(V+'veri/karakterler.json')); rep=json.load(open(V+'veri/replikler.json'))
# duygu -> (hız, perde, perde oynaklığı, kazanç)
DUY={'':(1,1,1,1),'mutlu':(1.05,1.05,1.2,1),'uzgun':(.9,.95,.8,.85),'kizgin':(1.08,1.06,1.3,1.2),'korkmus':(1.14,1.1,1.25,1),'yorgun':(.88,.94,.75,.85),'heyecan':(1.12,1.08,1.25,1.05),'supheli':(.94,.97,.9,.95)}
_m={}
def model(a):
    if a not in _m:
        import sherpa_onnx as s
        d=T+f'vits-piper-tr_TR-{a}-medium/'; o=glob.glob(d+'*.onnx')[0]
        _m[a]=s.OfflineTts(s.OfflineTtsConfig(model=s.OfflineTtsModelConfig(vits=s.OfflineTtsVitsModelConfig(model=o,tokens=d+'tokens.txt',data_dir=d+'espeak-ng-data',noise_scale=.72,noise_scale_w=.85),num_threads=1)))
    return _m[a]
def anahtar(i):
    r=rep[i]; s=kisi[r['k']]['ses']; return hashlib.md5(json.dumps([4,r['m'],r.get('d',''),s]).encode()).hexdigest()[:16]
def yap(i):
    r=rep[i]; h=anahtar(i); y=ON+h
    if os.path.exists(y+'.ogg') and os.path.exists(y+'.agz'): return h
    import pyworld as pw, soundfile as sf
    m,p,hz=kisi[r['k']]['ses']; kad=m=='kadin'; hz0,pe,oy,kz=DUY[r.get('d','')]
    a=model('fahrettin' if kad else m).generate(r['m'],sid=0,speed=hz*hz0*(1.0 if not kad else 1.0)); x=np.array(a.samples,dtype=np.float64); fs=a.sample_rate
    f0,t=pw.harvest(x,fs,f0_floor=65,f0_ceil=420,frame_period=5); sp=pw.cheaptrick(x,f0,t,fs); ap=pw.d4c(x,f0,t,fs)
    v=f0>0; md=np.exp(np.mean(np.log(f0[v]))) if v.any() else 120
    hedef=md*p*pe if not kad else 205*p*pe; f1=np.where(v,hedef*(np.maximum(f0,1)/md)**(oy*(1.12 if kad else 1.05)),0.)
    fo=(1.165*p**.3) if kad else p**.45; n=sp.shape[1]; q=np.clip(np.arange(n)/fo,0,n-1); i0=q.astype(int); i1=np.minimum(i0+1,n-1); w=q-i0
    sp2=np.exp(np.log(sp[:,i0]+1e-16)*(1-w)+np.log(sp[:,i1]+1e-16)*w)
    if kad: ap=np.clip(ap*1.0+.02,0,1)
    yy=pw.synthesize(f1.copy(),np.ascontiguousarray(sp2),np.ascontiguousarray(ap),fs,5.0)
    # kırp + ses düzeyi
    e=np.convolve(yy**2,np.ones(400)/400,'same'); ix=np.where(e>e.max()*2e-4)[0]; yy=yy[max(0,ix[0]-600):ix[-1]+1800]
    rms=np.sqrt(np.mean(yy[np.abs(yy)>.01]**2)); yy=np.tanh(yy*(.13*kz/rms)*1.05)*.95; yy[:200]*=np.linspace(0,1,200); yy[-400:]*=np.linspace(1,0,400)
    sf.write(y+'.wav',yy,fs); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',y+'.wav','-c:a','libvorbis','-q:a','2',y+'.ogg'],check=True); os.remove(y+'.wav')
    # dudak: 25 Hz x (ağız açıklığı, geniş, yuvarlak)
    H=fs//25; N=1024; fr=[]; F=np.fft.rfftfreq(N,1/fs); wn=np.hanning(N)
    for k in range(0,len(yy)-N,H):
        S=np.abs(np.fft.rfft(yy[k:k+N]*wn))**2; b=lambda a,c: S[(F>=a)&(F<c)].sum()
        ac=np.sqrt(b(250,3500)); al=b(250,900); or_=b(900,1700); yk=b(1700,3200); fr.append((ac,yk/(al+or_+yk+1e-9),al/(al+or_+yk+1e-9)))
    fr=np.array(fr or [(0,0,0)]); g=fr[:,0]/(np.percentile(fr[:,0],93)+1e-9); g=np.clip(g,0,1)**.7; g=np.convolve(g,[.2,.6,.2],'same')
    gn=np.clip((fr[:,1]-.05)*5,0,1)*(g>.1)*np.clip(g*1.5,0,1); yv=np.clip((fr[:,2]-.80)*5,0,1)*(g>.1)*(1-gn)
    open(y+'.agz','wb').write((np.stack([g,gn,yv],1)*255).astype(np.uint8).tobytes()); return h
if __name__=='__main__':
    L=sorted(rep,key=lambda i:kisi[rep[i]['k']]['ses'][0]); s=sys.argv[1:]; 
    if s and s[0]=='-n': L=L[::max(1,len(L)//int(s[1]))]
    with Pool(os.cpu_count()) as p:
        H={}
        for n,(i,h) in enumerate(zip(L,p.imap(yap,L,chunksize=4))):
            H[i]=h
            if n%200==0: print(n,'/',len(L),flush=True)
    os.makedirs(OUT,exist_ok=True); var={f[:-4] for f in os.listdir(OUT) if f.endswith('.ogg')}
    for f in var-set(H): os.remove(OUT+f+'.ogg'); os.path.exists(OUT+f+'.ogg.import') and os.remove(OUT+f+'.ogg.import')
    import shutil; ix={}; bn=bytearray(); top=0
    for i,h in H.items():
        a=OUT+i+'.ogg'
        if not os.path.exists(a) or os.path.getsize(a)!=os.path.getsize(ON+h+'.ogg') or open(a,'rb').read()!=open(ON+h+'.ogg','rb').read(): shutil.copy(ON+h+'.ogg',a)
        d=open(ON+h+'.agz','rb').read(); ix[i]=[len(bn),len(d)]; bn+=d; top+=len(d)/75
    json.dump(ix,open(V+'ses/agiz.json','w'),separators=(',',':')); open(V+'ses/agiz.bin','wb').write(bn)
    print('replik',len(H),'dakika',round(top/60,1),'MB',round(sum(os.path.getsize(OUT+f) for f in os.listdir(OUT) if f.endswith('.ogg'))/1e6,1))
