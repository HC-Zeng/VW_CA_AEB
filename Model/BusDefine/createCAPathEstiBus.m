function createCAPathEstiBus()
% 
CAPathEsti = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. CtrlArrayLat
elems(1) = Simulink.BusElement;
elems(1).Name = 'CtrlArrayLat';
elems(1).DataType = 'single';
elems(1).Dimensions = [4,1];
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. CtrlArrayLgt
elems(2) = Simulink.BusElement;
elems(2).Name = 'CtrlArrayLgt';
elems(2).DataType = 'single';
elems(2).Dimensions = [4,1];
elems(2).DimensionsMode = 'Fixed';
elems(2).SampleTime = -1;
elems(2).Complexity = 'real';

% 3. TiArray
elems(3) = Simulink.BusElement;
elems(3).Name = 'TiArray';
elems(3).DataType = 'single';
elems(3).Dimensions = [2,1];
elems(3).DimensionsMode = 'Fixed';
elems(3).SampleTime = -1;
elems(3).Complexity = 'real';

% 
CAPathEsti.Elements = elems;


assignin('base', 'CAPathEsti', CAPathEsti);

end