function interpolatedY = interp1Single(breakpoints, functionValues, evaluationPoints)
    %% interp1Single
    % Performs 1-D interpolation. The breakpoints shall be in a strictly increasing order.
    % For values outside the domain of the breakpoints the function value at either end point will be returned.
    %
    % * single [1xn] breakpoints      - _n >= 2, strictly increasing_
    % * single [1xn] functionValues   - _Same n as for breakpoints_
    % * single [1xm] evaluationPoints - _m >= 1_
    %
    % * Output:*
    % * single [1xm] interpolatedY    - _Will have the same length as evaluationPoints_
    
    coder.inline('always');
    % Initialize output.
    numberOfBreakpoints      = uint8(numel(breakpoints));
    numberOfEvaluationPoints = uint8(numel(evaluationPoints));
    interpolatedY            = zeros(size(evaluationPoints), 'single');

    for im = 1:numberOfEvaluationPoints
        if evaluationPoints(im) <= breakpoints(1)
            % If the evaluation point is below or at the minimum value in breakpoints the function
            % value at the minimum breakpoint is returned.
            interpolatedY(im) = functionValues(1);
        elseif evaluationPoints(im) >= breakpoints(end)
            % If the evaluation point is above or at the maximum value in breakpoints the function
            % value at the maximum breakpoint is returned.
            interpolatedY(im) = functionValues(end);
        else
            % Perform linear interpolation when
            % breakpoints(1) < evaluationPoint < breakpoints(end).
            interval = binarySearch(breakpoints, evaluationPoints(im));
            % The number of intervals is one less than the number of breakpoints, hence the
            % limitation. This check eliminates the "indexing out of array bounds"
            % error in bugfinder.
            interval = min(interval, numberOfBreakpoints - uint8(1));
            deltaX = breakpoints(interval + 1) - breakpoints(interval);
            weight = safeDivideSingleScalar( ...
                evaluationPoints(im) - breakpoints(interval), deltaX);
            % Make sure that 0 < weight < 1 when using the variable to avoid "absorbing float"
            % error in bugfinder. Weight == 0 happens if the evaluation point equals the lower limit
            % of the interval found by binary search. Weight == 1 occurs when the evaluation point
            % equals the upper limit found by binary search, this should not occur as it is the
            % lower limit of the next interval.
            if weight >= single(1)
                interpolatedY(im) =  functionValues(interval + 1);
            elseif weight <= single(0)
                interpolatedY(im) =  functionValues(interval);
            else
                interpolatedY(im) = functionValues(interval) * (1 - weight) + ...
                    functionValues(interval + 1) * weight;
            end
        end
    end
end