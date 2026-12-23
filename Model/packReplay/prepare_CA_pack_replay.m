function replay = prepare_CA_pack_replay(packFile, blfFile, dbcFile)
%PREPARE_CA_PACK_REPLAY Load PACK and BLF logs for CA_pack_replay.

arguments
    packFile (1, 1) string {mustBeFile}
    blfFile (1, 1) string = ""
    dbcFile (1, 1) string = ""
end

replayFolder = fileparts(mfilename("fullpath"));
modelFolder = fileparts(replayFolder);
baselineFolder = fullfile(modelFolder, "replay");
baselineFile = fullfile(baselineFolder, "CA_replay_inputs.mat");
[blfFile, dbcFile] = resolveCANFiles(packFile, blfFile, dbcFile);

% Initialization scripts must populate the workspace used by Simulink.
setupFile = fullfile(baselineFolder, "CA_replay_setup.m");
evalin("base", "run('" + replace(setupFile, "'", "''") + "')");
baseline = load(baselineFile);
[decodedCAN, canStopTime, canFrameCount, hasMMI385] = decodeCANLog(blfFile, dbcFile);
pack = readSelectedTopics(packFile, [ ...
    "CaHdlr/activesafety", ...
    "SF/EgoVehicleState", ...
    "SF/FrontObject", ...
    "Veh/swp1"]);

requiredTopics = [ ...
    "CaHdlr/activesafety", ...
    "SF/EgoVehicleState", ...
    "SF/FrontObject", ...
    "Veh/swp1"];
for topicIndex = 1:numel(requiredTopics)
    topic = requiredTopics(topicIndex);
    if ~isfield(pack, matlab.lang.makeValidName(topic))
        error("CAReplay:MissingTopic", ...
            "PACK file does not contain required topic '%s'.", topic);
    end
end

active = pack.(matlab.lang.makeValidName("CaHdlr/activesafety"));
ego = pack.(matlab.lang.makeValidName("SF/EgoVehicleState"));
objects = pack.(matlab.lang.makeValidName("SF/FrontObject"));
vehicleParameters = pack.(matlab.lang.makeValidName("Veh/swp1"));
validatePayloadSize(active, 48);
validatePayloadSize(ego, 44);
validatePayloadSize(objects, 4496);
validatePayloadSize(vehicleParameters, 480);

t0 = min([ ...
    active.TimestampNS(1), ...
    ego.TimestampNS(1), ...
    objects.TimestampNS(1), ...
    vehicleParameters.TimestampNS(1)]);
activeTime = secondsFrom(active.TimestampNS, t0);
egoTime = secondsFrom(ego.TimestampNS, t0);
objectTime = secondsFrom(objects.TimestampNS, t0);
vehicleParameterTime = secondsFrom(vehicleParameters.TimestampNS, t0);
stopTime = max([ ...
    activeTime(end), ...
    egoTime(end), ...
    objectTime(end), ...
    vehicleParameterTime(end), ...
    canStopTime]);

replay = baseline;
replay.CAReplaySourcePACK = packFile;
replay.CAReplaySourceBLF = blfFile;
replay.CAReplaySourceDBC = dbcFile;
replay.CAReplay_StopTime = stopTime;
replay.CAReplay_ActiveSafetySeries = buildActiveSafetySeries( ...
    active.Payload, activeTime, baseline.CAReplay_ActiveSafety);
replay.CAReplay_FusedFrontObjectSeries = buildFrontObjectSeries( ...
    objects.Payload, objectTime, baseline.CAReplay_FusedFrontObject);
[replay.CAReplay_VehParamSeries, replay.CAReplay_VehParam] = ...
    buildVehicleParameterSeries( ...
    vehicleParameters.Payload, ...
    vehicleParameterTime, ...
    baseline.CAReplay_VehParam);

replay = makeBaselineSignalsConstant(replay, stopTime);
replay = applyCANSignals(replay, baseline, decodedCAN, hasMMI385);
egoVLgt = decodeScalar(ego.Payload, 0, "single");
egoALgt = decodeScalar(ego.Payload, 4, "single");
egoALgtRaw = decodeScalar(ego.Payload, 8, "single");
egoALatRaw = decodeScalar(ego.Payload, 12, "single");

