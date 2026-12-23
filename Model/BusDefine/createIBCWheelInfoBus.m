function createIBCWheelInfoBus()
%
IBCWheelInfoBus = Simulink.Bus;
%
elementNames = { ...
    'IBC_FRWheelSpeedVD'; ...
    'IBC_FLWheelSpeedVD'; ...
    'IBC_RRWheelSpeedVD'; ...
    'IBC_RLWheelSpeedVD'; ...
    'IBC_RRWheelDirection'; ...
    'IBC_RLWheelDirection'; ...
    'IBC_FRWheelDirection'; ...
    'IBC_FLWheelDirection'};

elems = Simulink.BusElement.empty(numel(elementNames), 0);
for elementIndex = 1:numel(elementNames)
    elems(elementIndex, 1) = Simulink.BusElement;
    elems(elementIndex).Name = elementNames{elementIndex};
    elems(elementIndex).DataType = 'uint8';
    elems(elementIndex).Dimensions = 1;
    elems(elementIndex).DimensionsMode = 'Fixed';
    elems(elementIndex).SampleTime = -1;
    elems(elementIndex).Complexity = 'real';
end

IBCWheelInfoBus.Elements = elems;

assignin('base', 'IBCWheelInfoBus', IBCWheelInfoBus);

end