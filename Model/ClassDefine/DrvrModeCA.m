classdef DrvrModeCA < Simulink.IntEnumType

    enumeration
        DrvrFree     (0)
        ClosingIn       (1)
        Following       (2)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of DrvrModeCA.';
        end

        function retVal = getDefaultValue()
            retVal = DrvrModeCA.DrvrFree;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end