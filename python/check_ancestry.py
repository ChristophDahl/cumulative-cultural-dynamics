def publish(frame,path):
    if globals().get('audit_only',False):
        pd.testing.assert_frame_equal(frame.reset_index(drop=True),pd.read_csv(path),check_dtype=False,atol=1e-10,rtol=1e-10)
    else:
        frame.to_csv(path,index=False)
from pathlib import Path
import numpy as np
import pandas as pd
import sys
p=Path(__file__).resolve().parents[1]/'results'/'ancestry'
r=pd.read_csv(p/'replicates.csv')
e=pd.read_csv(p/'origins.csv')
c=pd.read_csv(p/'paired_contrasts.csv')
s=pd.read_csv(p/'summary.csv')
k=['task','rule','N','tau','T']
j=k+['replicate','seed']
assert len(r)==7900 and not r.duplicated(j).any() and r.groupby(k).size().eq(100).all()
assert r.drop_duplicates(['task','rule','N','tau','seed']).shape[0]==4300
assert not e.duplicated(j+['variant']).any()
assert (e.birth<=e['T']).all()
ok=e.priorCopyDelay.notna()
assert (e.loc[ok,'copiedSilent']==1).all()
assert (e.loc[ok,'priorCopyDelay']>=2).all()
assert (e.loc[ok,'firstDelay']<=e.loc[ok,'priorCopyDelay']).all()
assert (e.loc[ok,'priorCopyDelay']+e.loc[ok,'birth']<=e.loc[ok,'T']).all()
e['unresolved']=~ok & e.stillSilent.eq(1)
a=e.groupby(j).agg(hiddenBirths=('variant','size'),hiddenCopied=('copiedSilent','sum'),copiedThenExpressed=('priorCopyDelay','count'),meanDelay=('priorCopyDelay','mean'),expressed=('firstDelay','count'),unresolved=('unresolved','sum'))
x=r.set_index(j)
assert a.index.isin(x.index).all()
for col in a:
 z=a[col].reindex(x.index)
 if col!='meanDelay': z=z.fillna(0)
 np.testing.assert_allclose(z,x[col],atol=1e-10)
for col,n,d in [('successFraction','copiedThenExpressed','hiddenBirths'),('copyFraction','hiddenCopied','hiddenBirths'),('successGivenCopy','copiedThenExpressed','hiddenCopied'),('slotFraction','previouslyCopiedSlots','newPrefixSlots')]:
 np.testing.assert_allclose(x[col],x[n]/x[d],atol=1e-10)
for g in ['bestM','bestQ','uniqueSeq','all']:
 assert (r[g+'_record']<=r[g+'_functional']+1e-10).all()
 assert (r[g+'_social']<=r[g+'_functional']+1e-10).all()
 d=r[r.task.isin(['smooth','opaque','quadratic'])]
 np.testing.assert_allclose(d[g+'_functional'],d[g+'_structural'])
z=r.melt(id_vars=j,var_name='metric').groupby(k+['metric']).value.agg(['count','mean','sem']).sort_index()
y=s.set_index(k+['metric']).sort_index()
assert z.index.equals(y.index)
np.testing.assert_allclose(y[['n','mean','se']],z,atol=1e-9)
b=r[(r.N==30)&(r['T']==80)].set_index(['tau','task','rule','seed']).sort_index()
for t in c.itertuples():
 def v(task,rule='baseline',m=t.metric):
  return b.loc[(t.tau,task,rule),m]
 if t.task=='factorial':
  l=v('prefix')-v('smooth');q=v('strict_sequence')-v('quadratic')
  h={'interaction':q-l,'prefix_minus_component_linear':l,'prefix_minus_component_quadratic':q}[t.contrast]
 elif t.contrast=='structural_minus_functional':
  h=v(t.task,m=t.metric+'_structural')-v(t.task,m=t.metric+'_functional')
 else:
  f,g=t.contrast.split('_minus_')
  h=v(t.task,'baseline' if f=='social' else f)-v(t.task,g)
 m=h.mean();se=h.sem()
 np.testing.assert_allclose([len(h),m,se,m-1.96*se,m+1.96*se],[t.n,t.mean,t.se,t.lo95,t.hi95],atol=1e-9)
print('Verified',len(e),'origin records,',len(y),'summary rows and',len(c),'paired contrasts.')
# Restrict to the same early origins at all three horizons.
d=e.query("N==30 and task=='strict_sequence' and rule=='baseline' and birth<=80").copy()
index=['tau','seed','variant','birth','position']
assert d.groupby(index).size().eq(3).all()
d['event']=d.priorCopyDelay.notna()
assert d.pivot(index=index,columns='T',values='event').astype(int).diff(axis=1).iloc[:,1:].ge(0).all().all()
f=d.groupby(['tau','T','seed']).event.agg(['size','sum','mean']).reset_index()
publish(f,p/'early_origins.csv')
print(f.groupby(['tau','T']).agg({'size':'sum','sum':'sum','mean':'mean'}))
