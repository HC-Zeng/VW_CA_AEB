function createEgoVehDataBus()
% 
EgoVehDataInfo = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. Accl
elems(1) = Simulink.BusElement;
elems(1).Name = 'LgtV';
elems(1).DataType = 'single';
elems(1).Dimensions = 1;
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. Curv
elems(2) = Simulink.BusElement;
elems(2).Name = 'SteerWhlAng';
elems(2).DataType = 'single';
elems(2).Dimensions = 1;

% 3. Heading
elems(3) = Simulink.BusElement;
elems(3).Name = 'SteerWhlAngRate';
elems(3).DataType = 'single';
elems(3).Dimensions = 1;

% 4. LatAccl
elems(4) = Simulink.BusElement;
elems(4).Name = 'YawRate';
elems(4).DataType = 'single';
elems(4).Dimensions = 1;

% 5. LatPosn
elems(5) = Simulink.BusElement;
elems(5).Name = 'LgtAccl';
elems(5).DataType = 'single';
elems(5).Dimensions = 1;

% 6. LatV
elems(6) = Simulink.BusElement;
elems(6).Name = 'LatAccl';
elems(6).DataType = 'single';
elems(6).Dimensions = 1;
% 
EgoVehDataInfo.Elements = elems;


assignin('base', 'EgoVehDataInfo', EgoVehDataInfo);

end