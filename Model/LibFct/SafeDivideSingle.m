function quotient = SafeDivideSingle(numerator, denominator)
    % SafeDivide performs an element-wise division of the input numerator and the input denominator
    % without the risk of getting a division by zero. Inputs can be either in scalar, vector or
    % matrix shape. If the numerator and/or the denominator are vectors, an element-wise division
    % will be performed. If the numerator and/or the denominator are vectors of different sizes, an
    % element-wise division is not possible and the output will be a vector of the smallest size of the
    % input and the output, but only containing zeros.
    %
    % *Function:* quotient = SafeDivideSingle(numerator, denominator)
    %
    % *Input:*
    % * numeric (scalar, m*n or n*m)    numerator
    % * numeric (scalar, m*n or n*m)    denominator
    %
    % *Output:*
    % * single (scalar, m*n or n*m)     quotient    the size of the quotient depends on the size of
    %                                               the inputs and it will be cast to datatype single
    %
    % Tested by Simulink Test

    coder.inline('always');

    if isscalar(numerator) && isscalar(denominator)
        % Both numerator and denominator scalars
        quotient = SafeDivision(numerator, denominator);

    elseif isscalar(numerator)
        % Numerator scalar and denominator vector
        quotient = zeros(size(denominator), 'single');
        for ii = 1:numel(denominator)
            quotient(ii) = SafeDivision(numerator, denominator(ii));
        end

    elseif isscalar(denominator)
        % Numerator vector and denominator scalar
        quotient = zeros(size(numerator), 'single');
        for ii = 1:numel(numerator)
            quotient(ii) = SafeDivision(numerator(ii), denominator);
        end

    elseif isequal(size(numerator), size(denominator))
        % Numerator and denominator vectors of the same size
        quotient = zeros(size(denominator), 'single');
        for ii = 1:numel(denominator)
            quotient(ii) = SafeDivision(numerator(ii), denominator(ii));
        end

    else
        % If the numerator and denominator are non-scalars of different sizes
        % an element-wise division is not possible. output is smalest vector
        % with zeros
        numeratorLength = length(numerator);
        denominatorLength = length(denominator);
        arrayLength = min(numeratorLength, denominatorLength);
        quotient = zeros(1, arrayLength, 'single');
    end

end

function quotient = SafeDivision(numerator, denominator)

    

    % Cast both numerator and denominator to chosen data type
    coder.inline('always');
    numerator   = cast(numerator, 'single');
    denominator = cast(denominator, 'single');

    % Find the max and min values of the selected data type
    dataTypeMax = sqrt(realmax('single'));
    dataTypeMin = -sqrt(realmax('single'));

    % Test for division by zero and overflow
    if numerator == 0 && denominator == 0
        % 0/0
        quotient = cast(0, 'single');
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
            quotient = single(dataTypeMax);
        else
            % Get the proper sign of the quotient when
            % -abs(numerator) * (1/dataTypeMax) <= denominator <= abs(numerator) * (1/dataTypeMax)
            % but not zero. Here the numerator and denominator have different signs, which results
            % in a negative quotient.(numerator > 0 && denominator < 0) ||
            % (numerator < 0 && denominator >= 0)
            quotient = single(dataTypeMin);
        end
    end
end
