classdef DrvrTransModeCA < Simulink.IntEnumType
%
    enumeration
        AcclToTrgt          (1)
        BrkForTrgt          (2)
        OvrtkTrgt           (3)
        NoChange            (4)
        LaneChange          (5)
        Cornering           (6)
        Braking             (7)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of DrvrTransModeCA.';
        end

        function retVal = getDefaultValue()
            retVal = DrvrTransModeCA.AcclToTrgt;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end