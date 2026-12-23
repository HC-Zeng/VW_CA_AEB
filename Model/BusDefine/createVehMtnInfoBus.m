function createVehMtnInfoBus()
% 
VehMtnInfoBus = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. Curv
elems(1) = Simulink.BusElement;
elems(1).Name = 'Curv';
elems(1).DataType = 'single';
elems(1).Dimensions = 1;
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. LatJerk
elems(2) = Simulink.BusElement;
elems(2).Name = 'LatJerk';
elems(2).DataType = 'single';
elems(2).Dimensions = 1;

% 3. Stationary
elems(3) = Simulink.BusElement;
elems(3).Name = 'Stationary';
elems(3).DataType = 'boolean';
elems(3).Dimensions = 1;

% 
VehMtnInfoBus.Elements = elems;


assignin('base', 'VehMtnInfo', VehMtnInfoBus);

end