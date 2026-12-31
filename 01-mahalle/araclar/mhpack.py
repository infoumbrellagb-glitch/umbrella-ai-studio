import gzip,json,struct,numpy as np
R='/home/user/tools/npm/ara3d-data/assets/'
T={'Uint32Array':'u4','Uint16Array':'u2','Uint8Array':'u1','Float32Array':'f4'}
def load(f):
    d=gzip.open(R+f).read(); n=struct.unpack('<I',d[4:8])[0]; h=json.loads(d[8:8+n])
    return h['meta'],{a['name']:np.frombuffer(d,T[a['type']],a['length'],8+n+a['offset']) for a in h['arrays']}
