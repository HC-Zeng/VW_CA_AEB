function [roots, solutionFound] = quadraticEquationSolver(a, b, c, zeroThreshold)
coder.inline('always');
aEqualsZero = equalsZero(a, zeroThreshold);
if aEqualsZero && equalsZero(b, zeroThreshold)
    
    % Only possible solution exists when also c == 0.
    solutionFound = equalsZero(c, zeroThreshold);
    roots = single([0; 0]);
    
    % Case a == 0: Solve bx + c = 0.
elseif aEqualsZero
    
    solutionFound = true;
    roots = [-c / b; -c / b];
    
    % Solve the quadratic equation.
    % x = (-b +/- sqrt(b^2 - 4ac))/(2a).
else
    
    % Complex solutions are not valid.
    bSquared = b * b;
    if 4 * a * c > bSquared
        solutionFound = false;
        roots = single([0; 0]);
    else
        solutionFound = true;
        squareRoot = single(sqrt(bSquared - 4 * a * c));
        x1 = (-b + squareRoot) / (2 * a);
        x2 = (-b - squareRoot) / (2 * a);
        if x1 > x2
            roots = [x1; x2];
        else
            roots = [x2; x1];
        end
    end
end

end

% Subfunction equalsZero.
function tf = equalsZero(c, ZeroThreshold)
coder.inline('always');
tf = (c < ZeroThreshold && c > -ZeroThreshold);

end
