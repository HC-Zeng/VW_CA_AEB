function createPrimObjLaneInfoBus()
% 
PrimObjLaneInfoBus = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. LatPosnRoad
elems(1) = Simulink.BusElement;
elems(1).Name = 'LatPosnRoad';
elems(1).DataType = 'single';
elems(1).Dimensions = 1;
elems(1).DimensionsMode = 'Fixed';

% 2. LatPosnRoadCnfd
elems(2) = Simulink.BusElement;
elems(2).Name = 'LatPosnRoadCnfd';
elems(2).DataType = 'Enum:DataConfidenceLvl3';
elems(2).Dimensions = 1;
elems(2).DimensionsMode = 'Fixed';

% 
PrimObjLaneInfoBus.Elements = elems;


assignin('base', 'PrimObjLaneInfoBus', PrimObjLaneInfoBus);

end