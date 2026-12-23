function [cosHeading, sinHeading] = CalcHeadingPath_CA(currentVelocityValid, validSegmentIndex, ...
        currentVelocityX, currentVelocityY, segmentVelocitiesX, segmentVelocitiesY)
    %#codegen

    if currentVelocityValid
        % The current position in the segments has detectable speed.
        % Use that speed vector to estimate heading angle.
        speed = sqrt(currentVelocityX^2 + currentVelocityY^2);
        cosHeading = SafeDivideSingle(currentVelocityX, speed);
        sinHeading = SafeDivideSingle(currentVelocityY, speed);

    elseif validSegmentIndex > 0
        % An earlier start point of a segment has detectable speed.
        % Use the speed vector of the most recent start point with detectable speed.
        validVelocityX = segmentVelocitiesX(validSegmentIndex);
        validVelocityY = segmentVelocitiesY(validSegmentIndex);
        speed = sqrt(validVelocityX^2 + validVelocityY^2);
        cosHeading = SafeDivideSingle(validVelocityX, speed);
        sinHeading = SafeDivideSingle(validVelocityY, speed);

    else
        % No valid speed has been detected.
        % Assume zero heading angle.
        cosHeading = single(1);
        sinHeading = single(0);
    end

end
