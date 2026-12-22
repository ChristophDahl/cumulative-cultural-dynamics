from pathlib import Path
import pandas as pd,numpy as np,matplotlib.pyplot as plt
p=Path(__file__).resolve().parents[1]/'results'/'discovery'
(Path(__file__).resolve().parents[1]/'figures'/'manuscript').mkdir(parents=True,exist_ok=True)
a=pd.read_csv(p/'curves.csv').query('N==30 and tau==0')
r=pd.read_csv(p/'target_replicates.csv').query('N==30 and tau==0')
fig,axes=plt.subplots(2,2,figsize=(10,6.7))
fig.subplots_adjust(left=.09,right=.975,bottom=.105,top=.83,hspace=.52,wspace=.27)
fig.text(.09,.948,'Finding and retaining the complete solution',weight='bold',fontsize=17)
fig.text(.09,.904,'30 agents   /   No scaffolding   /   100 replicate populations per task',fontsize=10,color='#405064')
for j,(t,l,c) in enumerate(zip(['smooth','opaque','strict_sequence'],['Smooth','Opaque','Strict sequence'],['#22679c','#ba561b','#17826b'])):
 d=a[a.task==t];b=r[r.task==t]
 for ax,y in zip(axes[0],['everFound','fraction']):ax.plot(d['round'],100*d[y],color=c,lw=1.8,label=l)
 for ax,y in zip(axes[1],['postHalf50','exitRate50']):
  z=b[y].dropna()*100
  ax.bar(j,z.mean(),width=.53,color=c)
  ax.errorbar(j,z.mean(),yerr=1.96*z.sem(),fmt='none',color='#222222',lw=1.2)
  ax.text(j,z.mean()+(.55 if y=='exitRate50' else 5),f'{z.mean():.2f}%',ha='center',fontsize=10)
for ax,t in zip(axes.flat,['A   Populations that have found the solution','B   Agents currently holding the solution','C   Mean prevalence after 50% adoption','D   Departure rate per holder per round']):
 ax.set_title(t,loc='left',fontsize=11,weight='bold',pad=10)
 ax.spines[['right','top']].set_visible(False);ax.grid(axis='y',color='#e7e8e9');ax.set_axisbelow(True);ax.set_ylabel('Percent');ax.tick_params(labelsize=9)
for ax in axes[0]:
 ax.set_xlim(0,500);ax.set_ylim(0,104);ax.set_xlabel('Update round')
axes[0,0].legend(loc='lower right',frameon=False,fontsize=9)
for ax in axes[1]:ax.set_xticks([0,1,2],['Smooth','Opaque','Strict sequence'])
axes[1,0].set_ylim(0,115);axes[1,1].set_ylim(0,10)
fig.text(.09,.022,'C–D cover the next 50 rounds after first reaching half the population (100, 99 and 97 eligible runs). Bars show means ± 1.96 SE.',fontsize=9)
for ext in ['pdf','png','eps']:fig.savefig(Path(__file__).resolve().parents[1]/'figures'/'manuscript'/('Fig5.'+ext),dpi=230)
