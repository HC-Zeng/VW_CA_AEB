% %
Ke_ACPEForceEnblOut = AUTOSAR.Parameter;
Ke_ACPEForceEnblOut.Value = 0;
Ke_ACPEForceEnblOut.CoderInfo.StorageClass = 'ExportedGlobal';
Ke_ACPEForceEnblOut.CoderInfo.Alias = '';
Ke_ACPEForceEnblOut.CoderInfo.Alignment = -1;
Ke_ACPEForceEnblOut.Description = 'Force ACPE ,1 as true';
Ke_ACPEForceEnblOut.DataType = 'boolean';
Ke_ACPEForceEnblOut.Min = 0;
Ke_ACPEForceEnblOut.Max = 1;
Ke_ACPEForceEnblOut.DocUnits = '';
Ke_ACPEForceEnblOut.SwCalibrationAccess = 'ReadWrite';
Ke_ACPEForceEnblOut.DisplayFormat = '';
%
Ke_ACPE_ObjLatPosnLimit = AUTOSAR.Parameter;
Ke_ACPE_ObjLatPosnLimit.Value = 4.5;                     
Ke_ACPE_ObjLatPosnLimit.DataType = 'single'; 
Ke_ACPE_ObjLatPosnLimit.Min = -30;                    
Ke_ACPE_ObjLatPosnLimit.Max = 30;
Ke_ACPE_ObjLatPosnLimit.CoderInfo.StorageClass = 'ExportedGlobal';
Ke_ACPE_ObjLatPosnLimit.Dimensions = [1, 1];
Ke_ACPE_ObjLatPosnLimit.Description = 'ACPE_ObjLatPosnLimit';
%
Ke_ACPE_ObjLgtPosnLimit = AUTOSAR.Parameter;
Ke_ACPE_ObjLgtPosnLimit.Value = 2.0;                     
Ke_ACPE_ObjLgtPosnLimit.DataType = 'single'; 
Ke_ACPE_ObjLgtPosnLimit.Min = 0;                    
Ke_ACPE_ObjLgtPosnLimit.Max = 30;
Ke_ACPE_ObjLgtPosnLimit.CoderInfo.StorageClass = 'ExportedGlobal';
Ke_ACPE_ObjLgtPosnLimit.Dimensions = [1, 1];
Ke_ACPE_ObjLgtPosnLimit.Description = 'ACPE_ObjLgtPosnLimit';
%
Ka_ACPE_ObjTTCLimit = AUTOSAR.Parameter;
Ka_ACPE_ObjTTCLimit.Value = [1.2 1.5 1.78 1.9 2.2];                     
Ka_ACPE_ObjTTCLimit.DataType = 'single'; 
Ka_ACPE_ObjTTCLimit.Min = 0;                    
Ka_ACPE_ObjTTCLimit.Max = 5;
Ka_ACPE_ObjTTCLimit.CoderInfo.StorageClass = 'ExportedGlobal';
Ka_ACPE_ObjTTCLimit.Dimensions = [1, 5];
Ka_ACPE_ObjTTCLimit.Description = 'ACPE_ObjTTCLimit';
%
Ka_ACPE_ObjTTCLimitObjV = AUTOSAR.Parameter;
Ka_ACPE_ObjTTCLimitObjV.Value = [1.38 2.22 4.16 5.55 8.33];                     
Ka_ACPE_ObjTTCLimitObjV.DataType = 'single'; 
Ka_ACPE_ObjTTCLimitObjV.Min = 0;                    
Ka_ACPE_ObjTTCLimitObjV.Max = 55;
Ka_ACPE_ObjTTCLimitObjV.CoderInfo.StorageClass = 'ExportedGlobal';
Ka_ACPE_ObjTTCLimitObjV.Dimensions = [1, 5];
Ka_ACPE_ObjTTCLimitObjV.Description = 'ACPE_ObjTTCLimitObjV';
%
Ka_ACPE_VehSpd4CurvLimit = AUTOSAR.Parameter;
Ka_ACPE_VehSpd4CurvLimit.Value = [0 1.95 5.5 9 12 17];
Ka_ACPE_VehSpd4CurvLimit.DataType = 'single';
Ka_ACPE_VehSpd4CurvLimit.Min = 0;
Ka_ACPE_VehSpd4CurvLimit.Max = 55;
Ka_ACPE_VehSpd4CurvLimit.CoderInfo.StorageClass = 'ExportedGlobal';
Ka_ACPE_VehSpd4CurvLimit.Dimensions = [1, 6];
Ka_ACPE_VehSpd4CurvLimit.Description = 'ACPE_VehSpd4CurvLimit';
%
Ka_ACPE_CurvLimit = AUTOSAR.Parameter;
Ka_ACPE_CurvLimit.Value = [0.01 0.0066 0.0033 0.0025 0.0015 0.001];
Ka_ACPE_CurvLimit.DataType = 'single';
Ka_ACPE_CurvLimit.Min = 0;
Ka_ACPE_CurvLimit.Max = 0.2;
Ka_ACPE_CurvLimit.CoderInfo.StorageClass = 'ExportedGlobal';
Ka_ACPE_CurvLimit.Dimensions = [1, 6];
Ka_ACPE_CurvLimit.Description = 'ACPE_CurvLimit';
