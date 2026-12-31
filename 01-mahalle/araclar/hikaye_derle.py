"""Hikâye metinlerini (araclar/hikaye/*.txt) oyunun JSON dosyalarına çevirir.
Biçim:
@ id | Ad | sezon=1 | odul=300 | veren=huseyin | kilit=3
adim argüman | anahtar=değer ...
  kisi(duygu): söz
  ? Seçenek => Savaş'ın sözü {sadakat kerem 5; karar k iyi}
  > kisi(duygu): seçenek sonrası söz
"""
import re,json,glob,os,sys
K=os.path.dirname(os.path.abspath(__file__)); V=K+'/../oyun/varliklar/veri/'
SZ={1:'Mahalle',2:'Karanlık Sokaklar',3:'Dört Duvar',4:'Düşman İçimizde',5:'Bedel',6:'Son Mahalle'}
kisi=json.load(open(V+'karakterler.json')); nok=json.load(open(K+'/../oyun/varliklar/dunya/dunya.json'))['noktalar']; oy=json.load(open(K+'/../oyun/varliklar/dunya/dunya.json'))['oturma']
rep={}; G={}; ana=[]; yan=[]; hata=[]; DUY={'','mutlu','uzgun','kizgin','korkmus','yorgun','heyecan','supheli'}
ADIM={'konus','ara','git','bin','dusman','dovus','topla','bekle','koru','saat','hava','ekip','dagit','kac','takip','para','silah','esya','mesaj','arac','isinla','bildir','iliski','mapus','katil'}
def soz(k,m,d,onek):
    if k not in kisi: hata.append(f'{onek}: kişi yok {k}')
    if d not in DUY: hata.append(f'{onek}: duygu {d}')
    i=f'{onek}_{len(rep)}'; rep[i]={'k':k,'m':m}
    if d: rep[i]['d']=d
    return i
def etki(s,o):
    r=[]
    for q in s.split(';'):
        p=q.split()
        if not p: continue
        if p[0] not in('sadakat','itibar','karar','para','silah','esya','ekip','iliski'): hata.append(f'{o}: etki {q}')
        if p[0] in('iliski','sadakat','ekip'):
            for z in(p[1:3] if p[0]=='iliski' else p[1:2]): z in kisi or hata.append(f'{o}: etki kişi {z}')
        r.append(p)
    return r
def deger(v):
    try: return int(v)
    except ValueError:
        try: return float(v)
        except ValueError: return v
def satirlar(L,o):
    out=[]; sec=None
    for l in L:
        l=l.strip()
        m=re.match(r'^\? (.+?) => (.*?)\s*(?:\{(.*)\})?$',l)
        if m:
            if sec is None: sec=[]; out.append({'sec':sec})
            c={'m':m[1],'e':etki(m[3] or '',o),'s':[]}
            if m[2]: c['r']=soz('savas',m[2],'',o)
            sec.append(c); continue
        if not l.startswith('>'): sec=None
        m=re.match(r'^(>)?\s*(\w+)(?:\((\w+)\))?: (.+)$',l)
        if not m: hata.append(f'{o}: satır {l}'); continue
        s={'k':m[2],'r':soz(m[2],m[4],m[3] or '',o)}
        if m[3]: s['d']=m[3]
        (sec[-1]['s'] if m[1] else out).append(s)
    return out
