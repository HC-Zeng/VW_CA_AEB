function bitArray = DecToBin16(decimalNum)
    %
    coder.inline('always');
    %
    decimalNum_uint16 = uint16(decimalNum);
    bitArray = logical(bitget(decimalNum_uint16, 16:-1:1));
    %
end