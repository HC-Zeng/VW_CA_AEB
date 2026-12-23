classdef SRFlipFlopImpl
 
    properties (SetAccess = private)
        prevQ = false;
        Q = false;
        notQ = true;
    end

    methods

        function obj = SRFlipFlop(obj, S, R)
            if ~S && ~R
                obj.Q = obj.prevQ;
                obj.notQ = not(obj.prevQ);
            end
            if ~S && R
                obj.Q = false;
                obj.notQ = not(obj.Q);
            end
            if S && ~R
                obj.Q = true;
                obj.notQ = not(obj.Q);
            end
            if S && R
                obj.Q = false;
                obj.notQ = false;
            end
            obj.prevQ = obj.Q;
        end

    end
end