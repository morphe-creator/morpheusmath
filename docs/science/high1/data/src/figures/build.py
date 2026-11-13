# -*- coding: utf-8 -*-
import sys, os, importlib, traceback
sys.path.insert(0, os.path.dirname(__file__))
unit = sys.argv[1]; mods = sys.argv[2].split(','); only = sys.argv[3].split(',') if len(sys.argv) > 3 else None
OUT = f'/workspace/h1s2/figures/{unit}'
import json
reg = json.load(open(os.path.join(os.path.dirname(__file__), f'ids_{unit}.json')))
for m in mods:
    mod = importlib.import_module(m)
    for fn, fid in reg.items():
        if not hasattr(mod, fn): continue
        if only and fn not in only: continue
        try:
            c = mod.__dict__[fn](); c.save(fid, OUT); print('saved', fid)
        except BaseException as e:
            print('FAIL', fid, type(e).__name__, e); traceback.print_exc(limit=2)
