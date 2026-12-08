function f = sphere_fn(X)
%SPHERE_FN Kure (tek tepeli, disbukey) test fonksiyonu. Genel minimum f(0)=0.
%   X: n x d matris (her satir bir nokta).
f = sum(X.^2, 2);
end
