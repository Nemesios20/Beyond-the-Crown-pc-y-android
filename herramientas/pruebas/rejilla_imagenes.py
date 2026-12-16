import sys,glob
from PIL import Image
fs=sorted(glob.glob(sys.argv[1])); cols=int(sys.argv[3]) if len(sys.argv)>3 else 3
ims=[Image.open(f) for f in fs]; W=max(i.width for i in ims); H=max(i.height for i in ims)
g=Image.new('RGB',(W*cols,H*((len(ims)+cols-1)//cols)),(255,0,255))
for k,i in enumerate(ims): g.paste(i,((k%cols)*W,(k//cols)*H))
g.save(sys.argv[2]); print(fs)