replay.CAReplay_Ego_VLgt = typedTimeseries( ...
    egoVLgt, egoTime, baseline.CAReplay_Ego_VLgt);
replay.CAReplay_Ego_ALgt = typedTimeseries( ...
    egoALgt, egoTime, baseline.CAReplay_Ego_ALgt);
replay.CAReplay_Ego_ALgtRaw = typedTimeseries( ...
    egoALgtRaw, egoTime, baseline.CAReplay_Ego_ALgtRaw);
replay.CAReplay_Ego_ALatRaw = typedTimeseries( ...
    egoALatRaw, egoTime, baseline.CAReplay_Ego_ALatRaw);

replayNames = fieldnames(replay);
for replayIndex = 1:numel(replayNames)
    assignin("base", replayNames{replayIndex}, replay.(replayNames{replayIndex}));
end

fprintf("Prepared CA PACK replay: %s\n", packFile);
fprintf("  ActiveSafety frames: %d\n", numel(activeTime));
fprintf("  EgoVehicleState frames: %d\n", numel(egoTime));
fprintf("  FrontObject frames: %d\n", numel(objectTime));
fprintf("  Vehicle parameter frames: %d\n", numel(vehicleParameterTime));
fprintf("  Decoded CAN frames: %d\n", canFrameCount);
fprintf("  Stop time: %.6f s\n", stopTime);
end

function [blfFile, dbcFile] = resolveCANFiles(packFile, blfFile, dbcFile)
packFolder = fileparts(packFile);
if blfFile == ""
    [~, baseName] = fileparts(packFile);
    blfFile = fullfile(packFolder, baseName + ".blf");
end
mustBeFile(blfFile);

if dbcFile == ""
    dbcFiles = dir(fullfile(packFolder, "*.dbc"));
    if numel(dbcFiles) ~= 1
        error("CAReplay:DBCSelection", ...
            "Expected exactly one DBC next to the PACK file, but found %d.", ...
            numel(dbcFiles));
    end
    dbcFile = fullfile(dbcFiles(1).folder, dbcFiles(1).name);
end
mustBeFile(dbcFile);
end

function [decoded, stopTime, frameCount, hasMMI385] = decodeCANLog(blfFile, dbcFile)
dbcText = fileread(dbcFile);
hasSgMulValEntries = ~isempty(regexp( ...
    dbcText, "^SG_MUL_VAL_\s+\d+", "once", "lineanchors"));
hasNestedMuxor = ~isempty(regexp( ...
    dbcText, "SG_\s+\w+\s+m\d+M\s", "once"));
if hasSgMulValEntries || hasNestedMuxor
    error("CAReplay:UnsupportedDBCMultiplexing", ...
        "DBC contains extended or hierarchical multiplexing unsupported by R2024b.");
end

info = blfinfo(blfFile);
canChannels = info.ChannelList(info.ChannelList.Protocol == "CAN", :);
if height(canChannels) ~= 1
    error("CAReplay:CANChannelCount", ...
        "Expected exactly one CAN channel in BLF, but found %d.", ...
        height(canChannels));
end

database = canDatabase(dbcFile);
messages = blfread( ...
    blfFile, ...
    Database=database, ...
    ChannelID=canChannels.ChannelID(1));
if ~istimetable(messages) || isempty(messages)
    error("CAReplay:EmptyCANLog", "BLF did not produce a CAN message timetable.");
end
hasMMI385 = any(messages.ID == hex2dec("385") & ~messages.Extended);

signalGroups = canSignalTimetable(messages);
groupNames = fieldnames(signalGroups);
decoded = struct;
for groupIndex = 1:numel(groupNames)
    groupName = groupNames{groupIndex};
    timetableValue = signalGroups.(groupName);
    signalNames = timetableValue.Properties.VariableNames;
    for signalIndex = 1:numel(signalNames)
        signalName = signalNames{signalIndex};
        if isfield(decoded, signalName)
            error("CAReplay:DuplicateCANSignal", ...
                "DBC signal '%s' occurs in more than one decoded message.", ...
                signalName);
        end
        decoded.(signalName) = struct( ...
            "Time", seconds(timetableValue.Time - messages.Time(1)), ...
            "Data", timetableValue.(signalName), ...
            "Message", string(groupName));
    end
end

stopTime = seconds(messages.Time(end) - messages.Time(1));
frameCount = height(messages);
end

