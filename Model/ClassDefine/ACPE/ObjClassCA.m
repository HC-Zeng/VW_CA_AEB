classdef ObjClassCA < Simulink.IntEnumType
%
    enumeration
        UnknownClass          (0)
        Car                   (1)
        Truck                 (2)
        Motorcycle            (3)
        Pedestrian            (4)
        Bicycle               (5)
        Animal                (6)
        GenericObject         (7)
        VehicleOfUnknownClass (8)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of ObjectClass.';
        end

        function retVal = getDefaultValue()
            retVal = ObjClassCA.UnknownClass;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end