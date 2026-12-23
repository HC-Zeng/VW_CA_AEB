classdef delayChangeFromFalseToTrue
 

    %% Properties.
    properties (Access = private)
        checkCounter
        limitInTicks
        tickNumber
        previousValue
    end

    properties (SetAccess = private)
        outputSignal
    end

    %% Methods.
    methods

        % Constructor.
        function obj = delayChangeFromFalseToTrue(delayTime, callFrequency)
            obj.checkCounter = false;
            obj.limitInTicks = uint32(delayTime * callFrequency);
            obj.tickNumber = uint32(0);
            obj.previousValue = true;
        end

        % Updating function.
        function obj = update(obj, inputSignal)

            % Start counting when the input signal changes from false to true.
            if obj.previousValue == false && inputSignal == true
                obj.checkCounter = true;
            end

            % Count ticks while the input signal is true.
            % Reset counter when the input signal goes to false.
            if inputSignal == true && obj.checkCounter
                obj.tickNumber = obj.tickNumber + uint32(1);
                obj.outputSignal = obj.tickNumber > obj.limitInTicks;
            else
                obj.checkCounter = false;
                obj.tickNumber = uint32(0);
                obj.outputSignal = inputSignal;
            end

            % Update previous value for the next tick.
            obj.previousValue = inputSignal;
        end

    end
end