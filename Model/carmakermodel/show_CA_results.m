projectFolder = fileparts(mfilename('fullpath'));
assert(strcmp(get_param('CA_CarMaker', 'SimulationStatus'), 'stopped'), ...
    'CarMaker:StillRunning', 'Wait until the simulation has stopped.');
assert(exist('out', 'var') == 1 && isa(out, 'Simulink.SimulationOutput'), ...
    'CarMaker:MissingResults', 'Run run_CA_CarMaker first.');
assert(ismember('CM_CA_soc', out.who), ...
    'CarMaker:MissingFCWInputs', 'Results do not contain the FCW input log.');
assert(isempty(out.SimulationMetadata.ExecutionInfo.ErrorDiagnostic), ...
    'CarMaker:SimulationError', 'Simulation contains an error diagnostic.');
speed = out.CM_CA_speed;
gap = out.CM_CA_gap;
pedal = out.CM_CA_pedal;
request = out.CM_CA_can.HPCADAS_AEBDecCtrl;
deceleration = out.CM_CA_can.HPCADAS_AEBTargetDec;
mode = out.CM_CA_can.FSC_FCW_Mode;
socWarning = out.CM_CA_soc.fcw_flag.FCW_WarningState;
socTtc = out.CM_CA_soc.fcw_dev.FCW_TTC;
assert(out.tout(end) >= 7.99 && abs(double(speed.Data(1))*3.6 - 30) < 0.5, ...
    'CarMaker:InvalidRun', 'A complete eight-second, 30 km/h run is required.');
firstRequest = find(request.Data ~= 0, 1);
firstSocRequest = find(socWarning.Data ~= 0, 1);
firstPreWarn = find(mode.Data == uint8(FCWSts.PreWarn), 1);
lastPreWarn = find(mode.Data == uint8(FCWSts.PreWarn), 1, 'last');
assert(~isempty(firstSocRequest) && ~isempty(firstPreWarn) && ~isempty(firstRequest), ...
    'CarMaker:MissingSequence', 'Expected SOC FCW, CA PreWarn and AEB requests.');
assert(all(out.CM_CA_soc.fcw_flag.FCW_State.Data(:) == 1) && ...
    all(out.CM_CA_soc.fcw_dev.FCW_TTCThres.Data(:) == 4), ...
    'CarMaker:FCWSetup', 'Expected available SOC FCW and a four-second threshold.');
assert(all(socWarning.Data(:) == uint8(2) .* uint8(socTtc.Data(:) < 4)), ...
    'CarMaker:FCWThreshold', 'Stationary-target SOC FCW must match TTC < 4 s.');
assert(~any(mode.Data(:) == uint8(FCWSts.Err)), ...
    'CarMaker:FCWFailure', 'FCW entered the Failure state.');

CA_summary = struct;
CA_summary.Duration_s = out.tout(end);
CA_summary.InitialSpeed_kph = double(speed.Data(1))*3.6;
CA_summary.InitialGap_m = double(gap.Data(1));
CA_summary.FirstSocFCWRequest_s = socWarning.Time(firstSocRequest);
CA_summary.FirstPreWarn_s = mode.Time(firstPreWarn);
CA_summary.LastPreWarn_s = mode.Time(lastPreWarn);
CA_summary.TTCAtFirstPreWarn_s = interp1( ...
    out.CM_CA_ttc.Time, double(out.CM_CA_ttc.Data(:)), ...
    CA_summary.FirstPreWarn_s, 'previous');
CA_summary.FirstBrakeRequest_s = request.Time(firstRequest);
CA_summary.FCWBeforeAEB = CA_summary.FirstPreWarn_s < CA_summary.FirstBrakeRequest_s;
CA_summary.ThresholdCrossingCovered = any( ...
    socTtc.Time(:) > 0 & socTtc.Time(:) < CA_summary.FirstSocFCWRequest_s & ...
    socTtc.Data(:) > 4 & socTtc.Data(:) < 99);
