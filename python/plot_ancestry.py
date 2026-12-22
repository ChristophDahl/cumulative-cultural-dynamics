"""Run after check_ancestry.py. Regenerate figures from the supplied MATLAB CSV files."""
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np,pandas as pd,sys
from PIL import Image
p=Path(__file__).resolve().parents[1]/'results'/'ancestry'
out=Path(__file__).resolve().parents[1]/'figures'/'manuscript';out.mkdir(exist_ok=True)
r=pd.read_csv(p/'replicates.csv')
s=r.query("N==30 and rule=='baseline' and task=='strict_sequence'")
base=r[(r.N==30)&(r['T']==80)]
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.linewidth':.7,'axes.titleweight':'bold','axes.titlepad':10,'axes.titlesize':11,'axes.labelsize':10,'xtick.labelsize':9,'ytick.labelsize':9,'pdf.fonttype':42,'ps.fonttype':42,'axes.axisbelow':True})
cols=['#20669b','#b75219','#24816a']
def init():
 f,axs=plt.subplots(2,2,figsize=(8.8,6.4));f.subplots_adjust(top=.93,bottom=.17,left=.1,right=.975,hspace=.59,wspace=.33)
 for a in axs.flat:a.grid(axis='y',color='#dfe4e8',lw=.65)
 return f,axs.ravel()
def finish(f,name,labels,markers=['o','s'],lines=False):
 h=[plt.Line2D([],[],color=cols[i],marker=m,ls='-' if lines else 'none',markersize=6) for i,m in enumerate(markers)]
 f.legend(h,labels,ncol=len(labels),loc='lower center',bbox_to_anchor=(.52,.012),frameon=False)
 for ext in ['pdf','eps','png']:f.savefig(out/(name+'.'+ext),dpi=350)
 Image.open(out/(name+'.png')).convert('RGB').save(out/(name+'.tif'),compression='tiff_lzw',dpi=(350,350))
 plt.close(f)
def dot(a,groups,ticks,title,label,lim,mul=1,connect=False):
 for i,t in enumerate([0,.6]):
  x=np.arange(len(groups))+(-.065 if i==0 else .065)
  data=[v.loc[g.tau==t].dropna()*mul for g,v in groups]
  a.errorbar(x,[z.mean() for z in data],yerr=[1.96*z.sem() for z in data],color=cols[i],fmt=['o','s'][i],ms=5,lw=1.25,ls='-' if connect else 'none',capsize=0)
 a.set_xticks(np.arange(len(groups)),ticks);a.set_xlim(-.42,len(groups)-.58);a.set_ylim(*lim);a.set_ylabel(label);a.set_title(title,loc='left')
labs=['No scaffolding','Scaffolding']
f,ax=init()
for a,key,title,lim in [(ax[0],'copyFraction','A   Copied before contributing',(0,65)),(ax[1],'successGivenCopy','B   Later use of copied actions',(0,8)),(ax[2],'slotFraction','C   Contribution to prefix growth',(0,10))]:
 gs=[s[s['T']==t] for t in [80,250,500]]
 dot(a,[(g,g[key]) for g in gs],['80','250','500'],title,{'copyFraction':'% of new silent actions','successGivenCopy':'% of copied silent actions','slotFraction':'% of prefix gains'}[key],lim,100)
 a.set_xlabel('Observation round')
d=pd.read_csv(p/'origins.csv').query("N==30 and task=='strict_sequence' and rule=='baseline' and birth<=80")
d=d[d['T']==500]
for i,t in enumerate([0,.6]):
 g=d[d.tau==t]
 events=(g.birth+g.priorCopyDelay).dropna().astype(int)
 ax[3].step(range(501),np.bincount(events,minlength=501).cumsum(),where='post',color=cols[i],ls=['-','--'][i],lw=1.6)
 ax[3].text(483,len(events)+2,str(len(events)),color=cols[i],ha='right',weight='bold')
ax[3].set(xlim=(0,500),ylim=(0,57),xticks=[0,80,250,500],xlabel='Update round',ylabel='Cumulative count')
ax[3].set_title('D   Early actions used after copying',loc='left')
finish(f,'Fig6',labs)
f,ax=init()
g=s[s['T']==80]
for a,group,title in zip(ax,['all','uniqueSeq','bestQ','bestM'],['A   All individuals','B   Equal weight per distinct sequence','C   Highest payoff','D   Highest component accuracy']):
 dot(a,[(g,g[group+'_'+k]) for k in ['structural','functional','record','social']],['Structural','Functional','Record','Social'],title,'Mean count per lineage',(0,4))
finish(f,'S6_fig',labs)
f,ax=init()
for a,k,title in zip(ax[:3],['accuracy','prefix','target'],['A   Correct components','B   Correct initial prefix','C   Exact solution']):
 gs=[base[(base.task==task)&(base.rule=='baseline')] for task in ['smooth','quadratic','prefix','strict_sequence']]
 dot(a,[(g,g[k]) for g in gs],['All\nlinear','All\nsquared','Prefix\nlinear','Prefix\nsquared'],title,'Mean fraction',(0,1.05))
gs=[base[(base.task=='strict_sequence')&(base.rule==rule)] for rule in ['strict','limit','greedy']]
dot(ax[3],[(g,g.accuracy) for g in gs],['0','0.5','1'],'D   Equal payoffs in the strict sequence','Component accuracy',(.55,1))
ax[3].set_xlabel('Probability of accepting a tie')
finish(f,'S7_fig',labs)
f,arr=plt.subplots(2,3,figsize=(9,5.9));f.subplots_adjust(top=.93,bottom=.17,left=.09,right=.975,hspace=.42,wspace=.27)
for i,t in enumerate([0,.6]):
 for j,name in enumerate(['smooth','opaque','strict_sequence']):
  a=arr[i,j];a.grid(axis='y',color='#dfe4e8',lw=.65)
  for l,n in enumerate([10,30,100]):
   z=r[(r.rule=='baseline')&(r.task==name)&(r.N==n)&(r.tau==t)].groupby('T').accuracy
   a.errorbar([80,250,500],z.mean(),yerr=1.96*z.sem(),marker=['o','s','^'][l],color=cols[l],lw=1.35,ms=4)
  a.set(xticks=[80,250,500],xlim=(40,540),ylim=(0,1.06))
  if j==0:a.set_ylabel('Component accuracy')
  if i:a.set_xlabel('Update round')
  a.set_title('ABCDEF'[3*i+j]+'   '+['Smooth','Opaque','Strict sequence'][j],loc='left')
finish(f,'S5_fig',['10 agents','30 agents','100 agents'],['o','s','^'],True)