function replay = applyCANSignals(replay, baseline, decoded, hasMMI385)
baselineNames = fieldnames(baseline);
canVariableNames = baselineNames( ...
    structfun(@(value) isa(value, "timeseries"), baseline) & ...
    ~startsWith(baselineNames, "CAReplay_Ego_"));

if ~hasMMI385
    warning("CAReplay:MissingMMI385Frame", ...
        "BLF does not contain standard CAN frame 0x385; using MMI_385 defaults (AEBEnable=2, PCWSwitch=2, all others=0).");
    group = replay.CAReplay_VehBusIn.SysSigGrp_MMI_385;
    groupNames = fieldnames(group);
    for groupIndex = 1:numel(groupNames)
        name = groupNames{groupIndex};
        group.(name) = zeros(size(group.(name)), "like", group.(name));
    end
    group.MMI_385_AEBEnable = cast(2, "like", group.MMI_385_AEBEnable);
    group.MMI_385_PCWSwitch = cast(2, "like", group.MMI_385_PCWSwitch);
    replay.CAReplay_VehBusIn.SysSigGrp_MMI_385 = group;
end

for variableIndex = 1:numel(canVariableNames)
    variableName = canVariableNames{variableIndex};
    signalName = extractAfter(string(variableName), "CAReplay_");
    if ~hasMMI385 && startsWith(signalName, "MMI_385_")
        targetType = vehicleBusSignalType(signalName);
        values = castCANValues(repmat(group.(signalName), 2, 1), targetType, signalName);
        replay.(variableName) = makeTimeseries(values, [0; replay.CAReplay_StopTime]);
        continue;
    end
    if ~isfield(decoded, signalName)
        error("CAReplay:MissingCANSignal", ...
            "DBC-decoded BLF does not contain required signal '%s'.", ...
            signalName);
    end

    source = decoded.(signalName);
    targetType = vehicleBusSignalType(signalName);
    values = castCANValues(source.Data, targetType, signalName);
    replay.(variableName) = makeTimeseries(values, source.Time);
end
end

function targetType = vehicleBusSignalType(signalName)
parts = split(signalName, "_");
if numel(parts) < 3
    error("CAReplay:InvalidCANSignalName", ...
        "Cannot resolve VehBusIn type for signal '%s'.", signalName);
end
groupName = "SysSigGrp_" + strjoin(parts(1:2), "_");
vehicleBus = evalin("base", "VehBusIn");
groupIndex = find(strcmp({vehicleBus.Elements.Name}, groupName), 1);
if isempty(groupIndex)
    error("CAReplay:MissingCANGroup", ...
        "VehBusIn does not contain group '%s'.", groupName);
end

groupType = string(vehicleBus.Elements(groupIndex).DataType);
if ~startsWith(groupType, "Bus: ")
    error("CAReplay:InvalidCANGroupType", ...
        "VehBusIn group '%s' is not a bus.", groupName);
end
groupBus = evalin("base", extractAfter(groupType, "Bus: "));
signalIndex = find(strcmp({groupBus.Elements.Name}, signalName), 1);
if isempty(signalIndex)
    error("CAReplay:MissingCANBusElement", ...
        "VehBusIn group '%s' does not contain signal '%s'.", ...
        groupName, signalName);
end
targetType = string(groupBus.Elements(signalIndex).DataType);
end

function values = castCANValues(values, targetType, signalName)
if ~isnumeric(values) && ~islogical(values)
    error("CAReplay:InvalidCANSignalData", ...
        "Decoded CAN signal '%s' has unsupported MATLAB type '%s'.", ...
        signalName, class(values));
end

if targetType == "boolean"
    values = logical(values);
elseif startsWith(targetType, "Enum: ")
    enumClass = extractAfter(targetType, "Enum: ");
    prototype = eval(enumClass + "(0)");
    values = cast(values, "like", prototype);
else
    values = cast(values, targetType);
end
end

function pack = readSelectedTopics(packFile, selectedTopics)
fileId = fopen(packFile, "rb", "ieee-le");
if fileId < 0
    error("CAReplay:OpenFailed", "Unable to open PACK file '%s'.", packFile);
end
fileCleanup = onCleanup(@() fclose(fileId));

