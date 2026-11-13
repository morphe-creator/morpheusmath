import sys, importlib
OUT=sys.argv[0] and __import__('os').environ.get('OUT','/workspace/m1s/fig/out')
mods=sys.argv[1]; ids=sys.argv[2:]
m=importlib.import_module(mods)
for k,f in m.FIGS.items():
    if ids and k not in ids: continue
    c=f(); c.save(k,OUT); print('ok',k)
