function quotient = SafeDivide(numerator, denominator, dataType)
%
    coder.inline('always');
%
    if nargin < 3
        if strcmp(class(numerator), class(denominator))
            % If the datatype is not provided, derive it from the numerator.
            dataType = class(numerator);
        else
            % If the datatypes do not match, default to single
            dataType = 'single';
        end
    end

    if isscalar(numerator) && isscalar(denominator)
        % Both numerator and denominator scalars
        quotient = SafeDivision(numerator, denominator, dataType);

    elseif isscalar(numerator)
        % Numerator scalar and denominator vector
        quotient = zeros(size(denominator), dataType);
        for ii = 1:numel(denominator)
            quotient(ii) = SafeDivision(numerator, denominator(ii), dataType);
        end

    elseif isscalar(denominator)
        % Numerator vector and denominator scalar
        quotient = zeros(size(numerator), dataType);
        for ii = 1:numel(numerator)
            quotient(ii) = SafeDivision(numerator(ii), denominator, dataType);
        end

    elseif isequal(size(numerator), size(denominator))
        % Numerator and denominator vectors of the same size
        quotient = zeros(size(denominator), dataType);
        for ii = 1:numel(denominator)
            quotient(ii) = SafeDivision(numerator(ii), denominator(ii), dataType);
        end

    else

        error('SafeDivide:IncompatibleSizes', 'Numerator and denominator not of same size');
    end

end

function quotient = SafeDivision(numerator, denominator, dataType)

    
        % Cast both numerator and denominator to chosen data type
    coder.inline('always');
    numerator   = cast(numerator, dataType);
    denominator = cast(denominator, dataType);

    % Test if the selected data type is a floating point type or an integer
    if strcmp(dataType, 'double') || strcmp(dataType, 'single')

        dataTypeMax = fix(sqrt(realmax(dataType)));
        dataTypeMin = -fix(sqrt(realmax(dataType)));
    else
        % Find the max and min values of the selected data type
        dataTypeMax = intmax(dataType);
        dataTypeMin = -intmax(dataType);
    end

    % Test for division by zero and overflow
    if denominator > abs(numerator) * (1 / dataTypeMax) ...
            || denominator < -abs(numerator) * (1 / dataTypeMax)
        % Normal division
        quotient = numerator / denominator;
    else
        % Select output depending on the numerator
        if (numerator > 0 && denominator >= 0) || (numerator < 0 && denominator < 0)

            quotient = dataTypeMax;
        elseif (numerator > 0 && denominator < 0) || (numerator < 0 && denominator >= 0)

            quotient = dataTypeMin;
        else
            % 0/0
            quotient = cast(0, dataType);
        end
    end
end
