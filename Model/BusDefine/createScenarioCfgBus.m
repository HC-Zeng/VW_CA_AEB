CAScenarioCfg = Simulink.Bus;

% 
elements = Simulink.BusElement;
elements(1) = Simulink.BusElement;
elements(1).Name = 'CrossVeh';
elements(1).DataType = 'boolean';
elements(1).Dimensions = 1;
elements(1).Description = '';

elements(2) = Simulink.BusElement;
elements(2).Name = 'LTAP_HostTurn';
elements(2).DataType = 'boolean';
elements(2).Dimensions = 1;
elements(2).Description = '';

elements(3) = Simulink.BusElement;
elements(3).Name = 'LTAP_PrimTrgtTurn';
elements(3).DataType = 'boolean';
elements(3).Dimensions = 1;
elements(3).Description = '';

elements(4) = Simulink.BusElement;
elements(4).Name = 'CrossPWT';
elements(4).DataType = 'boolean';
elements(4).Dimensions = 1;
elements(4).Description = '';

elements(5) = Simulink.BusElement;
elements(5).Name = 'MultiTrgt';
elements(5).DataType = 'boolean';
elements(5).Dimensions = 1;
elements(5).Description = '';

elements(6) = Simulink.BusElement;
elements(6).Name = 'OncomingPed';
elements(6).DataType = 'boolean';
elements(6).Dimensions = 1;
elements(6).Description = '';

elements(7) = Simulink.BusElement;
elements(7).Name = 'OncomingVeh';
elements(7).DataType = 'boolean';
elements(7).Dimensions = 1;
elements(7).Description = '';

elements(8) = Simulink.BusElement;
elements(8).Name = 'OncomingPWT';
elements(8).DataType = 'boolean';
elements(8).Dimensions = 1;
elements(8).Description = '';
% 
CAScenarioCfg.Elements = elements;
% 
assignin('base', 'CAScenarioCfg', CAScenarioCfg);
clear elements;