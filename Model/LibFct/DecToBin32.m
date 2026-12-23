function bitArray = DecToBin32(decimalNum)
    coder.inline('always');
    decimalNum_uint32 = uint32(decimalNum);

    bitArray = logical(bitget(decimalNum_uint32, 32:-1:1));
end