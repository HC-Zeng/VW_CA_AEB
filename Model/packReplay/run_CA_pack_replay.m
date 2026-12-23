function simOut = run_CA_pack_replay(packFile, blfFile, dbcFile)
%RUN_CA_PACK_REPLAY Prepare PACK and BLF logs and simulate CA_pack_replay.
% With no PACK argument, use the only PACK file next to this function.
% BLF defaults to the matching basename; DBC must be unique next to PACK.

arguments
    packFile (1, 1) string = ""
    blfFile (1, 1) string = ""
    dbcFile (1, 1) string = ""
end

replayFolder = fileparts(mfilename("fullpath"));
if packFile == ""
    packFiles = dir(fullfile(replayFolder, "*.pack"));
    packFiles = packFiles(~[packFiles.isdir]);
    if numel(packFiles) ~= 1
        error("CAReplay:PACKSelection", ...
            "Expected exactly one PACK in '%s', but found %d. " + ...
            "Specify the PACK path: run_CA_pack_replay(packFile).", ...
            replayFolder, numel(packFiles));
    end
    packFile = fullfile(packFiles(1).folder, packFiles(1).name);
end

replay = prepare_CA_pack_replay(packFile, blfFile, dbcFile);
modelPath = fullfile(replayFolder, "CA_pack_replay.slx");
open_system(modelPath);
set_param("CA_pack_replay", "StopTime", string(replay.CAReplay_StopTime));
simOut = sim("CA_pack_replay");
end
