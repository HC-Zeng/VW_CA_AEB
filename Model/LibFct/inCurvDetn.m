function inCurve = inCurvDetn(Curv, CurvThd, CurvaHysteresis)
    %% inCurveDetection


    persistent previousInCurve
    if isempty(previousInCurve)
        previousInCurve = uint8(0);
    end

    thresholdOffset = single(0.5) * CurvaHysteresis;
    upperLimit = CurvThd + thresholdOffset;
    lowerLimit = CurvThd - thresholdOffset;

    aboveUpper = uint8(Curv > upperLimit);
    aboveLower = uint8(Curv > lowerLimit);

    inCurve = (aboveUpper + aboveLower + previousInCurve) >= uint8(2);
    previousInCurve = uint8(inCurve);
end