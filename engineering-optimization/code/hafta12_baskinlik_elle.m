%% Hafta 12 - Ornek 1: Baskinlik ve Pareto kumesi elle (Pehlivanoglu s. 717: bilet ornegi)
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
ad = {'A','B','C','D','E'};
F = [10.5 1750; 9 2100; 8 1900; 7 2400; 6 2100];     % f1: sure [saat], f2: fiyat [TL]  (ikisi de min)
N = 5;
fprintf('%4s %8s %8s\n', 'Bilet', 'sure', 'fiyat'); for i = 1:N, fprintf('%4s %8.1f %8d\n', ad{i}, F(i,1), F(i,2)); end
fprintf('\nBaskinlik matrisi (satir, sutunu baskilar mi?):\n%6s', ''); fprintf('%4s', ad{:}); fprintf('\n');
dom = false(N);
for i = 1:N
    dom(i,:) = all(F(i,:) <= F, 2)' & any(F(i,:) < F, 2)';
    fprintf('%6s', ad{i}); fprintf('%4d', dom(i,:)); fprintf('\n');
end
baskilanan = any(dom, 1);
fprintf('\nBaskilanan: %s   ->  Pareto (baskilanamayan) kumesi: %s\n', strjoin(ad(baskilanan), ', '), strjoin(ad(~baskilanan), ', '));
fprintf('Ideal nokta: (%.1f, %d)   Beter (nadir) nokta (Pareto kumesi uzerinde): (%.1f, %d)\n', ...
    min(F(:,1)), min(F(:,2)), max(F(~baskilanan,1)), max(F(~baskilanan,2)));

% Agirlikli toplam ile hangi Pareto noktalari bulunur? (normalize edilmis)
Fn = (F - min(F)) ./ (max(F) - min(F));
fprintf('\nAgirlikli toplam (normalize, w1 sure agirligi):\n');
for w1 = 0:0.1:1
    [~, i] = min(w1*Fn(:,1) + (1-w1)*Fn(:,2));
    fprintf('  w1 = %.1f -> %s\n', w1, ad{i});
end
fprintf('Not: Pareto kumesindeki C bileti hicbir agirlikla secilmiyor -> disbukey olmayan bolgede (Sekil).\n');

fig = figure('Visible', 'on', 'Position', [100 100 560 420]); hold on; grid on;
plot(F(:,1), F(:,2), 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 9);
p = find(~baskilanan); [~, o] = sort(F(p,1)); plot(F(p(o),1), F(p(o),2), 'g-o', 'LineWidth', 1.8, 'MarkerFaceColor', 'g');
text(F(:,1)+0.1, F(:,2)+30, ad, 'FontSize', 11);
plot(min(F(:,1)), min(F(:,2)), 'rp', 'MarkerFaceColor', 'r', 'MarkerSize', 12);
xlabel('f_1: seyahat suresi [saat]'); ylabel('f_2: bilet fiyati [TL]'); title('Bilet ornegi: Pareto cephesi (yesil), ideal nokta (kirmizi)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta12_bilet.png'), 'Resolution', 150);
