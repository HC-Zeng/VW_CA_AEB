projectFolder = fileparts(mfilename('fullpath'));
run(fullfile(projectFolder, 'src_cm4sl', 'ca_cm_setup.m'));
open_system(fullfile(projectFolder, 'src_cm4sl', 'CA_CarMaker.slx'));
cmcmd('startgui');
[guiResult, guiStatus] = cmguicmd('Project::Read {}', 10000);
assert(guiStatus == 0 && strcmp(guiResult, '0'), ...
    'CarMaker:ProjectLoad', 'Project load failed: %s', guiResult);
[guiResult, guiStatus] = cmguicmd('LoadTestRun CA_FCW_AEB_30kph_Stationary 1', 10000);
assert(guiStatus == 0 && isempty(guiResult), ...
    'CarMaker:ScenarioLoad', 'Scenario load failed: %s', guiResult);
cmcmd('activemodel', 'CA_CarMaker');
disp('CA_CarMaker FCW/AEB scenario ready. Use CarMaker Start, then run show_CA_results.');