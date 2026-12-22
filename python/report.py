"""Check the archived results and regenerate derived tables for MATLAB."""
from pathlib import Path
import runpy
import sys

import numpy
import pandas
from scipy.io import loadmat

here = Path(__file__).resolve().parent
mode = sys.argv[1] if len(sys.argv) > 1 else 'all'
if not __debug__:
    raise RuntimeError('Disable Python optimisation to enable numerical checks.')
if mode not in ('check', 'audit', 'all'):
    raise ValueError(mode)
if mode == 'check':
    print('Python dependencies available.')
else:
    for name in ('check_ancestry', 'summarise_discovery'):
        runpy.run_path(str(here / (name + '.py')), init_globals={'audit_only': mode == 'audit'})
