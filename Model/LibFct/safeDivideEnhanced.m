function Result = safeDivideEnhanced(numerator, denominator, default_value)
%%

% input value check
if nargin < 3
    default_value =single(0);
end

% for diff-data type
if isinteger(denominator)
    zero_mask = (denominator == 0);
else
    % for float or double
    zero_mask = (abs(denominator) < eps);
end

% execution
if zero_mask==false
    Result = single(numerator ./ denominator);
else
    Result = single(default_value);
end
end