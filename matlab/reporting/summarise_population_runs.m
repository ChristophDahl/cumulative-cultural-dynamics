function summarise_population_runs(out,blocks,events,R)
% The replicate population is the independent unit throughout.
f=openfile(out,'replicates'); g=openfile(out,'summary'); h=openfile(out,'origins');
cleanup=onCleanup(@() closefiles([f g h]));
names=fieldnames(blocks{1}); names=names(8:end);
fprintf(f,'task,rule,N,tau,T,replicate,seed,%s\n',strjoin(names,','));
fprintf(g,'task,rule,N,tau,T,metric,n,mean,se,lo95,hi95\n');
fprintf(h,'task,rule,N,tau,replicate,seed,T,variant,position,birth,copiedSilent,firstDelay,priorCopyDelay,sameEdgeDelay,stillSilent\n');
for k=1:numel(blocks)
    b=blocks{k}; x=b(1);
    tag=sprintf('%s,%s,%d,%.1f',x.task,x.rule,x.N,x.tau);
    values=zeros(numel(b),numel(names));
    for i=1:numel(names), values(:,i)=[b.(names{i})]'; end
    for i=1:numel(b)
        fprintf(f,'%s,%d,%d,%d',tag,b(i).T,b(i).replicate,b(i).seed);
        fprintf(f,',%.15g',values(i,:)); fprintf(f,'\n');
    end
    for T=unique([b.T])
        ix=[b.T]==T; assert(nnz(ix)==R);
        for i=1:numel(names)
            stats(g,sprintf('%s,%d,%s',tag,T,names{i}),values(ix,i));
        end
    end
    e=events{k};
    for i=1:size(e,1)
        fprintf(h,'%s',tag); fprintf(h,',%g',e(i,1)); fprintf(h,',%d',e(i,2));
        fprintf(h,',%g',e(i,3:end)); fprintf(h,'\n');
    end
end
c=openfile(out,'paired_contrasts'); closeC=onCleanup(@() fclose(c));
fprintf(c,'task,tau,T,contrast,metric,n,mean,se,lo95,hi95\n');
B=[blocks{:}]; B=B([B.N]==30); T=min([B.T]); B=B([B.T]==T);
for tau=[0 .6]
    for metric={'accuracy','target','prefix','quality','all_record','all_social','all_structural','all_functional','copiedThenExpressed'}
        name=metric{1};
        get=@(task,rule) sample(B,tau,task,rule,name,R);
        base=@(task) get(task,'baseline');
        delta1=base('prefix')-base('smooth');
        delta2=base('strict_sequence')-base('quadratic');
        fmt=@(t,l) sprintf('%s,%.1f,%d,%s,%s',t,tau,T,l,name);
        stats(c,fmt('factorial','prefix_minus_component_linear'),delta1);
        stats(c,fmt('factorial','prefix_minus_component_quadratic'),delta2);
        stats(c,fmt('factorial','interaction'),delta2-delta1);
        for task={'smooth','opaque','strict_sequence'}
            t=task{1};
            stats(c,fmt(t,'greedy_minus_limit'),get(t,'greedy')-get(t,'limit'));
            stats(c,fmt(t,'limit_minus_strict'),get(t,'limit')-get(t,'strict'));
            if tau==0, stats(c,fmt(t,'social_minus_asocial'),base(t)-get(t,'asocial')); end
        end
    end
    for group={'all','bestM','bestQ','uniqueSeq'}
        t='strict_sequence';
        z=sample(B,tau,t,'baseline',[group{1} '_structural'],R)-sample(B,tau,t,'baseline',[group{1} '_functional'],R);
        stats(c,sprintf('%s,%.1f,%d,structural_minus_functional,%s',t,tau,T,group{1}),z);
    end
end
end
function z=sample(B,tau,t,rule,metric,R)
b=B([B.tau]==tau & strcmp({B.task},t) & strcmp({B.rule},rule));
assert(isequal([b.replicate],1:R)); z=[b.(metric)];
end
function stats(f,tag,x)
x=x(isfinite(x)); n=numel(x); mu=NaN; se=NaN;
if n>0, mu=mean(x); end
if n>1, se=std(x)/sqrt(n); end
fprintf(f,'%s,%d,%.12g,%.12g,%.12g,%.12g\n',tag,n,mu,se,mu-1.96*se,mu+1.96*se);
end
function f=openfile(out,name)
f=fopen(fullfile(out,[name '.csv']),'w'); assert(f>=0,'Cannot write CSV. Close it in Excel before retrying.');
end
function closefiles(ids)
for i=ids, fclose(i); end
end
