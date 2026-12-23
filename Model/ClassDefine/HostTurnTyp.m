classdef HostTurnTyp < Simulink.IntEnumType

    enumeration
        Unknown     (0)
        Straight    (1)
        Left        (2)
        Right       (3)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of HostTurnTyp.';
        end

        function retVal = getDefaultValue()
            retVal = HostTurnTyp.Unknown;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end