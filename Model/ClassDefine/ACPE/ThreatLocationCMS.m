classdef ThreatLocationCMS <   Simulink.IntEnumType
    enumeration
        Frnot (0)
        Rear (1)
        None (2)
    end
    methods (Static = true)
        
        function retVal = getDescription()
            retVal = 'Type definition of ThreatLocationCMS.';
        end
        
        function retVal = getDefaultValue()
            retVal = ThreatLocationCMS.None;
        end
        
        function retVal = addClassNameToEnumNames()
            retVal = true;
        end
        
    end
end