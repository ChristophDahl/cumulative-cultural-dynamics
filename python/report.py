from pathlib import Path
import sys
import runpy
import numpy, pandas, scipy, matplotlib, PIL
matplotlib.use('Agg')
here=Path(__file__).resolve().parent
mode=sys.argv[1] if len(sys.argv)>1 else 'all'
if not __debug__: raise RuntimeError('Disable Python optimisation to enable numerical checks.')
if mode not in ('check','audit','all'): raise ValueError(mode)
if mode=='check':
    print('Python dependencies available.')
else:
    for name in ['check_ancestry','summarise_discovery'] + (['plot_discovery','plot_ancestry'] if mode=='all' else []):
        runpy.run_path(str(here/(name+'.py')),init_globals={'audit_only':mode=='audit'})
