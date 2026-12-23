function HostHeadingChange = inteHostHeading(YawRate, InitialYawRateVector,SampleTimeInCommon)
    %% integrateYawRate
    

    persistent YawRateVector;
    persistent YawRateVectorIndex;
    persistent YawRateSum;

    if isempty(YawRateVector)
        YawRateVector = InitialYawRateVector;
        YawRateVectorIndex = uint8(1);
        YawRateSum = single(0);
    end

    if YawRateVectorIndex > length(YawRateVector)
        % Overflow. Restart from beginning.
        YawRateVectorIndex = uint8(1);
    end
    YawRateVectorIndex = SafeIndex(YawRateVector, YawRateVectorIndex);

    % Remove the oldest yaw rate value from the sum.
    YawRateSum = YawRateSum - YawRateVector(YawRateVectorIndex);

    % Replace the oldest data point with the current yaw rate.
    YawRateVector(YawRateVectorIndex) ...
        = YawRate * SampleTimeInCommon;

    % Add the current data point to the sum.
    YawRateSum ...
        = YawRateSum + YawRate * SampleTimeInCommon;

    % Update ring buffer index for next sample
    YawRateVectorIndex = YawRateVectorIndex + uint8(1);

    HostHeadingChange = YawRateSum;
end
