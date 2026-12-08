function [xmin, fmin, k, tablo] = altin_kesit(f, a, b, tol)
%ALTIN_KESIT Tek degiskenli, tek tepeli f icin altin kesit aramasi (Kiefer, 1953).
%   [xmin, fmin, k, tablo] = altin_kesit(f, a, b, tol)
%   Her iterasyonda yalnizca BIR yeni fonksiyon degerlendirmesi yapilir.
%   tablo: [a b x1 x2 b-a] satirlari (Pehlivanoglu s. 268 formati)
rho = (3 - sqrt(5)) / 2;                 % 0.381966...
x1 = a + rho*(b - a);  x2 = a + (1 - rho)*(b - a);
f1 = f(x1);  f2 = f(x2);  k = 0;
tablo = [a b x1 x2 b-a];
while (b - a) > tol
    k = k + 1;
    if f1 < f2                           % minimum [a, x2] icinde
        b = x2;  x2 = x1;  f2 = f1;
        x1 = a + rho*(b - a);  f1 = f(x1);
    else                                 % minimum [x1, b] icinde
        a = x1;  x1 = x2;  f1 = f2;
        x2 = a + (1 - rho)*(b - a);  f2 = f(x2);
    end
    tablo(end+1, :) = [a b x1 x2 b-a]; %#ok<AGROW>
end
xmin = (a + b) / 2;  fmin = f(xmin);
end
