function quotient = safeDivideSingleScalar(numerator, denominator)
    %% safeDivideSingleScalar
    coder.inline('always');
    % Get the max and min values of datatype single
    dataTypeMax = sqrt(realmax('single'));
    dataTypeMin = -sqrt(realmax('single'));

    % Test for division by zero and overflow
    if numerator == 0 && denominator == 0
        % 0/0
        quotient = single(0);
    else
        if denominator > abs(numerator) * (1 / dataTypeMax) ...
                || denominator < -abs(numerator) * (1 / dataTypeMax)
            % Normal division
            quotient = single(numerator / denominator);
            % Select output depending on the numerator
        elseif (numerator > 0 && denominator >= 0) || (numerator < 0 && denominator < 0)
            % Get the proper sign of the quotient when
            % -abs(numerator) * (1/dataTypeMax) <= denominator <= abs(numerator) * (1/dataTypeMax)
            % but not zero. Here the numerator and denominator have the same sign, which results in
            % a positive quotient.
            quotient = dataTypeMax;
        else
            % Get the proper sign of the quotient when
            % -abs(numerator) * (1/dataTypeMax) <= denominator <= abs(numerator) * (1/dataTypeMax)
            % but not zero. Here the numerator and denominator have different signs, which results
            % in a negative quotient.(numerator > 0 && denominator < 0) ||
            % (numerator < 0 && denominator >= 0)
            quotient = dataTypeMin;
        end
    end
end