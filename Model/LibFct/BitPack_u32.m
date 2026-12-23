function BitPackOut = BitPack_u32(InputArray)
% Author:Frank Hu;
% Function: Convert boolean array to uint32 bitmask
% Input: InputArray - Boolean vector (1-32 elements)
% Output: BitPackOut - uint32 type bitmask

    % Pre-initialize fixed-size boolean array
    boolArray = false(1, 32);
    
    % Get actual input length (max 32)
    actualLength = min(length(InputArray), 32);
    
    % Convert input to logical and copy to fixed-size array
    if iscell(InputArray)
        tempArray = logical(cell2mat(InputArray(1:actualLength)));
    else
        tempArray = logical(InputArray(1:actualLength));
    end
    
    boolArray(1:actualLength) = tempArray;
    
    % Calculate bitmask using vectorized approach
    bitMask = uint32(2).^(uint32(0:31));
    BitPackOut = uint32(0);
    
    for i = 1:32
        if boolArray(i)
            BitPackOut = bitor(BitPackOut, bitMask(i));
        end
    end
end