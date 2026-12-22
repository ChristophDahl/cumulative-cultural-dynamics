function test_population_dynamics()
old=rng; cleanup=onCleanup(@() rng(old));
cfg=extended_analysis_config(); cfg.nGenerations=12;
jobs=population_design('smoke'); count=0;
for k=1:numel(jobs)
    j=jobs(k);
    j.p.returnLineages=true;
    seed=9421+k;
    [s,V,ids]=simulate_extended_model(cfg,j.p,seed);
    assert(isequal(s.finalVariantIDs,ids(:,end)) && isequaln(s.lineageStore,V));
    assert(all(size(ids)==[cfg.nAgents cfg.nGenerations]));
    [a,~]=measure_ancestry(V,ids(:,end),cfg.nGenerations,j.p.taskType,cfg.targetSeq);
    assert(a.legacyBestQ==s.finalBestFunctionalLineageDepth);
    assert(a.legacyBestM==s.finalBestStructuralLineageDepth);
    if strcmp(j.rule,'asocial'), assert(a.all_social==0 && a.hiddenCopied==0); end
    count=count+1;
end
% Origin 2 is copied while silent, expressed later, then lost and recovered.
V=struct(); V.seq=[1 2 2;1 2 1;1 2 1;1 1 1;1 2 1;1 1 1];
V.gen=(0:5)'; V.parentID=V.gen; V.owner=[1;1;2;2;2;2];
V.source=[1;2;3;2;2;2]; V.quality=([1;1;1;3;1;3]/3).^2;
V.componentAccuracy=mean(V.seq==1,2);
V.functionalDepth=[0;0;0;1;1;2]; V.structuralDepth=[0;1;1;2;2;3];
V.inherited=[false(1,3);V.seq(1:5,:)==1 & V.seq(2:6,:)==1];
[a,E]=measure_ancestry(V,6,5,'strict_sequence',ones(1,3));
assert(a.all_record==1 && a.all_functional==2 && a.copiedThenExpressed==1 && E(1,6)==2);
assert(a.previouslyCopiedSlots==1 && a.newPrefixSlots==4);
b=measure_ancestry(V,3,2,'strict_sequence',ones(1,3));
assert(b.unresolved==1 && b.expressed==0);
V.inherited(3,3)=false;
b=measure_ancestry(V,6,5,'strict_sequence',ones(1,3));
assert(b.hiddenCopied==0 && b.expressed==0 && b.extinctWithoutSuccess==1);
% Gain copied in a separate step then retained during a new functional gain.
V.seq(1,:)=[2 2 2]; V.quality(1)=0; V.componentAccuracy(1)=0;
V.functionalDepth(2:end)=V.functionalDepth(2:end)+1;
V.inherited(2,:)=false; V.inherited(3,3)=true;
b=measure_ancestry(V,6,5,'strict_sequence',ones(1,3));
assert(b.all_social==1);
j=jobs(1); j.horizons=[4 12]; both=simulate_population_run(j,1);
j.horizons=4; short=simulate_population_run(j,1); assert(isequaln(short,both(1)));
assert(numel(population_design('full'))==43);
fprintf('Passed %d model checks plus ancestry and observation-time tests.\n',count);
end