magic = fread(fileId, 1, "uint32=>uint32");
if isempty(magic) || magic ~= hex2dec("1309")
    error("CAReplay:InvalidMagic", ...
        "Invalid PACK magic in '%s'; expected 0x1309.", packFile);
end

topicKeys = matlab.lang.makeValidName(selectedTopics);
timestamps = cell(size(selectedTopics));
payloads = cell(size(selectedTopics));
fileInfo = dir(packFile);

while ftell(fileId) < fileInfo.bytes
    frameStart = ftell(fileId);
    frameSize = fread(fileId, 1, "uint32=>double");
    if isempty(frameSize)
        break;
    end
    frameEnd = frameStart + 4 + frameSize;
    infoSize = fread(fileId, 1, "uint32=>double");
    fread(fileId, 1, "uint32=>uint32");
    timestamp = fread(fileId, 1, "uint64=>uint64");
    fread(fileId, 1, "uint32=>uint32");
    if isempty(infoSize) || frameEnd > fileInfo.bytes
        error("CAReplay:TruncatedFrame", ...
            "Invalid PACK frame at byte offset %d.", frameStart);
    end

    topicBytes = uint8([]);
    while ftell(fileId) < frameStart + 4 + infoSize
        value = fread(fileId, 1, "uint8=>uint8");
        if isempty(value) || value == 0
            break;
        end
        topicBytes(end + 1) = value; %#ok<AGROW>
    end
    topic = string(native2unicode(topicBytes, "UTF-8"));

    dataSection = frameStart + 4 + infoSize;
    if fseek(fileId, dataSection, "bof") ~= 0
        error("CAReplay:InvalidFrame", ...
            "Invalid PACK info size at byte offset %d.", frameStart);
    end
    fread(fileId, 1, "uint32=>uint32");
    payloadSize = fread(fileId, 1, "uint32=>double");
    if isempty(payloadSize) || ftell(fileId) + payloadSize > frameEnd
        error("CAReplay:InvalidPayload", ...
            "Invalid PACK payload at byte offset %d.", frameStart);
    end

    selectedIndex = find(topic == selectedTopics, 1);
    if isempty(selectedIndex)
        fseek(fileId, frameEnd, "bof");
        continue;
    end

    payload = fread(fileId, payloadSize, "uint8=>uint8");
    timestamps{selectedIndex}(end + 1, 1) = timestamp; %#ok<AGROW>
    payloads{selectedIndex}{end + 1, 1} = payload; %#ok<AGROW>
    fseek(fileId, frameEnd, "bof");
end

pack = struct;
for topicIndex = 1:numel(selectedTopics)
    if isempty(payloads{topicIndex})
        continue;
    end
    payloadSizes = cellfun(@numel, payloads{topicIndex});
    if any(payloadSizes ~= payloadSizes(1))
        error("CAReplay:VariablePayload", ...
            "Topic '%s' has multiple payload sizes.", selectedTopics(topicIndex));
    end
    pack.(topicKeys(topicIndex)) = struct( ...
        "Topic", selectedTopics(topicIndex), ...
        "TimestampNS", timestamps{topicIndex}, ...
        "Payload", reshape([payloads{topicIndex}{:}], payloadSizes(1), []));
end
end

function validatePayloadSize(topicData, expectedSize)
actualSize = size(topicData.Payload, 1);
if actualSize ~= expectedSize
    error("CAReplay:PayloadSizeMismatch", ...
        "Topic '%s' payload is %d bytes; expected %d bytes.", ...
        topicData.Topic, actualSize, expectedSize);
end
end

function time = secondsFrom(timestamps, origin)
time = double(timestamps - origin) ./ 1e9;
[time, uniqueIndices] = unique(time, "stable");
if numel(uniqueIndices) ~= numel(timestamps)
    error("CAReplay:DuplicateTimestamp", ...
        "A required PACK topic contains duplicate timestamps.");
end
end

