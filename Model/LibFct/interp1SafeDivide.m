function interpolatedY = interp1SafeDivide(breakpoints, functionValues, evaluationPoints)
    %% interp1SafeDivide

    numberOfBreakpoints = uint8(numel(breakpoints));
    if breakpoints(2) < breakpoints(1)
        % Breakpoints are assumed to be in strictly decreasing order
        increasingBreakpoints = breakpoints(numberOfBreakpoints:-1:1);
        updatedFunctionValues = functionValues(numberOfBreakpoints:-1:1);
    else
        increasingBreakpoints = breakpoints;
        updatedFunctionValues = functionValues;
    end

    interpolatedY = zeros(size(evaluationPoints), 'single');
    numberOfEvaluationPoints = uint8(numel(evaluationPoints));
    for im = 1:numberOfEvaluationPoints
        if evaluationPoints(im) <= increasingBreakpoints(1)

            interpolatedY(im) = updatedFunctionValues(1);
        elseif evaluationPoints(im) >= increasingBreakpoints(end)

            interpolatedY(im) = updatedFunctionValues(end);
        else

            interval = binarySearch(increasingBreakpoints, evaluationPoints(im));

            if interval > numberOfBreakpoints - uint8(1)
                interval = numberOfBreakpoints - uint8(1);
            end
            deltaX = increasingBreakpoints(interval + 1) - increasingBreakpoints(interval);
            weight = SafeDivide(evaluationPoints(im) - ...
                increasingBreakpoints(interval), deltaX, 'single');

            if weight >= single(1)
                interpolatedY(im) =  updatedFunctionValues(interval + 1);
            elseif weight <= single(0)
                interpolatedY(im) =  updatedFunctionValues(interval);
            else
                interpolatedY(im) = updatedFunctionValues(interval) * (1 - weight) + ...
                    updatedFunctionValues(interval + 1) * weight;
            end
        end
    end
end
