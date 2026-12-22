function jobs=population_design(mode)
% Full: 18 long runs + 4 factorial + 18 tie controls + 3 asocial per seed.
jobs=struct('N',{},'task',{},'rule',{},'horizons',{},'p',{});
sizes=[30 10 100];
if ~strcmp(mode,'full'), sizes=30; end
for n=sizes
    for tau=[0 .6]
        for k=1:5
            if n~=30 && k>3, continue; end
            names={'smooth','opaque','strict_sequence','quadratic','prefix'};
            p=struct('taskType',names{k},'socialEnabled',true,'mu',.15,'phi',.98,'tau',tau,...
                'acceptanceRule','softmax','acceptanceBeta',10,'strictPower',2);
            if k==5, p.taskType='strict_sequence'; p.strictPower=1; end
            H=80;
            if strcmp(mode,'full') && k<=3, H=[80 250 500]; end
            if strcmp(mode,'smoke'), H=12; end
            j=struct('N',n,'task',names{k},'rule','baseline','horizons',H,'p',p);
            jobs(end+1)=j;
            if n~=30 || k>3, continue; end
            j.horizons=H(1);
            if tau==0
                c=j; c.p.socialEnabled=false; c.rule='asocial'; jobs(end+1)=c;
            end
            for rule={'strict','limit','greedy'}
                c=j; c.rule=rule{1};
                if strcmp(c.rule,'limit'), c.p.acceptanceBeta=Inf;
                else, c.p.acceptanceRule=c.rule; end
                jobs(end+1)=c;
            end
        end
    end
end
end