function series = buildActiveSafetySeries(payload, time, template)
series = constantBusSeries(template, time);
series.fcw_flag.FCW_State = signal(payload, time, 0, "uint8");
series.fcw_flag.FCW_WarningState = signal(payload, time, 1, "uint8");
series.fcw_flag.FCW_LatentWarning = signal(payload, time, 2, "uint8");
series.fcw_flag.FCW_AcuteWarningState = signal(payload, time, 3, "uint8");
series.fcw_flag.FCW_TargetId = signal(payload, time, 4, "uint8");
series.aeb_flag.AEB_FunConfig = signal(payload, time, 8, "uint32");
series.aeb_flag.AEB_State = signal(payload, time, 12, "uint8");
series.aeb_flag.AEB_PrefillReq = signal(payload, time, 13, "uint8");
series.aeb_flag.AEB_Level = signal(payload, time, 14, "uint8");
series.aeb_flag.AEB_Type = signal(payload, time, 15, "uint8");
series.drt.DRT_TTC = signal(payload, time, 16, "single");
series.drt.DRT_ID = signal(payload, time, 20, "uint8");
series.drt.DRT_ObjectClass = signal(payload, time, 21, "uint8");
series.fcw_dev.FCW_ReactionTime = signal(payload, time, 24, "single");
series.fcw_dev.FCW_TTCThres = signal(payload, time, 28, "single");
series.fcw_dev.FCW_TTC = signal(payload, time, 32, "single");
series.aebmon_state = signal(payload, time, 36, "uint8");
series.LgSf_AEBDecelReq = signal(payload, time, 40, "single");
series.LgSf_AEBType = signal(payload, time, 44, "uint8");
series.LgSf_AEBDecelReqFlag = signal(payload, time, 45, "uint8");
series.LgSf_AEBBrkReqFlag = signal(payload, time, 46, "uint8");
end

function series = buildFrontObjectSeries(payload, time, template)
propertyFields = { ...
    "accelerationStdDev", 0, "single"; ...
    "classificationConfidence", 8, "single"; ...
    "cmsConfidence", 12, "uint8"; ...
    "existenceConfidence", 28, "single"; ...
    "trackStatus", 80, "uint8"; ...
    "trafficScenario", 81, "uint8"; ...
    "turnIndicator", 82, "uint8"; ...
    "type", 83, "uint8"; ...
    "visionId", 84, "uint8"; ...
    "width", 88, "single"; ...
    "length", 92, "single"; ...
    "SensorUpdateStatus", 96, "uint8"};
stateFields = { ...
    "acceleration", 0; ...
    "curvature", 4; ...
    "heading", 8; ...
    "latAcceleration", 12; ...
    "latPosition", 16; ...
    "latVelocity", 20; ...
    "longAcceleration", 24; ...
    "longPosition", 28; ...
    "longVelocity", 32; ...
    "speed", 36};

series = constantBusSeries(template, time);
for objectIndex = 1:32
    propertyBase = (objectIndex - 1) * 100;
    for fieldIndex = 1:size(propertyFields, 1)
        name = propertyFields{fieldIndex, 1};
        values = decodeScalar(payload, ...
            propertyBase + propertyFields{fieldIndex, 2}, ...
            propertyFields{fieldIndex, 3});
        values = cast(values, "like", template.Properties(objectIndex).(name));
        series.Properties(objectIndex).(name) = makeTimeseries(values, time);
    end

    stateBase = 3204 + (objectIndex - 1) * 40;
    for fieldIndex = 1:size(stateFields, 1)
        name = stateFields{fieldIndex, 1};
        values = decodeScalar(payload, stateBase + stateFields{fieldIndex, 2}, "single");
        series.States(objectIndex).(name) = makeTimeseries(values, time);
    end
end
series.SequenceID = signal(payload, time, 3200, "uint32");
end

function [series, snapshot] = buildVehicleParameterSeries(payload, time, template)
axleRearToFront = single(decodeScalar(payload, 20, "uint16")) ./ single(1000);
wheelbase = single(decodeScalar(payload, 22, "uint16")) ./ single(1000);
vehicleLength = single(decodeScalar(payload, 24, "uint16")) ./ single(1000);
vehicleWidth = single(decodeScalar(payload, 26, "uint16")) ./ single(1000);
steeringRatio = decodeScalar(payload, 44, "single");
vehicleMass = single(decodeScalar(payload, 48, "uint16"));
momentOfInertia = single(decodeScalar(payload, 50, "uint16"));
wheelRadius = single(decodeScalar(payload, 52, "uint16")) ./ single(1000);

