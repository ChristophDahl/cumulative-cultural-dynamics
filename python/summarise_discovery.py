def publish(frame,path):
    if globals().get('audit_only',False):
        pd.testing.assert_frame_equal(frame.reset_index(drop=True),pd.read_csv(path),check_dtype=False,atol=1e-10,rtol=1e-10)
    else:
        frame.to_csv(path,index=False)
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.io import loadmat
out=Path(__file__).resolve().parents[1]/'results'/'discovery'
z=loadmat(out/'replay.mat')
count=z['counts'].astype(int)
ex=z['departures'].astype(int)
assert count.shape==ex.shape==(1800,501)
vraw=pd.read_csv(out/'verified_full.csv')
keys=['N','tau','taskID','seed']
m=pd.DataFrame(dict(N=z['sizes'].ravel(),seed=z['seeds'].ravel(),taskID=z['taskID'].ravel(),tau=.6*z['scaffold'].ravel()))
m[['N','taskID','seed']]=m[['N','taskID','seed']].astype(int)
check=vraw.set_index(keys).loc[pd.MultiIndex.from_frame(m[keys])].reset_index()
assert len(check)==len(m)
m['replicate']=check.replicate
m['task']=m.taskID.map({0:'smooth',1:'opaque',2:'strict_sequence'})
r=pd.read_csv(out.parent/'ancestry'/'replicates.csv')
for h in (80,250,500):
    ref=r[(r.rule=='baseline') & (r['T']==h)].set_index(['N','tau','task','seed'])
    idx=pd.MultiIndex.from_frame(m[['N','tau','task','seed']])
    np.testing.assert_allclose(count[:,h]/m.N,ref.loc[idx,'target'],atol=1e-12,rtol=0)
def first(x):
 a=np.flatnonzero(x);return int(a[0]) if a.size else np.nan
def metrics(x,d,N):
 f=first(x>0);a=first(2*x>=N);b=first(10*x>=9*N)
 loss=np.flatnonzero((x[:-1]>0)&(x[1:]==0))+1
 l=loss[0] if loss.size else np.nan
 rec=l+first(x[l:]>0) if np.isfinite(l) else np.nan
 def win(t):return np.isfinite(t) and t<=450
 def rate(t):
  if not win(t):return np.nan
  return d[t+1:t+51].sum()/x[t:t+50].sum()
 return dict(first=f,half=a,ninety=b,firstLoss=l,recovery=rec,losses=len(loss),lagHalf=a-f,lagRecovery=rec-l,
    found80=int(f<=80),found250=int(f<=250),found500=int(f<=500),half500=int(a<=500),ninety500=int(b<=500),
    restrictedFirst=min(500,f),lossByEnd=float(l<=500) if f<=500 else np.nan,
    recoverByEnd=float(rec<=500) if l<=500 else np.nan,
    loss50=float(l<=f+50) if win(f) else np.nan,half50=float(a<=f+50) if win(f) else np.nan,
    recovery50=float(rec<=l+50) if win(l) else np.nan,
    occupancy50=x[f+1:f+51].mean()/N if win(f) else np.nan,
    postHalf50=x[a+1:a+51].mean()/N if win(a) else np.nan,
    stayHalf50=float((2*x[a+1:a+51]>=N).all()) if win(a) else np.nan,
    exitRate50=rate(a),lateFraction=x[451:].mean()/N,
    lateExitRate=d[451:].sum()/x[450:500].sum() if x[450:500].sum() else np.nan)
v=pd.DataFrame([metrics(x,d,N) for x,d,N in zip(count,ex,m.N)])
keys=['N','tau','task'];res=pd.concat([m[keys+['replicate','seed']],v],axis=1)
publish(res,out/'target_replicates.csv')
for col in check.columns[5:]:
 np.testing.assert_allclose(res[col],check[col],rtol=0,atol=1e-12,equal_nan=True)
print('All MATLAB outcomes reproduced.')
agg=res.groupby(keys)[list(v)].mean()
publish(agg.reset_index(),out/'target_means.csv')
s=res.melt(id_vars=keys+['replicate','seed'],var_name='metric').groupby(keys+['metric']).value.agg(['count','mean','median','sem'])
publish(s.reset_index(),out/'target_summary.csv')
rows=[]
for key,g in res.groupby(keys):
 i=g.index; x=count[i];N=int(key[0])
 for t in range(501):
  rows.append([*key,t,(g['first']<=t).mean(),(g.half<=t).mean(),(x[:,t]>0).mean(),x[:,t].mean()/N,(x[:,t]>=N/2).mean()])
publish(pd.DataFrame(rows,columns=keys+['round','everFound','everHalf','present','fraction','atLeastHalf']),out/'curves.csv')
print('Checked 1,800 populations and 501 observations per population.')
