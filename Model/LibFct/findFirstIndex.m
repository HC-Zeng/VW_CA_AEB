function firstIdx = findFirstIndex(CndnVector)
    %#codegen

    % CndnVector: Vector of results from a condition evaluation.
    % firsIdx: First position in the indata that evaluates to true.
    %
    % Finds first position in the boolean condition vector that is true.
    % If there all elements in the condition vector is false a zero is
    % returned.
    coder.inline('always');
    firstIdx = uint8(0);
    maxIdx = uint8(length(CndnVector));
    for idx = 1:maxIdx
        if CndnVector(idx)
            firstIdx = idx;
            break
        end
    end

end
