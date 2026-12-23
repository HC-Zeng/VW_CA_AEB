projectFolder = fileparts(mfilename('fullpath'));
run(fullfile(projectFolder, 'start_CA_CarMaker.m'));
cmguicmd('StartSim {} {} 0', 0);