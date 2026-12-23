function limitedSignal = limitSignal(signal, lowerLimit, upperLimit)
    %% limitSignal

    limitedSignal = zeros(size(signal), class(signal));

    for ii = 1:numel(limitedSignal)
        if signal(ii) < lowerLimit
            limitedSignal(ii) = lowerLimit;
        elseif signal(ii) > upperLimit
            limitedSignal(ii) = upperLimit;
        else
            limitedSignal(ii) = signal(ii);
        end

    end

end