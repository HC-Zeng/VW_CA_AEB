replayFolder = fileparts(mfilename("fullpath"));
previousFolder = pwd;
folderCleanup = onCleanup(@() cd(previousFolder));
cd(replayFolder);

run(fullfile(replayFolder, "..\CA_init.m"));
set_param("CA", "ModelReferenceNumInstancesAllowed", "Single");

if ~evalin("base", "exist('IDT_SysSigGrp_MPC_32F_APP', 'var')")
    elementNames = { ...
        "MPC_32F_AEBaxTarAEB", "MPC_32F_EBADecelerationControl", ...
        "MPC_32F_Prefill", "MPC_32F_AWBRequest", ...
        "MPC_32F_ABARequest", "MPC_32F_ABALevel", ...
        "MPC_32F_AEBDecCtrlRequest", "MPC_32F_AWBLevel", ...
        "MPC_32F_RequestESCHoldVehicle", "MPC_32F_ISLC_Sts", ...
        "MPC_32F_ELK_status", "MPC_32F_ISLC_Warnning", ...
        "MPC_32F_LDP_Audio_Break", "MPC_32F_AliveCounter", ...
        "MPC_32F_CheckSum"};
    elementTypes = { ...
        "single", "boolean", "boolean", "boolean", "boolean", ...
        "uint8", "boolean", "uint8", "boolean", "boolean", ...
        "uint8", "boolean", "uint8", "uint8", "uint8"};
    busElements(1, numel(elementNames)) = Simulink.BusElement;
    for elementIndex = 1:numel(elementNames)
        busElements(elementIndex).Name = elementNames{elementIndex};
        busElements(elementIndex).DataType = elementTypes{elementIndex};
    end
    outputBus = Simulink.Bus;
    outputBus.Elements = busElements;
    assignin("base", "IDT_SysSigGrp_MPC_32F_APP", outputBus);
end

replayData = load(fullfile(replayFolder, "CA_replay_inputs.mat"));
replayNames = fieldnames(replayData);
for replayIndex = 1:numel(replayNames)
    assignin("base", replayNames{replayIndex}, replayData.(replayNames{replayIndex}));
end

clear busElements elementIndex elementNames elementTypes outputBus
clear replayData replayNames replayIndex replayFolder previousFolder folderCleanup