%% Hafta 2 - Ornek 4: Disbukey ve disbukey olmayan uygun bolgeler
% (a) LP: yarim duzlemlerin kesisimi (cokgen)  -> disbukey
% (b) NLP: daire ici                           -> disbukey
% (c) NLP: halka (1 <= |x| <= 2)               -> disbukey DEGIL
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

[X, Y] = meshgrid(linspace(-3, 3, 400));
bolge = {(X + Y <= 2) & (X - Y <= 2) & (X >= -1) & (Y >= -1.5), ...
         (X.^2 + Y.^2 <= 4), ...
         (X.^2 + Y.^2 >= 1) & (X.^2 + Y.^2 <= 4)};
adlar = {'(a) LP bolgesi: disbukey', '(b) x_1^2+x_2^2 \leq 4: disbukey', ...
         '(c) 1 \leq x_1^2+x_2^2 \leq 4: disbukey degil'};
p = {[-0.8 1.2; 0.5 -1.2], [-1.5 0.8; 1.6 0.5], [-1.5 0; 1.5 0]};   % test noktalari (hepsi uygun)

fig = figure('Visible', 'on', 'Position', [50 100 1200 380]);
for k = 1:3
    subplot(1, 3, k);
    contourf(X, Y, double(bolge{k}), [0.5 0.5], 'FaceColor', [0.85 0.93 1], 'LineStyle', 'none');
    hold on; axis equal; xlim([-3 3]); ylim([-3 3]); grid on;
    plot(p{k}(:,1), p{k}(:,2), 'r--o', 'LineWidth', 1.6, 'MarkerFaceColor', 'r');
    title(adlar{k}); xlabel('x_1'); ylabel('x_2');
    % Kiris uzerinde bolge disina cikan nokta var mi?
    t = linspace(0, 1, 200)';
    seg = t*p{k}(1,:) + (1-t)*p{k}(2,:);
    switch k
        case 1, icinde = (seg(:,1)+seg(:,2) <= 2) & (seg(:,1)-seg(:,2) <= 2) & seg(:,1) >= -1 & seg(:,2) >= -1.5;
        case 2, icinde = sum(seg.^2, 2) <= 4;
        case 3, icinde = sum(seg.^2, 2) >= 1 & sum(seg.^2, 2) <= 4;
    end
    fprintf('%s -> kirisin bolge disinda kalan kismi: %%%.0f\n', adlar{k}, 100*mean(~icinde));
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta02_uygun_bolgeler.png'), 'Resolution', 140);
