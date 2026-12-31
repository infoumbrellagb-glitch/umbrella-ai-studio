"""Replikleri seslendirir (Piper Türkçe + Supertonic 3 sesleri, sherpa-onnx; 8 erkek + 5 kadın temel ses).
Kullanıcı kaydı varsa (materyal/ses/<kimlik>/<replik no>.wav|mp3|m4a|ogg) yapay ses yerine o kullanılır.
Eski not: (Piper Türkçe sesleri, sherpa-onnx) + WORLD ile karakter tonu/formantı + dudak verisi.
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
        if a[0]=='s' and a[1:].isdigit():
            if 's' not in _m:
                d=glob.glob(T+'sherpa-onnx-supertonic-3*/')[0]; _m['s']=s.OfflineTts(s.OfflineTtsConfig(model=s.OfflineTtsModelConfig(supertonic=s.OfflineTtsSupertonicModelConfig(duration_predictor=d+'duration_predictor.int8.onnx',text_encoder=d+'text_encoder.int8.onnx',vector_estimator=d+'vector_estimator.int8.onnx',vocoder=d+'vocoder.int8.onnx',tts_json=d+'tts.json',unicode_indexer=d+'unicode_indexer.bin',voice_style=d+'voice.bin'),num_threads=1)))
            return _m['s']
        d=T+f'vits-piper-tr_TR-{a}-medium/'; o=glob.glob(d+'*.onnx')[0]
        _m[a]=s.OfflineTts(s.OfflineTtsConfig(model=s.OfflineTtsModelConfig(vits=s.OfflineTtsVitsModelConfig(model=o,tokens=d+'tokens.txt',data_dir=d+'espeak-ng-data',noise_scale=.72,noise_scale_w=.85),num_threads=1)))
    return _m[a]
MAT=K+'/../materyal/ses/'
def kayit(i):
    for u in('wav','mp3','m4a','ogg','aac'):
        f=f"{MAT}{rep[i]['k']}/{i}.{u}"
        if os.path.exists(f): return f
def anahtar(i):
    r=rep[i]; s=kisi[r['k']]['ses']; f=kayit(i); return hashlib.md5(json.dumps([6,r['m'],r.get('d',''),s,hashlib.md5(open(f,'rb').read()).hexdigest() if f else '']).encode()).hexdigest()[:16]
def temel(m,metin,hiz):
    import sherpa_onnx as s
    if m[0]=='s' and m[1:].isdigit(): g=s.GenerationConfig(); g.sid=int(m[1:]); g.speed=float(hiz*1.05); g.num_steps=10; g.extra={'lang':'tr'}; a=model(m).generate(metin,g)
    else: a=model(m).generate(metin,sid=0,speed=hiz)
    x=np.array(a.samples,dtype=np.float64); fs=a.sample_rate
    if fs>24000:
        from scipy.signal import resample_poly
        x=np.ascontiguousarray(resample_poly(x,1,2)); fs//=2
    return x,fs
def yap(i):
    r=rep[i]; h=anahtar(i); y=ON+h
    if os.path.exists(y+'.ogg') and os.path.exists(y+'.agz'): return h
    import pyworld as pw, soundfile as sf
    m,p,hz,fm=kisi[r['k']]['ses']; hz0,pe,oy,kz=DUY[r.get('d','')]; f=kayit(i)
    if f:
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f,'-ac','1','-ar','22050',y+'.g.wav'],check=True); x,fs=sf.read(y+'.g.wav',dtype='float64'); os.remove(y+'.g.wav'); return bitir(y,x,fs,kz,h)
    x,fs=temel(m,r['m'],hz*hz0)
    f0,t=pw.harvest(x,fs,f0_floor=65,f0_ceil=420,frame_period=5); sp=pw.cheaptrick(x,f0,t,fs); ap=pw.d4c(x,f0,t,fs)
    v=f0>0; md=np.exp(np.mean(np.log(f0[v]))) if v.any() else 120; hedef=md*p*pe; f1=np.where(v,hedef*(np.maximum(f0,1)/md)**(oy*1.05),0.)
    fo=p**.35/fm; n=sp.shape[1]; q=np.clip(np.arange(n)/fo,0,n-1); i0=q.astype(int); i1=np.minimum(i0+1,n-1); w=q-i0 # fm>1: daha iri gövde (alçak formant)
    sp2=np.exp(np.log(sp[:,i0]+1e-16)*(1-w)+np.log(sp[:,i1]+1e-16)*w)
    return bitir(y,pw.synthesize(f1.copy(),np.ascontiguousarray(sp2),np.ascontiguousarray(ap),fs,5.0),fs,kz,h)
def bitir(y,yy,fs,kz,h):
    import soundfile as sf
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
    if s and s[0]=='-liste': # kayıt yapacaklar için replik listesi
        import csv; os.makedirs(MAT,exist_ok=True); w=csv.writer(open(MAT+'replik_listesi.csv','w',encoding='utf-8-sig',newline=''),delimiter=';'); w.writerow(['Klasör','Dosya adı','Karakter','Duygu','Söz','Kayıt geldi mi']); [w.writerow([rep[i]['k'],i+'.wav',kisi[rep[i]['k']]['ad'],rep[i].get('d',''),rep[i]['m'],'evet' if kayit(i) else 'hayır']) for i in sorted(rep,key=lambda i:rep[i]['k'])]; sys.exit()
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
