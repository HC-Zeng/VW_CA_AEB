classdef FCWSts < Simulink.IntEnumType
    

    % IGNORE_FOR_COVERAGE

    enumeration
        Off         (0)
        Pas         (1)
        Stdby       (2)
        PreWarn     (3)
        Err         (4)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of FCWSts.';
        end

        function retVal = getDefaultValue()
            retVal = FCWSts.Off;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end