validateVehicleParameter(axleRearToFront, 1, 10, "AxleDstReToVehFrnt");
validateVehicleParameter(wheelbase, 1, 10, "WhlBas");
validateVehicleParameter(vehicleLength, 1, 10, "Len");
validateVehicleParameter(vehicleWidth, 1, 4, "Width");
validateVehicleParameter(steeringRatio, 1, 30, "SteerWhlAgRat");
validateVehicleParameter(vehicleMass, 500, 5000, "Weight");
validateVehicleParameter(momentOfInertia, 100, 10000, "SingleTrackMomentOfInertia");
validateVehicleParameter(wheelRadius, 0.1, 1, "WhlRadius");

series = constantBusSeries(template, time);
series.AxleDstReToVehFrnt = makeTimeseries(axleRearToFront, time);
series.Len = makeTimeseries(vehicleLength, time);
series.Weight = makeTimeseries(vehicleMass, time);
series.WhlBas = makeTimeseries(wheelbase, time);
series.Width = makeTimeseries(vehicleWidth, time);
series.SteerWhlAgRat = makeTimeseries(steeringRatio, time);
series.SingleTrackMomentOfInertia = makeTimeseries(momentOfInertia, time);
series.WhlRadius = makeTimeseries(wheelRadius, time);

snapshot = template;
snapshot.AxleDstReToVehFrnt = axleRearToFront(1);
snapshot.Len = vehicleLength(1);
snapshot.Weight = vehicleMass(1);
snapshot.WhlBas = wheelbase(1);
snapshot.Width = vehicleWidth(1);
snapshot.SteerWhlAgRat = steeringRatio(1);
snapshot.SingleTrackMomentOfInertia = momentOfInertia(1);
snapshot.WhlRadius = wheelRadius(1);
end

function validateVehicleParameter(values, lowerBound, upperBound, name)
if any(~isfinite(values)) || any(values < lowerBound) || any(values > upperBound)
    error("CAReplay:InvalidVehicleParameter", ...
        "Veh/swp1 field '%s' is outside the validated range [%g, %g].", ...
        name, lowerBound, upperBound);
end
end

function output = makeBaselineSignalsConstant(input, stopTime)
output = input;
names = fieldnames(input);
for nameIndex = 1:numel(names)
    name = names{nameIndex};
    value = input.(name);
    if ~isa(value, "timeseries")
        continue;
    end
    if isempty(value.Data)
        error("CAReplay:EmptyBaseline", ...
            "Baseline replay signal '%s' is empty.", name);
    end
    initialValue = value.Data(1, :);
    data = repmat(initialValue, 2, 1);
    output.(name) = makeTimeseries(data, [0; stopTime]);
end
end

function output = signal(payload, time, offset, type)
output = makeTimeseries(decodeScalar(payload, offset, type), time);
end

function values = decodeScalar(payload, offset, type)
bytesPerValue = typeBytes(type);
if offset < 0 || offset + bytesPerValue > size(payload, 1)
    error("CAReplay:InvalidFieldOffset", ...
        "Field offset %d with type %s exceeds payload size %d.", ...
        offset, type, size(payload, 1));
end
bytes = payload(offset + (1:bytesPerValue), :);
values = typecast(bytes(:), type);
values = reshape(values, [], 1);
end

function count = typeBytes(type)
switch type
    case {"uint8", "int8", "logical"}
        count = 1;
    case {"uint16", "int16"}
        count = 2;
    case {"uint32", "int32", "single"}
        count = 4;
    case {"uint64", "int64", "double"}
        count = 8;
    otherwise
        error("CAReplay:UnsupportedType", "Unsupported PACK field type '%s'.", type);
end
end

function output = makeTimeseries(data, time)
output = timeseries(data, time);
output = setinterpmethod(output, "zoh");
end

function output = typedTimeseries(data, time, template)
data = cast(data, "like", template.Data);
output = makeTimeseries(data, time);
end

function output = constantBusSeries(input, time)
if isstruct(input)
    output = input;
    for elementIndex = 1:numel(input)
        names = fieldnames(input(elementIndex));
        for nameIndex = 1:numel(names)
            name = names{nameIndex};
            output(elementIndex).(name) = constantBusSeries( ...
                input(elementIndex).(name), time);
        end
    end
    return;
end

sampleSize = size(input);
data = repmat(reshape(input, [1, sampleSize]), ...
    [numel(time), ones(1, numel(sampleSize))]);
output = makeTimeseries(data, time);
end
