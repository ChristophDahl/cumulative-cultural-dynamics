function [a,E] = measure_ancestry(V,last,T,task,target)
% One row per accepted variant. Each new correct component has a unique
% origin. Cohorts exclude initial states. Use only nodes through horizon T.
K=find(V.gen<=T,1,'last'); D=numel(target);
correct=V.seq(1:K,:)==target;
prefix=sum(cumprod(correct,2),2);
q=V.quality(1:K); m=V.componentAccuracy(1:K);
record=q; rd=zeros(K,1); sd=rd;
% pending = 1 new payoff gain, 2 copied on a later edge, 0 credited/lost.
pending=zeros(K,D,'uint8');
% Hidden labels stop at first expression or loss on each branch.
label=zeros(K,D); carried=false(K,D);
% Under loss-only copying and single-site innovation at most one birth per node.
site=zeros(K,1); copied=false(K,1); active=copied;
delay=nan(K,1); socialDelay=delay; sameStep=delay;
prefixGains=0; priorHiddenGains=0;
sequential=strcmp(task,'strict_sequence');
for v=1:K
    p=V.parentID(v);
    if p==0, continue; end
    social=V.owner(v)~=V.owner(p);
    assert(social==ismemberFast(V.source(v)));
    keep=V.inherited(v,:);
    gain=q(v)>q(p)+1e-12;
    record(v)=max(record(p),q(v));
    rd(v)=rd(p)+(q(v)>record(p)+1e-12);
    born=correct(v,:) & ~correct(p,:);
    % Credit each distinct functional innovation once per trajectory, only
    % after a separate social transfer and a still later payoff improvement.
    state=pending(p,:); state(~keep)=0;
    credit=(state==2) & gain;
    if sequential, credit=credit & ((1:D)<=prefix(v)); end
    sd(v)=sd(p)+sum(credit);
    state(credit)=0;
    if social, state(state==1)=2; end
    if gain
        if sequential, born=born & ((1:D)<=prefix(v)); end
        state(born)=1;
    end
    pending(v,:)=state;
    if ~sequential, continue; end
    ids=label(p,:); ids(~keep)=0;
    prior=carried(p,:) & keep;
    enter=ids>0 & ((1:D)<=prefix(v));
    prefixGains=prefixGains+max(0,prefix(v)-prefix(p));
    priorHiddenGains=priorHiddenGains+sum(enter & prior);
    hidden=ids>0 & ~enter;
    if social, copied(ids(hidden))=true; end
    for d=find(enter)
        z=ids(d); dt=V.gen(v)-V.gen(z);
        if isnan(delay(z)), delay(z)=dt; end
        if prior(d) && isnan(socialDelay(z)), socialDelay(z)=dt; end
        if social && ~prior(d) && isnan(sameStep(z)), sameStep(z)=dt; end
    end
    ids(enter)=0;
    carried(v,:)=hidden & (prior | social);
    % A hidden birth must improve structure while leaving parental payoff unchanged.
    if m(v)>m(p) && q(v)==q(p)
        pos=find(born & ((1:D)>prefix(v)));
        assert(numel(pos)==1);
        ids(pos)=v; site(v)=pos;
    end
    label(v,:)=ids;
end
n=numel(last); assert(all(last<=K));
Y=[V.functionalDepth(1:K) V.structuralDepth(1:K) rd sd];
assert(all(rd<=Y(:,1)) && all(sd<=Y(:,1)));
% Tie averages use the same endpoints for every depth.
[~,~,group]=unique(V.seq(last,:),'rows');
freq=accumarray(group,1);
weights=[ones(n,1) 1./freq(group) double(q(last)==max(q(last))) double(m(last)==max(m(last)))];
M=(weights'*Y(last,:))./sum(weights,1)';
groups={'all','uniqueSeq','bestQ','bestM'}; metrics={'functional','structural','record','social'};
a=struct();
for i=1:4
    for j=1:4
        a.([groups{i} '_' metrics{j}])=M(i,j);
    end
end
a.uniqueSequences=numel(freq);
a.legacyBestQ=max(Y(last(weights(:,3)>0),1));
a.legacyBestM=max(Y(last(weights(:,4)>0),2));
activeIds=label(last,:); active(activeIds(activeIds>0))=true;
z=find(site>0);
% Any qualifying descendant counts once per origin. Event-free lineages
% with surviving hidden descendants are censored at this horizon.
E=[z site(z) V.gen(z) double(copied(z)) delay(z) socialDelay(z) sameStep(z) double(active(z))];
a.newPrefixSlots=prefixGains;
a.previouslyCopiedSlots=priorHiddenGains;
a.slotFraction=priorHiddenGains/max(1,prefixGains);
if ~prefixGains, a.slotFraction=NaN; end
a.hiddenBirths=numel(z);
a.hiddenCopied=sum(copied(z));
a.expressed=sum(isfinite(delay(z)));
a.copiedThenExpressed=sum(isfinite(socialDelay(z)));
a.unresolved=sum(active(z) & isnan(socialDelay(z)));
a.extinctWithoutSuccess=numel(z)-a.unresolved-a.copiedThenExpressed;
a.copyFraction=a.hiddenCopied/max(1,numel(z));
a.successFraction=a.copiedThenExpressed/max(1,numel(z));
if isempty(z), a.copyFraction=NaN; a.successFraction=NaN; end
a.successGivenCopy=a.copiedThenExpressed/max(1,a.hiddenCopied);
if ~a.hiddenCopied, a.successGivenCopy=NaN; end
a.meanDelay=mean(socialDelay(isfinite(socialDelay)));
assert(a.copiedThenExpressed<=a.hiddenCopied && a.copiedThenExpressed<=a.expressed);
end

function tf=ismemberFast(source)
tf=source>=3 && source<=6;
end
