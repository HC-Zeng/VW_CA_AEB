%% Function configuration
AEB_Cfg = true;
EBA_Cfg = true;
FCW_Cfg = true;
PreFill_Cfg = true;
AWB_Cfg = false;
MAI_Cfg = false;
%
Ce_CA_UseFMSts=true;
%
%% CA scenario define
Ce_CA_DrvrSide=int8(1);
Ce_CA_CrossVehCfg=true;
Ce_CA_LTAPHostTurnCfg=true;
Ce_CA_LTAPPrimTrgtTurnCfg=false;
Ce_CA_CrossPWTCfg=true;
Ce_CA_CrossPedfg=true;
Ce_CA_MultiTrgtCfg=false;
Ce_CA_OncomingPedCfg=true;
Ce_CA_OncomingVehCfg=true;
Ce_CA_OncomingPWTCfg=true;

%% Leap A10 Vehicle Parameters
Ce_CA_VehWhlBase=single(2.59);
Ce_CA_VehSteerWhlRat=single(14.2);
Ce_CA_VehSteerGradt=single(0.0031);
Ce_CA_VehLength=single(4.24);
Ce_CA_VehWidth=single(1.79);
Ce_CA_VehRearToFrntBumper=single(3.42);
Ce_CA_VehMinTurnRadius=single(5);
%
%% Common Object boundary dimension
Ce_CA_CommVehWidth=single(2.2);
Ce_CA_CommVehLength=single(5.5);
Ce_CA_CommTruckWidth=single(3.5);
Ce_CA_CommTruckLength=single(10);
% The MaxiEye Object perception cannot distinguish the
% [Bike/E-bike/MotorCycle]
% So use the Max-MotorCyc Veh-parameters instead of the other two;
Ce_CA_CommMotorCycWidth=single(1.2);
Ce_CA_CommMotorCycLength=single(2.5);
Ce_CA_CommEBikeWidth=single(1.0);
Ce_CA_CommEBikeLength=single(2.5);
Ce_CA_CommBikeWidth=single(1.0);
Ce_CA_CommBikeLength=single(2.5);
%
Ce_CA_CommPedWidth=single(1.0);
Ce_CA_CommPedLength=single(1.0);
%
Ce_CA_CommObjMaxLgtDis=single(120);
Ce_CA_MaxRoadWidthForOncoming=single(3.75);
Ce_CA_RoadCurvThdForOncoming=single(0.001);
%%
SampleTi=single(0.025);
CallFrequency=single(1/0.025);
%% CA function parameters
Ke_CA_AEBCoolDwnTi=single(10);
%
Ce_CA_MinDecelLim=single(-12);
Ce_CA_AEBMinDecelLim=single(-10);
Ke_CA_AWBActvVehSpdkph=single(30);
Ce_CA_VehStdstlDeactvAEBReq=false;
%
Ke_CA_CurvCalcWght=single([0 1]);
Ke_CA_CurvCalcWghtSpd=single([11 14]);
%
Ke_CA_CurvLimVal=single([0.14 0.14 0.05 0.023 0.01 0.01]);
Ke_CA_CurvLimSpd=single([0 3 6 9 12 15]);
%
Ke_CA_DecelReqIncLim=single(25);
Ke_CA_DecelReqDecLim=single(-25);
%
Ce_CA_VehSpdInhDetctTi=single(0.05);
Ce_CA_SteerAngInhFCW = single(1.57);
Ce_CA_SteerAngInhDetctTi=single(0.075);
Ce_CA_SteerAngRateInhFCW = single(2.61);
Ce_CA_SteerAngRateInhDetctTi=single(0.075);
Ce_CA_TurnRadiusInhDetctTi=single(0.25);
Ce_CA_AcclPedlInhDetctTi=single(0.1);
%
Ce_CA_AEBDelayOffTi=single(1);
%
%Ke_CA_EBABrkDecelDetcTi=single(0.1);
%
Ke_CA_TTCThdVehSpdForEBA=single([0 10 20 30 40 50 60 80 100]);
%Ke_CA_TTCThdForEBA=single([0.5 1.5 1.8 2.1 2.2 2.4 2.6 3.0 3.6]);
%
Ke_CA_EBAGainfct = single(2);
Ke_CA_EBAVlgtActChkThd = single(-1);
%
Ke_CA_TTCThdVehSpdForFCW=single([0 10 20 30 40 50 60 80 100]);
Ke_CA_TTCThdForFCW=single([0.7 1.7 2.1 2.3 2.5 2.7 2.8 3.0 3.6]);
%
Ke_CA_TTCThdVehSpdForPrefill=single([0 10 20 30 40 50 60 80 100]);
Ke_CA_TTCThdForPrefill=single([0.5 1.5 1.6 1.7 1.8 2.0 2.3 2.5 3.0]);
%
Ke_CA_TTCThdVehSpdForAWB=single([0 10 20 30 40 50 60 80 100]);
Ke_CA_TTCThdForAWB=single([0.5 1.3 1.5 1.6 1.7 1.8 2.1 2.3 3.0]);
%
Ke_CA_FCWUseBrkDecelEnbl = false;
Ke_CA_PrefillPlngrPrssEnbl = single(3);% bar Bypass logic Reserved
Ke_CA_PrefillPlngrPrssInh = single(10);% bar Bypass logic Reserved
Ke_CA_PrefillPlngrPrssDetcTi = single(0.075);
%
% Ke_CA_DecelReqCalcBrkDelay=single(0.2);
%
%Safety margin parameters
% Ke_CA_ObjCarLgtOfstSafeMargin=single([0.1 0.3 0.5 0.7 0.7 0.7 0.7]);
% Ke_CA_ObjTruckLgtOfstSafeMargin=single([0.15 0.4 0.6 0.7 0.7 0.7 0.7]);
% Ke_CA_ObjPTWLgtOfstSafeMargin=single([0.1 0.2 0.4 0.5 0.6 0.7 0.7]);
% Ke_CA_ObjPedLgtOfstSafeMargin=single([0.1 0.2 0.4 0.5 0.6 0.7 0.7]);
% Ke_CA_ObjLgtDisSafeMargin=single([0.1 2.5 5 7 10 15 20]);
%
Ce_CA_UsePrdtTTCCalcRadius =true;
%% scenario check parameters
Ce_CA_CurvThdForObjLowCurv =single(0.0125);
Ce_CA_VLgtForObjTurnCurvTbl =single([4 8 10]);
Ce_CA_ObjTurnCurvThd =single([0.0500 0.0300 0.0250]);
Ce_CA_ObjOncomHeadThd =single(2.35);
Ce_CA_MinObjOncomTrunHeadThd =single(2.77);
%
BufferHeadingCalc        = single(4);
InitYawRateVecLen = uint8(BufferHeadingCalc * CallFrequency);
InitYawRateVec       = zeros(InitYawRateVecLen, 1, 'single');
%
Ce_CA_TiDlyForCurvThdForInhg=single(2);
Ce_CA_VLgtCurvIntvForMovgToSelf=single([0 3.5000 4.5000 6 10 15 25 30]);
Ce_CA_CurvIntvForMovgToSelf=single([0.0270 0.0270 0.0250 0.0250 0.0250 0.0240 0.0240 0.0240]);
Ce_CA_CurvThdInhForMovgToSelf=single(0.001);
Ce_CA_TiForNoTurn=single(2.5);
Ce_CA_CurvSelfThdTurnDetnForVehMovgToSelf=single(0.0095);
Ce_CA_CurvSelfHystTurnDetnForVehMovgToSelf=single(0.002);
Ce_CA_TiForPinSteerAngSpd=single(2);
Ce_CA_MinPinSteerAngSpdForVehMovgToSelf=single(0.95);
Ce_CA_TiForPinSteerAngSpdInh=single(2);
%
Ce_CA_TiPrdtVehSpd=single(1);
Ce_CA_DrvrBrkDecelMin=single(1);
Ce_CA_MaxSpdInhbBrk=single(3.33);
Ce_CA_SpdPrdtInhbBrk=single(1.1);
Ce_CA_DisInhForVehBrk=single(1.1);
Ce_CA_RelSpdInhForVehBrk=single(1.0);
%
Ce_CA_EnblScpHeadingCorr =false;
Ce_CA_ScpObjSpdThdForHeadCorr =single(4.5);
Ce_CA_SpdThdForSlowByc = single(2.7);
Ce_CA_SpdThdForPTWChange = single(3.88);
%
%DrvrActn
Ce_CA_TiMaxVehFlwIn = single(3.8);
Ce_CA_VRelDiffVehFlwIn =single(2);
Ce_CA_AcclMinVehFlwIn =single(-0.5);
Ce_CA_AcclMaxVehFlwIn =single(0.7);
Ce_CA_TiMaxVehClsIn = single(2.5);
Ce_CA_VRelDiffVehClsIn =single(-1);
Ce_CA_VMinehClsIn =single(12);
Ce_CA_ALgtReqMinThrPedlRels =single(-2);
Ce_CA_ALgtReqMinBrkPedlPsd =single(-3);
Ce_CA_AReqLgtMinForTtgt =single(-2);
Ce_CA_EgoALgtForTrgt =single(1.5);
%%
Ce_CA_PahSegNr =4;
Ce_CA_PahSegNrArray = single(1:Ce_CA_PahSegNr);
Ce_CA_PahTiNrSample =int16(150);
Ce_CA_PrdtSampleTi =single(0.02);
Ce_CA_PrdtMaxTi =single(0.02);
%% TTC Limit Thd of Cmbb
Ce_CA_PreBrkTTCLimThd_A10=[0.7000 1.1000 1.1500 1.2000 1.3000 1.3500 1.4000 1.4500 2 2.6000 3.6000];
Ce_CA_PreBrkTTCLimThd_A05=[0.7000 1.1000 1.1500 1.2000 1.3000 1.3500 1.4000 1.4500 2 2.6000 3.6000];
%
Ce_CA_PreBrkTTCLimThdStatn_A10=[0.7500 0.8500 0.9000 1 1.1500 1.2500 1.4000 1.6000 2 2.6000 3.6000];
Ce_CA_PreBrkTTCLimThdStatn_A05=[0.7500 0.8500 0.9000 1 1.1500 1.2500 1.4000 1.6000 2 2.6000 3.6000];
%
Ce_CA_PreBrkTTCLimThdVRU_A10=[0.7000 0.8000 0.8500 1 1.1000 1.3000 1.5000 1.7000 2 2 2];
Ce_CA_PreBrkTTCLimThdVRU_A05=[0.7000 0.8000 0.8500 1 1.1000 1.3000 1.5000 1.7000 2 2 2];
%
Ce_CA_PreBrkTTCLimThdVRUStatn_A10=[0.7000 0.8000 0.8500 1 1.1000 1.3000 1.5000 1.7000 2 2 2];
Ce_CA_PreBrkTTCLimThdVRUStatn_A05=[0.7000 0.8000 0.8500 1 1.1000 1.3000 1.5000 1.7000 2 2 2];
%
Ce_CA_FullBrkTTCLimThd_A10=[0.6500 1.0500 1.1000 1.1500 1.2000 1.2500 1.3000 1.3500 1.8000 2.2000 3.6000];
Ce_CA_FullBrkTTCLimThd_A05=[0.6500 1.0500 1.1000 1.1500 1.2000 1.2500 1.3000 1.3500 1.8000 2.2000 3.6000];
%
Ce_CA_FullBrkTTCLimThdStatn_A10=[0.5000 0.7000 0.8000 0.9000 1.0500 1.2000 1.3000 1.5000 1.8000 1.8000 1.8000];
Ce_CA_FullBrkTTCLimThdStatn_A05=[0.5000 0.7000 0.8000 0.9000 1.0500 1.2000 1.3000 1.5000 1.8000 1.8000 1.8000];
%
Ce_CA_FullBrkTTCLimThdVRU_A10=[0.5000 0.7000 0.8000 0.9000 1.0500 1.2000 1.3000 1.5000 1.8000 1.8000 1.8000];
Ce_CA_FullBrkTTCLimThdVRU_A05=[0.5000 0.7000 0.8000 0.9000 1.0500 1.2000 1.3000 1.5000 1.8000 1.8000 1.8000];
%
Ce_CA_FullBrkTTCLimThdVRUStatn_A10=[0.5800 0.5800 0.6200 0.6500 0.9000 1.3500 1.5000 1.7000 1.8000 2.2000 3.6000];
Ce_CA_FullBrkTTCLimThdVRUStatn_A05=[0.5800 0.5800 0.6200 0.6500 0.9000 1.3500 1.5000 1.7000 1.8000 2.2000 3.6000];
%% BTN Thd of Cmbb
Ce_CA_PreBrkBTNThd_A10=[-3.2000 -3.5000 -4.5000 -5 -5 -5.2000 -5.5000 -5.8000 -6];
Ce_CA_PreBrkBTNThd_A05=[-3.2000 -3.5000 -4.5000 -5 -5 -5.2000 -5.5000 -5.8000 -6];
%
Ce_CA_PreBrkBTNThdStatn_A10=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
Ce_CA_PreBrkBTNThdStatn_A05=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
%
Ce_CA_PreBrkBTNThdVRU_A10=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
Ce_CA_PreBrkBTNThdVRU_A05=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
%
Ce_CA_PreBrkBTNThdVRUStatn_A10=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
Ce_CA_PreBrkBTNThdVRUStatn_A05=[-3.2000 -3.5000 -4.5000 -5 -5 -5 -5 -5.5000 -5.8000];
%
Ce_CA_FullBrkBTNThd_A10=[-3.7000 -4 -5 -6 -6.5000 -7.5000 -8 -8.5000 -8.5000];
Ce_CA_FullBrkBTNThd_A05=[-3.7000 -4 -5 -6 -6.5000 -7.5000 -8 -8.5000 -8.5000];
%
Ce_CA_FullBrkBTNThdStatn_A10=[-3.7000 -5 -5.5000 -6 -6.3000 -6.5000 -6.8000 -7.2000 -8.5000];
Ce_CA_FullBrkBTNThdStatn_A05=[-3.7000 -5 -5.5000 -6 -6.3000 -6.5000 -6.8000 -7.2000 -8.5000];
%
Ce_CA_FullBrkBTNThdVRU_A10=[-3.7000 -5.9000 -6.3000 -6.6000 -6.6000 -6.8000 -7 -7.2000 -7.5000];
Ce_CA_FullBrkBTNThdVRU_A05=[-3.7000 -5.9000 -6.3000 -6.6000 -6.6000 -6.8000 -7 -7.2000 -7.5000];
%
Ce_CA_FullBrkBTNThdVRUStatn_A10=[-3.7000 -5.9000 -6.3000 -6.6000 -6.6000 -6.8000 -7 -7.2000 -7.5000];
Ce_CA_FullBrkBTNThdVRUStatn_A05=[-3.7000 -5.9000 -6.3000 -6.6000 -6.6000 -6.8000 -7 -7.2000 -7.5000];