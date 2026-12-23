classdef AEBSts < Simulink.IntEnumType
    

    % IGNORE_FOR_COVERAGE

    enumeration
        Off         (0)
        Warning     (1)
        PreBrk      (2)
        FullBrk     (3)
        Stop        (4)
        Pas         (5)
        Stdby       (6)
        Err         (7)
        Stdstl      (8)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of AEBSts.';
        end

        function retVal = getDefaultValue()
            retVal = AEBSts.Off;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end
