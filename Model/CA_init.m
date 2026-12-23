%% clean the workspace
% clc
% restoredefaultpath;
% clearvars;
% close all;
% Simulink.data.dictionary.closeAll;
% Simulink.clearIntEnumType;
% clear;
% h = waitbar(0,'Please wait...');
%% 
addpath(genpath('.\BusDefine'))
addpath(genpath('.\ClassDefine'))
addpath(genpath('.\DataTypeDefine')) %add certain path
addpath(genpath('.\LibFct'))
addpath(genpath('.\Model'))%add certain path
addpath(genpath('.\Cal'))%add certain path
%rmpath(genpath('.\slprj')) %delete a certain path
%% load the parameters
createCAHostTrajBus;
createCAPathEstiBus;
createCAPathGeoBus;
createEgoVehDataBus;
createIBCWheelInfoBus;
createPrimObjInfoBus;
createScenarioCfgBus;
createScenarioDefineIBus;
createTTCThdLvlBus;
createVehMtnInfoBus;
createPrimObjLaneInfoBus;
run CA_Const.m;
run CA_DataTypesDefine.m;
run CA_defineIntEnumTypes.m;
run CA_Cal.m;
run ME_CFG.m;
% run MeSigList.m;
% run ACPE_Cal.m;
% close(h)
%% 
% targetFolder = '.\Model';
% cd(targetFolder);

%% open the mdoel
% h = waitbar(0.5,'Almost Ready...');
open CA.slx;
% close(h)
% clear h
%%
% run refresh_customizations.m;
%% load the model OK
%ff=msgbox('Load the model successfully');
%pause(1);
% close (ff)
% clear ff