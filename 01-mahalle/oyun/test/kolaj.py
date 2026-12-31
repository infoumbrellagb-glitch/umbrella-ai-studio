import sys
from PIL import Image
S='/tmp/claude-0/s/654907253952/scratchpad/'; o,cols,*n=sys.argv[1:]; cols=int(cols); I=[Image.open(S+x+'.png').convert('RGB').resize((960,443)) for x in n]
W=Image.new('RGB',(960*cols,443*((len(I)+cols-1)//cols)))
for i,m in enumerate(I): W.paste(m,(i%cols*960,i//cols*443))
W.save(S+o+'.png')