CA_summary.FCWModeValues = unique(mode.Data(:)).';
CA_summary.CANWarningValues = unique(out.CM_CA_can.FSC_FCW_Warming.Data(:)).';
physicalEndTime = min(gap.Time(end), speed.Time(end) - 0.1);
physicalEndIndex = find(speed.Time <= physicalEndTime, 1, 'last');
CA_summary.FinalSpeed_kph = double(speed.Data(physicalEndIndex))*3.6;
CA_summary.MinimumGap_m = min(double(gap.Data(:)));
CA_summary.MinRequestedAcceleration_mps2 = min(double(deceleration.Data(:)));
CA_summary.MaximumPedal = max(double(pedal.Data(:)));
stopWindow = speed.Time >= physicalEndTime - 0.5 & speed.Time <= physicalEndTime;
geometry = out.CM_CA_geometry;
physicalGeometry = geometry.Data(geometry.Time <= physicalEndTime, :);
CA_summary.TargetMotion_m = max(physicalGeometry(:, 3)) - min(physicalGeometry(:, 3));
CA_summary.MaxLateralOffset_m = max(abs(physicalGeometry(:, 2) - physicalGeometry(:, 4)));
CA_summary.FullScenarioCompleted = out.tout(end) >= 7.99;
CA_summary.FCWAndAEBSequencePassed = CA_summary.FullScenarioCompleted && ...
    CA_summary.ThresholdCrossingCovered && CA_summary.FCWBeforeAEB && ...
    CA_summary.MinimumGap_m > 0 && CA_summary.MaximumPedal > 0;
CA_summary.StoppedWithPositiveGap = CA_summary.FullScenarioCompleted && ...
    any(stopWindow) && all(abs(double(speed.Data(stopWindow))) < 0.1) && ...
    CA_summary.TargetMotion_m < 0.01 && CA_summary.MaxLateralOffset_m < 0.1 && ...
    CA_summary.MinimumGap_m > 0 && CA_summary.MaximumPedal > 0;
assert(CA_summary.FCWAndAEBSequencePassed, ...
    'CarMaker:SequenceFailed', 'Expected TTC threshold crossing, FCW, then AEB with positive gap.');
disp(CA_summary);
disp('FCW Mode: 0=Off, 1=Pas, 2=Stdby, 3=PreWarn, 4=Err.');
disp('CA connects FSC_FCW_Warming to constant zero; use Mode=3 for FCW.');
if ~CA_summary.StoppedWithPositiveGap
    disp('FCW/AEB sequence passed, but sustained stopping did not pass; see AEB_hold_diagnosis.md.');
end
resultsFolder = fullfile(projectFolder, 'results');
if ~isfolder(resultsFolder)
    mkdir(resultsFolder);
end
save(fullfile(resultsFolder, 'CA_FCW_AEB_30kph_Stationary.mat'), 'out', 'CA_summary');
resultsFigure = figure('Name', 'CA / CarMaker stationary-target FCW and AEB', 'Color', 'white');
resultsLayout = tiledlayout(resultsFigure, 3, 1, 'TileSpacing', 'compact');
speedAxes = nexttile(resultsLayout);
speedWindow = speed.Time <= physicalEndTime;
plot(speedAxes, speed.Time(speedWindow), double(speed.Data(speedWindow))*3.6, 'LineWidth', 1.5);
xline(speedAxes, CA_summary.FirstPreWarn_s, '--', 'FCW', 'Color', [0.1 0.5 0.2]);
xline(speedAxes, CA_summary.FirstBrakeRequest_s, '--', 'AEB', 'Color', [0.8 0.15 0.1]);
ylabel(speedAxes, 'Speed (km/h)');
grid(speedAxes, 'on');
gapAxes = nexttile(resultsLayout);
plot(gapAxes, gap.Time, gap.Data, 'LineWidth', 1.5);
yline(gapAxes, 0, 'r--');
ylabel(gapAxes, 'Net gap (m)');
grid(gapAxes, 'on');
brakeAxes = nexttile(resultsLayout);
plot(brakeAxes, pedal.Time, reshape(pedal.Data, [], 1), 'LineWidth', 1.5);
ylabel(brakeAxes, 'Brake pedal (0..1)');
xlabel(brakeAxes, 'Time (s)');
grid(brakeAxes, 'on');
linkaxes([speedAxes, gapAxes, brakeAxes], 'x');
exportgraphics(resultsFigure, fullfile(resultsFolder, 'CA_FCW_AEB_30kph_Stationary.png'), ...
    'Resolution', 150);