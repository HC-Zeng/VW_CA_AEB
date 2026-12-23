function interval = binarySearch(breakpoints, evaluationPoint)
    %% binarySearch
%

    interval = uint8(1);
    lowInterval = uint8(1);
    highInterval = uint8(length(breakpoints));
    while highInterval > lowInterval
        midInterval = lowInterval + idivide(highInterval - lowInterval, uint8(2));
        if evaluationPoint >= breakpoints(midInterval)
            interval = midInterval;
            lowInterval = midInterval + uint8(1);
        else
            highInterval = midInterval;
        end
    end
end