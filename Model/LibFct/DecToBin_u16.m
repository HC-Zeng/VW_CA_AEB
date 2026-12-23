function bitArray = DecToBin_u16(decimalNum)
    coder.inline('always');
    decimalNum_uint16 = uint16(decimalNum);
    
    % 
    bitArray = false(1, 16);
    
    % 
    for i = 1:16
        if bitand(bitshift(decimalNum_uint16, i-16), uint16(1))
            bitArray(i) = true;
        end
    end
end