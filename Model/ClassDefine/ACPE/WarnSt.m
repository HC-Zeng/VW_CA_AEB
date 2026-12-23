classdef WarnSt < Simulink.IntEnumType
    enumeration
        NoWarn (0)
        WarnL1 (1)
        WarnL2 (2)
    end
    methods (Static = true)
        
        function retVal = getDescription()
            retVal = 'Type definition of ACPE WarnSt.';
        end
        
        function retVal = getDefaultValue()
            retVal = WarnSt.NoWarn;
        end
        
        function retVal = addClassNameToEnumNames()
            retVal = true;
        end
        
    end
end