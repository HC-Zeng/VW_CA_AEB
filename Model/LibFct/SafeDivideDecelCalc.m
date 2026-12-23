function DvdResult = SafeDivideDecelCalc(Numr, Deno, DenoDft)
%
% DvdResult=single(0);
%
if Deno>single(-DenoDft) && Deno<single(DenoDft)
    DenoCurr=DenoDft;
else
   DenoCurr= Deno;
end

DvdResult =Numr/DenoCurr;
end