def oku(yol):
    g=None; a=None; dl=[]
    def bit():
        nonlocal dl
        if a is not None and dl: a['satir']=satirlar(dl,g['id'])
        dl=[]
    for l in open(yol):
        l=l.rstrip('\n')
        if not l.strip() or l.startswith('#'): continue
        if l.startswith('@'):
            bit(); p=[x.strip() for x in l[1:].split('|')]; g={'id':p[0],'ad':p[1],'adim':[],'tur':'yan' if 'veren=' in l else 'ana'}; a=None
            for q in p[2:]: k,v=q.split('=',1); g[k]=deger(v)
            if g['tur']=='ana': g['sezon_ad']=SZ[g['sezon']]; ana.append(g['id'])
            else: yan.append(g['id']); g.get('veren') in kisi or hata.append(g['id']+' veren')
            if g['id'] in G: hata.append('çift '+g['id'])
            G[g['id']]=g; continue
        if l[0]==' ': dl.append(l); continue
        bit(); p=[x.strip() for x in l.split('|')]; q=p[0].split(); a={'t':q[0]}
        if q[0] not in ADIM: hata.append(f"{g['id']}: adım {q[0]}")
        ar=[]
        for x in q[1:]:
            if x[0]=='@': a['yer']=x[1:].replace('~',' ')
            else: ar.append(x)
        t=q[0]
        if t in('konus','ekip','dagit'): a['kim']=ar[0].split(','); [hata.append(f"{g['id']}: kişi {k}") for k in a['kim'] if k not in kisi]
        elif t in('ara','dovus','mesaj'): a['kim']=ar[0]; ar[0] in kisi or hata.append('kişi '+ar[0])
        elif t=='dusman': a['sayi']=int(ar[0])
        elif t in('bekle','koru'): a['sure']=int(ar[0])
        elif t in('saat','hava','para','silah','esya','kac'): a['v']=deger(ar[0]) if ar else 2
        elif t=='arac': a['tip']=ar[0]
        elif t=='iliski': a['e']=[['iliski']+ar]; [hata.append(f"{g['id']}: kişi {z}") for z in ar[:2] if z not in kisi]
        elif t=='mapus': a['v']=int(ar[0])
        elif t=='katil': a['kim']=ar[0]
        for x in p[1:]:
            k,v=x.split('=',1)
            if k in('silah','tip') and t=='dusman': a[k]=[('' if z=='yok' else z) for z in v.split(',')]
            elif k in('kal','koru'): a[k]=v.split(',')
            elif k=='kosul': a[k]=v.split(':')
            elif k=='ofs': a[k]=[float(z) for z in v.split(',')]
            elif k=='ver': a[k]=etki(v,g['id'])
            else: a[k]=deger(v)
        if 'yer' in a and a['yer'] not in nok: hata.append(f"{g['id']}: yer {a['yer']}")
        if t in('dusman','dovus','git','topla','isinla','arac') and 'yer' not in a: hata.append(f"{g['id']}: {t} yersiz")
        g['adim'].append(a)
    bit()
for f in sorted(glob.glob(K+'/hikaye/[sy]*.txt')): oku(f)
for i in G:
    for a in G[i]['adim']:
        if a['t'] in('konus','ara') and not a.get('satir'): hata.append(i+': boş konuşma')
# günlük replikler
gun={}; k=None
for f in sorted(glob.glob(K+'/hikaye/gunluk*.txt')):
    for l in open(f):
        l=l.strip()
        if not l or l[0]=='#': continue
        if l[0]=='@': k=l[1:].strip(); gun.setdefault(k,{}); continue
        t,m=l.split(':',1); t=t.strip(); i=f'gn_{k}_{t}_{len(gun[k].get(t,[]))}'; sp={'dusman':'dusman1','kadin':'kadin1','polis':'okan','sivil':'sivil1'}.get(k,k); rep[i]={'k':sp,'m':m.strip()}; gun[k].setdefault(t,[]).append(i)
for x in hata: print('HATA',x)
if '-k' in sys.argv or not hata:
    w=lambda n,o: json.dump(o,open(V+n,'w'),ensure_ascii=False,separators=(',',':'))
    w('gorevler.json',{'gorevler':G,'ana':ana,'yan':yan}); w('replikler.json',rep); w('gunluk.json',gun)
print('ana',len(ana),'yan',len(yan),'replik',len(rep),'sözcük',sum(len(r['m'].split()) for r in rep.values()),'günlük',{k:sum(map(len,v.values())) for k,v in gun.items()})
sys.exit(1 if hata else 0)
