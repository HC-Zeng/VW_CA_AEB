classdef OvrtkSts< Simulink.IntEnumType
    

    % IGNORE_FOR_COVERAGE

    enumeration
        NoOvrtk         (0)
        OvrtkPsbl       (1)
        OvrtkInit       (2)
        OvrtkInProgs    (3)
        EndOvrtk        (4)
    end

    methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of overtaking Sts.';
        end

        function retVal = getDefaultValue()
            retVal = OvrtkSts.NoOvrtk;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
end
