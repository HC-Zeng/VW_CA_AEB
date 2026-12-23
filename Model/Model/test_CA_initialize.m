function test_CA_initialize
% Open-loop scenario: a 50 km/h host approaches a stationary target.
% SOC warnings and braking levels are synthetic inputs, not SOC outputs.

workspace = get_param('test_CA', 'ModelWorkspace');
time = (0:0.025:8)';
egoSpeed = single(50 / 3.6);
distance = max(single(115) - egoSpeed .* single(time), single(2));
ttc = distance ./ egoSpeed;

soc = Simulink.Bus.createMATLABStruct('CAH_ActiveSafety');
soc.aebmon_state = uint8(1);
soc.aeb_flag.AEB_FunConfig = uint32(1);
soc.aeb_flag.AEB_State = uint8(1);
soc.fcw_flag.FCW_State = uint8(1);
soc.fcw_flag.FCW_TargetId = uint8(1);
soc.drt.DRT_ID = uint8(1);
soc.drt.DRT_ObjectClass = uint8(1);
socSeries = constantBusSeries(soc);
socSeries.drt.DRT_TTC = zohSeries(ttc, time);
socSeries.fcw_dev.FCW_TTC = zohSeries(ttc, time);
socSeries.fcw_flag.FCW_WarningState = zohSeries(uint8(ttc <= 3), time);
socSeries.aeb_flag.AEB_PrefillReq = zohSeries(uint8(ttc <= 3), time);
socSeries.aeb_flag.AEB_Level = zohSeries(uint8(ttc <= 1.8) + uint8(ttc <= 1), time);

objects = Simulink.Bus.createMATLABStruct('FusedFrontObject');
objects.Properties(1).visionId = uint8(1);
objects.Properties(1).id = uint8(1);
objects.Properties(1).type = ObjectClass7.Car;
objects.Properties(1).motionPattern = MotionPattern2.Stationary;
objects.Properties(1).referencePoint = ReferencePoint.refPointRearCenter;
objects.Properties(1).cmsConfidence = CmbbObjConfidence.BrkgRelbl;
objects.Properties(1).fcwQly = Reliable3.Relbl;
objects.Properties(1).trackStatus = TrackStatus6.Upd;
objects.Properties(1).existenceConfidence = single(100);
objects.Properties(1).width = single(1.8);
objects.Properties(1).length = single(4.5);
objectSeries = constantBusSeries(objects);
objectSeries.States(1).longPosition = zohSeries(distance, time);

vehicle = Simulink.Bus.createMATLABStruct('IDT_CommVehSigs');
vehicle.Chassis.VehicleVelocity = egoSpeed;
vehicle.Powertrain.CurrentGear = uint8(3);
vehicle.Brake.IBCABPAviliable = uint8(1);
vehicle.Brake.IBCAEBdecAvailable = uint8(1);
vehicle.Cockpit.BCMON2CRelaySts = uint8(1);
vehicle.Body.DoorSwitchFrontLeft = uint8(1);
vehicle.Body.DoorSwitchFrontRight = uint8(1);
vehicle.Body.DoorSwitchRearLeft = uint8(1);
vehicle.Body.DoorSwitchRearRight = uint8(1);
vehicle.Body.ContactBootLid = uint8(1);
vehicle.Body.ContactFrontLid = uint8(1);
vehicle.Body.DriverSeatBeltSts = uint8(2);
vehicle.Body.ACUFRSeatBeltRSt = uint8(2);

hmi = Simulink.Bus.createMATLABStruct('HmiConfig_FromDDS_T');
hmi.HmiConfig_aeb_sw = uint8(1);
hmi.HmiConfig_fcw_sw = uint8(1);

ego = Simulink.Bus.createMATLABStruct('EgoVehicleState');
ego.valid = TrueFalse.True;
ego.VLgt = egoSpeed;

vehicleParameters = Simulink.Bus.createMATLABStruct('CarConfig_VehParam_Tx');
vehicleParameters.VehLen = single(4.5);
vehicleParameters.Width = single(1.8);
vehicleParameters.AxleDstReToVehFrnt = single(3.6);
vehicleParameters.WhlBas = single(2.7);
vehicleParameters.SteerWhlAgRat = single(15);

assignin(workspace, 'test_CA_soc', socSeries);
assignin(workspace, 'test_CA_objects', objectSeries);
assignin(workspace, 'test_CA_vehicle', vehicle);
assignin(workspace, 'test_CA_hmi', hmi);
assignin(workspace, 'test_CA_ego', ego);
assignin(workspace, 'test_CA_vehicleParameters', vehicleParameters);
end

function output = constantBusSeries(input)
if isstruct(input)
    output = input;
    for element = 1:numel(input)
        names = fieldnames(input(element));
        for index = 1:numel(names)
            name = names{index};
            output(element).(name) = constantBusSeries(input(element).(name));
        end
    end
else
    sampleSize = size(input);
    data = repmat(reshape(input, [1, sampleSize]), [2, ones(1, numel(sampleSize))]);
    output = zohSeries(data, [0; 8]);
end
end

function series = zohSeries(data, time)
series = setinterpmethod(timeseries(data, time), 'zoh');
end
