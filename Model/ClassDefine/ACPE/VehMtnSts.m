classdef VehMtnSts <  Simulink.IntEnumType
    enumeration
        Prkg(0)
        StandStill (1)  
        DrvFwd (2)
        DrvBackw (3)
    end
        methods (Static = true)

        function retVal = getDescription()
            retVal = 'Type definition of VehMtnSts.';
        end

        function retVal = getDefaultValue()
            retVal = VehMtnSts.Prkg;
        end

        function retVal = addClassNameToEnumNames()
            retVal = true;
        end

    end
    
    
    
end