function createCAHostTrajBus()
% 
CAHostTraj = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. curvature
elems(1) = Simulink.BusElement;
elems(1).Name = 'Curv';
elems(1).DataType = 'single';
elems(1).Dimensions = 1;
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. curvatureRate
elems(2) = Simulink.BusElement;
elems(2).Name = 'CurvRate';
elems(2).DataType = 'single';
elems(2).Dimensions = 1;
elems(2).DimensionsMode = 'Fixed';
elems(2).SampleTime = -1;
elems(2).Complexity = 'real';

% 3. distanceInTrajectory
elems(3) = Simulink.BusElement;
elems(3).Name = 'DisInTraj';
elems(3).DataType = 'single';
elems(3).Dimensions = [150,1];
elems(3).DimensionsMode = 'Fixed';
elems(3).SampleTime = -1;
elems(3).Complexity = 'real';

%
% 4. egoPathGeometry
elems(4) = Simulink.BusElement;
elems(4).Name = 'EgoTrajGeo';
elems(4).DataType = 'Bus:CAPathGeo';
elems(4).Dimensions = 1;
elems(4).DimensionsMode = 'Fixed';
elems(4).SampleTime = -1;
elems(4).Complexity = 'real';
%
% 5. nextStubIndex
elems(5) = Simulink.BusElement;
elems(5).Name = 'NSI';
elems(5).DataType = 'uint8';
elems(5).Dimensions = 1;
elems(5).DimensionsMode = 'Fixed';
elems(5).SampleTime = -1;
elems(5).Complexity = 'real';
%
% 5. turnType
elems(6) = Simulink.BusElement;
elems(6).Name = 'HostTurnType';
elems(6).DataType = 'Enum:HostTurnTyp';
elems(6).Dimensions = 1;
elems(6).DimensionsMode = 'Fixed';
elems(6).SampleTime = -1;
elems(6).Complexity = 'real';

% 
CAHostTraj.Elements = elems;


assignin('base', 'CAHostTraj', CAHostTraj);

end