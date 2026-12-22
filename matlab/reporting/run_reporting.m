function run_reporting(mode)
% Launch the numerical checks and plotting scripts from any working directory.
mode=validatestring(mode,{'check','all','audit'});
exe=getenv('CULTURE_PYTHON');
if isempty(exe), exe='python'; end
script=fullfile(repository_root(),'python','report.py');
cmd=sprintf('"%s" "%s" %s',exe,script,mode);
[status,msg]=system(cmd);
fprintf('%s',msg);
assert(status==0,'Python reporting failed. Check CULTURE_PYTHON and requirements.txt.');
end
