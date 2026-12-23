classdef CurrSt < Simulink.IntEnumType
    enumeration
        ACPE_Off (0)
        ACPE_Pas  (1)
        ACPE_Stdby (2)
        ACPE_Active (3)
        ACPE_Post (4)
        ACPE_Err (5)
    end
    methods (Static = true)
        
        function retVal = getDescription()
            retVal = 'Type definition of ACPE CurrSt.';
        end
        
        function retVal = getDefaultValue()
            retVal = CurrSt.ACPE_Off;
        end
        
        function retVal = addClassNameToEnumNames()
            retVal = true;
        end
        
    end
end