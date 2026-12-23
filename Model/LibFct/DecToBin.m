function bitArray = DecToBin(decimalNum, numBits)
    % 使用bitget函数简单实现
    
    if nargin < 2
        numBits = max(1, ceil(log2(decimalNum + 1)));
    end
    
    % 直接使用bitget获取每一位
    bitArray = bitget(decimalNum, numBits:-1:1);
end