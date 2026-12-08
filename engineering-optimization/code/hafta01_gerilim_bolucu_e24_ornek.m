%% Hafta 1 - Ornek 2: E24 direnc serisiyle gerilim bolucu tasarimi
% Amac: 5 V'tan 3.3 V uretmek. Karar degiskenleri R1, R2 (E24 serisinden).
% Amac fonksiyonu: bolucude harcanan gucu minimize et.
% Kisitlar: |Vout - 3.3| <= %2, cikis empedansi (R1||R2) <= 10 kohm.
% Arama uzayi kesikli oldugu icin tam sayim (brute force) yapilir.
clear; clc;

Vin = 5; Vhedef = 3.3; tol = 0.02; Zmax = 10e3;

E24 = [1.0 1.1 1.2 1.3 1.5 1.6 1.8 2.0 2.2 2.4 2.7 3.0 ...
       3.3 3.6 3.9 4.3 4.7 5.1 5.6 6.2 6.8 7.5 8.2 9.1];
dekadlar = 10.^(1:5);                       % 10 ohm ... 910 kohm
R = sort(reshape(E24' * dekadlar, 1, []));  % 120 standart deger

n = numel(R);
fprintf('Aday direnc sayisi: %d  ->  arama uzayi: %d x %d = %d cift\n', n, n, n, n^2);

enIyi.P = inf; uygunSayisi = 0;
for i = 1:n
    for j = 1:n
        R1 = R(i); R2 = R(j);
        Vout = Vin * R2 / (R1 + R2);
        Zout = R1 * R2 / (R1 + R2);
        % Kisit kontrolu (uygunluk)
        if abs(Vout - Vhedef) / Vhedef <= tol && Zout <= Zmax
            uygunSayisi = uygunSayisi + 1;
            P = Vin^2 / (R1 + R2);          % amac fonksiyonu
            if P < enIyi.P
                enIyi = struct('R1', R1, 'R2', R2, 'Vout', Vout, 'Zout', Zout, 'P', P);
            end
        end
    end
end

fprintf('Uygun (feasible) cift sayisi: %d / %d\n', uygunSayisi, n^2);
fprintf('En iyi tasarim: R1 = %g ohm, R2 = %g ohm\n', enIyi.R1, enIyi.R2);
fprintf('  Vout = %.4f V (hata %%%.2f), Zout = %.1f ohm, P = %.3f mW\n', ...
    enIyi.Vout, 100*abs(enIyi.Vout-Vhedef)/Vhedef, enIyi.Zout, 1e3*enIyi.P);
