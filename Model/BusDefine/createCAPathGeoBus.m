function createCAPathGeoBus()
% 
CAPathGeo = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. longPositionInEstimatedPath
elems(1) = Simulink.BusElement;
elems(1).Name = 'LgtPosnInEstiTraj';
elems(1).DataType = 'single';
elems(1).Dimensions = [150,1];
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. latPositionInEstimatedPath
elems(2) = Simulink.BusElement;
elems(2).Name = 'LatPosnInEstiTraj';
elems(2).DataType = 'single';
elems(2).Dimensions = [150,1];
elems(2).DimensionsMode = 'Fixed';
elems(2).SampleTime = -1;
elems(2).Complexity = 'real';

% 3. cosineOfHeading
elems(3) = Simulink.BusElement;
elems(3).Name = 'cosHeading';
elems(3).DataType = 'single';
elems(3).Dimensions = [150,1];
elems(3).DimensionsMode = 'Fixed';
elems(3).SampleTime = -1;
elems(3).Complexity = 'real';

%
% 4. sineOfHeading
elems(4) = Simulink.BusElement;
elems(4).Name = 'sinHeading';
elems(4).DataType = 'single';
elems(4).Dimensions = [150,1];
elems(4).DimensionsMode = 'Fixed';
elems(4).SampleTime = -1;
elems(4).Complexity = 'real';

% 
CAPathGeo.Elements = elems;


assignin('base', 'CAPathGeo', CAPathGeo);

end