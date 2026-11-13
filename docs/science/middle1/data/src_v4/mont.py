import sys,os
from PIL import Image
ids=sys.argv[2:]; out=sys.argv[1]
ims=[Image.open(f"{os.environ.get('MD','out')}/{i}.png").resize((800,600)) for i in ids]
cols=2 if len(ims)>1 else 1; rows=(len(ims)+cols-1)//cols
s=Image.new('RGB',(800*cols+10*(cols-1),600*rows+10*(rows-1)),(120,120,120))
for k,im in enumerate(ims): s.paste(im,((k%cols)*810,(k//cols)*610))
s.save(out)
