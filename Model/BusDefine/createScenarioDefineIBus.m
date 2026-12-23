function createScenarioDefineIBus()
% 
CAScenarioDefineBus = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. PrimTargetTurnsAcrossPath
elems(1) = Simulink.BusElement;
elems(1).Name = 'PrimTrgtTurnsAcrossPath';
elems(1).DataType = 'boolean';
elems(1).Dimensions = 1;

% 2. HostTurnsAcrossPath
elems(2) = Simulink.BusElement;
elems(2).Name = 'HostTurnsAcrossPath';
elems(2).DataType = 'boolean';
elems(2).Dimensions = 1;

% 3. TargetLowCurv
elems(3) = Simulink.BusElement;
elems(3).Name = 'PrimTrgtLowCurv';
elems(3).DataType = 'boolean';
elems(3).Dimensions = 1;

%4 TargetIsTurning
elems(4) = Simulink.BusElement;
elems(4).Name = 'PrimTrgtTurning';
elems(4).DataType = 'boolean';
elems(4).Dimensions = 1;
% 
%5 HeadOnNow
elems(5) = Simulink.BusElement;
elems(5).Name = 'HeadOnNow';
elems(5).DataType = 'boolean';
elems(5).Dimensions = 1;
% 
%6 TransformedTargetHeading
elems(6) = Simulink.BusElement;
elems(6).Name = 'PrimTransTargetHeading';
elems(6).DataType = 'single';
elems(6).Dimensions = 1;
% 
%7 TargetOncomingDuringHostTurn
elems(7) = Simulink.BusElement;
elems(7).Name = 'PrimTrgtOncomDurHostTurn';
elems(7).DataType = 'boolean';
elems(7).Dimensions = 1;
% 
%8 HostTurning
elems(8) = Simulink.BusElement;
elems(8).Name = 'HostTurning';
elems(8).DataType = 'boolean';
elems(8).Dimensions = 1;
% 
%9 HostTurning
elems(9) = Simulink.BusElement;
elems(9).Name = 'HostDrvrStraight';
elems(9).DataType = 'boolean';
elems(9).Dimensions = 1;
% 
% HostRecentlyInSCurve
elems(10) = Simulink.BusElement;
elems(10).Name = 'HostRecentlyInSCurve';
elems(10).DataType = 'boolean';
elems(10).Dimensions = 1;

% HostRecentlyInSCurve
elems(11) = Simulink.BusElement;
elems(11).Name = 'HostTurnedRecently';
elems(11).DataType = 'boolean';
elems(11).Dimensions = 1;

% HostRecentlyInSCurve
elems(12) = Simulink.BusElement;
elems(12).Name = 'HostStartedRecently';
elems(12).DataType = 'boolean';
elems(12).Dimensions = 1;

% HostRecentlyInSCurve
elems(13) = Simulink.BusElement;
elems(13).Name = 'RecentTurnOrStart';
elems(13).DataType = 'boolean';
elems(13).Dimensions = 1;

% HostRecentlyInSCurve
elems(14) = Simulink.BusElement;
elems(14).Name = 'RelPosnOKDuHostTurn';
elems(14).DataType = 'boolean';
elems(14).Dimensions = 1;

% HostRecentlyInSCurve
elems(15) = Simulink.BusElement;
elems(15).Name = 'HostLowCurv';
elems(15).DataType = 'boolean';
elems(15).Dimensions = 1;

% HostRecentlyInSCurve
elems(16) = Simulink.BusElement;
elems(16).Name = 'HostNotInSCurve';
elems(16).DataType = 'boolean';
elems(16).Dimensions = 1;

% HostRecentlyInSCurve
elems(17) = Simulink.BusElement;
elems(17).Name = 'PrimTrgtNotTurning';
elems(17).DataType = 'boolean';
elems(17).Dimensions = 1;
%
CAScenarioDefineBus.Elements = elems;
%
assignin('base', 'CAScenarioDefine', CAScenarioDefineBus);

end