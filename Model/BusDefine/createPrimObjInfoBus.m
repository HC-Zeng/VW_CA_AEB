function createPrimObjInfoBus()
% 
PrimObjInfoBus = Simulink.Bus;
%
elems = Simulink.BusElement;

% 1. Accl
elems(1) = Simulink.BusElement;
elems(1).Name = 'Accl';
elems(1).DataType = 'single';
elems(1).Dimensions = 1;
elems(1).DimensionsMode = 'Fixed';
elems(1).SampleTime = -1;
elems(1).Complexity = 'real';

% 2. Curv
elems(2) = Simulink.BusElement;
elems(2).Name = 'Curv';
elems(2).DataType = 'single';
elems(2).Dimensions = 1;

% 3. Heading
elems(3) = Simulink.BusElement;
elems(3).Name = 'Heading';
elems(3).DataType = 'single';
elems(3).Dimensions = 1;

% 4. LatAccl
elems(4) = Simulink.BusElement;
elems(4).Name = 'LatAccl';
elems(4).DataType = 'single';
elems(4).Dimensions = 1;

% 5. LatPosn
elems(5) = Simulink.BusElement;
elems(5).Name = 'LatPosn';
elems(5).DataType = 'single';
elems(5).Dimensions = 1;

% 6. LatV
elems(6) = Simulink.BusElement;
elems(6).Name = 'LatV';
elems(6).DataType = 'single';
elems(6).Dimensions = 1;

% 7. LgtAccl
elems(7) = Simulink.BusElement;
elems(7).Name = 'LgtAccl';
elems(7).DataType = 'single';
elems(7).Dimensions = 1;

% 8. LgtPosn
elems(8) = Simulink.BusElement;
elems(8).Name = 'LgtPosn';
elems(8).DataType = 'single';
elems(8).Dimensions = 1;

% 9. LgtV
elems(9) = Simulink.BusElement;
elems(9).Name = 'LgtV';
elems(9).DataType = 'single';
elems(9).Dimensions = 1;

% 10. Spd
elems(10) = Simulink.BusElement;
elems(10).Name = 'Spd';
elems(10).DataType = 'single';
elems(10).Dimensions = 1;

% 11. MtnPat 
elems(11) = Simulink.BusElement;
elems(11).Name = 'MtnPat';
elems(11).DataType = 'Enum: MotionPattern2';  
elems(11).Dimensions = 1;

% 12. RefPnt
elems(12) = Simulink.BusElement;
elems(12).Name = 'RefPnt';
elems(12).DataType = 'Enum: ReferencePoint';  
elems(12).Dimensions = 1;

% 13. Typ 
elems(13) = Simulink.BusElement;
elems(13).Name = 'Typ';
elems(13).DataType = 'Enum: ObjectClass7';  
elems(13).Dimensions = 1;

% 14. Width
elems(14) = Simulink.BusElement;
elems(14).Name = 'Width';
elems(14).DataType = 'single';
elems(14).Dimensions = 1;

% 15. Len
elems(15) = Simulink.BusElement;
elems(15).Name = 'Len';
elems(15).DataType = 'single';
elems(15).Dimensions = 1;

% 16. DisLeLane
elems(16) = Simulink.BusElement;
elems(16).Name = 'DisLeLane';
elems(16).DataType = 'single';
elems(16).Dimensions = 1;

% 17. DisRiLane
elems(17) = Simulink.BusElement;
elems(17).Name = 'DisRiLane';
elems(17).DataType = 'single';
elems(17).Dimensions = 1;
%
% 18. ID
elems(18) = Simulink.BusElement;
elems(18).Name = 'ID';
elems(18).DataType = 'uint8';
elems(18).Dimensions = 1;
% 
elems(19) = Simulink.BusElement;
elems(19).Name = 'FusedID';
elems(19).DataType = 'uint8';
elems(19).Dimensions = 1;
%
% 
elems(20) = Simulink.BusElement;
elems(20).Name = 'CmbbCnfd';
elems(20).DataType = 'Enum:CmbbObjConfidence';
elems(20).Dimensions = 1;
%
% 
elems(21) = Simulink.BusElement;
elems(21).Name = 'existenceCnfd';
elems(21).DataType = 'uint8';
elems(21).Dimensions = 1;
%
% 
elems(22) = Simulink.BusElement;
elems(22).Name = 'TrackSts';
elems(22).DataType = 'Enum:TrackStatus6';
elems(22).Dimensions = 1;
PrimObjInfoBus.Elements = elems;


assignin('base', 'PrimObjInfoBus', PrimObjInfoBus);

end