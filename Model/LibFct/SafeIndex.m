function limitedIndex = SafeIndex(signal, index)
    coder.inline('always');
    % Extract the input class
    indexClass = class(index);

    % Set index interval
    lowerLimit = cast(1, indexClass);
    upperLimit = cast(numel(signal), indexClass);

    % Bound index to the interval
    if index >= lowerLimit && index <= upperLimit
        limitedIndex = index;
    elseif index < lowerLimit
        limitedIndex = lowerLimit;
    else
        limitedIndex = upperLimit;
    end

end
