projectFolder = fileparts(fileparts(mfilename('fullpath')));
caFolder = fileparts(projectFolder);
cmFolder = 'C:\IPG\carmaker\win64-14.1.2';
cd(caFolder);
run(fullfile(caFolder, 'CA_init.m'));
cd(fullfile(projectFolder, 'src_cm4sl'));
addpath(pwd);
cmenv;

if ~exist('IDT_SysSigGrp_MPC_32F_APP', 'var')
    outputNames = {'MPC_32F_AEBaxTarAEB', 'MPC_32F_EBADecelerationControl', ...
        'MPC_32F_Prefill', 'MPC_32F_AWBRequest', 'MPC_32F_ABARequest', ...
        'MPC_32F_ABALevel', 'MPC_32F_AEBDecCtrlRequest', 'MPC_32F_AWBLevel', ...
        'MPC_32F_RequestESCHoldVehicle', 'MPC_32F_ISLC_Sts', ...
        'MPC_32F_ELK_status', 'MPC_32F_ISLC_Warnning', 'MPC_32F_LDP_Audio_Break', ...
        'MPC_32F_AliveCounter', 'MPC_32F_CheckSum'};
    outputTypes = {'single', 'boolean', 'boolean', 'boolean', 'boolean', ...
        'uint8', 'boolean', 'uint8', 'boolean', 'boolean', 'uint8', ...
        'boolean', 'uint8', 'uint8', 'uint8'};
    outputElements(1, numel(outputNames)) = Simulink.BusElement;
    for elementIndex = 1:numel(outputNames)
        outputElements(elementIndex).Name = outputNames{elementIndex};
        outputElements(elementIndex).DataType = outputTypes{elementIndex};
    end
    IDT_SysSigGrp_MPC_32F_APP = Simulink.Bus;
    IDT_SysSigGrp_MPC_32F_APP.Elements = outputElements;
end

CM_CA_SampleTime = 0.025;
CM_CA_TargetLength = 4.28;
CM_CA_TargetWidth = 1.82;
CM_CA_RearAxleX = 0.863;
CM_CA_FrontX = 4.28;
CM_CA_SocSeed = Simulink.Bus.createMATLABStruct('CAH_ActiveSafety');
CM_CA_VehSeed = Simulink.Bus.createMATLABStruct('VehBusIn');
CM_CA_ObjSeed = Simulink.Bus.createMATLABStruct('FusedFrontObject');
CM_CA_RoadSeed = Simulink.Bus.createMATLABStruct('RoadPath');
CM_CA_HmiSeed = Simulink.Bus.createMATLABStruct('HmiConfig_FromDDS_T');
CM_CA_LaneSeed = Simulink.Bus.createMATLABStruct('LaneAssignedFrontObjects');
CM_CA_ParamSeed = Simulink.Bus.createMATLABStruct('VehParam_Tx');
CM_CA_EgoSeed = Simulink.Bus.createMATLABStruct('EgoVehicleState');
CM_CA_VisnSeed = Simulink.Bus.createMATLABStruct('RoadInfo_T');

CM_CA_VehSeed.SysSigGrp_MMI_385.MMI_385_AEBEnable = uint8(2);
CM_CA_VehSeed.SysSigGrp_MMI_385.MMI_385_PCWSwitch = uint8(2);
CM_CA_HmiSeed.HmiConfig_fcw_sw = uint8(1);
CM_CA_VehSeed.SysSigGrp_VCU_341.VCU_341_ReadyLight = uint8(2);
CM_CA_VehSeed.SysSigGrp_VCU_342.VCU_342_GoalGear = uint8(3);
CM_CA_VehSeed.SysSigGrp_LBCM_294.LBCM_294_DriverSeatBeltStatus = uint8(2);
CM_CA_VehSeed.SysSigGrp_ESC_220.ESC_220_FLWheelDriveDirection = uint8(1);
CM_CA_VehSeed.SysSigGrp_ESC_220.ESC_220_FRWheelDriveDirection = uint8(1);
CM_CA_VehSeed.SysSigGrp_ESC_220.ESC_220_RLWheelDriveDirection = uint8(1);
CM_CA_VehSeed.SysSigGrp_ESC_220.ESC_220_RRWheelDriveDirection = uint8(1);
CM_CA_ParamSeed.AxleDstReToVehFrnt = single(CM_CA_FrontX - CM_CA_RearAxleX);
CM_CA_ParamSeed.Len = single(CM_CA_FrontX);
CM_CA_ParamSeed.Width = single(1.82);
CM_CA_ParamSeed.WhlBas = single(3.40 - CM_CA_RearAxleX);
CM_CA_EgoSeed.valid = TrueFalse.True;
CM_CA_ObjSeed.Properties(1).visionId = uint8(1);
CM_CA_ObjSeed.Properties(1).id = uint8(1);
CM_CA_ObjSeed.Properties(1).type = ObjectClass7.Car;
CM_CA_ObjSeed.Properties(1).referencePoint = ReferencePoint.refPointCenter;
CM_CA_ObjSeed.Properties(1).trackStatus = TrackStatus6.Upd;
CM_CA_ObjSeed.Properties(1).cmsConfidence = CmbbObjConfidence.BrkgRelbl;
CM_CA_ObjSeed.Properties(1).existenceConfidence = single(100);
CM_CA_ObjSeed.Properties(1).width = single(CM_CA_TargetWidth);
CM_CA_ObjSeed.Properties(1).length = single(CM_CA_TargetLength);
CM_CA_SocSeed.drt.DRT_ID = uint8(1);
CM_CA_SocSeed.drt.DRT_ObjectClass = uint8(1);
CM_CA_SocSeed.aebmon_state = uint8(1);

clear outputNames outputTypes outputElements elementIndex