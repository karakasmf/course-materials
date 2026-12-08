function hepsi_calistir(adlar)
%% Sunumlardaki sayisal ciktilari ve sekilleri yeniden uretir; her betigin ciktisi loglar/ altina yazilir.
buradaki = fileparts(mfilename('fullpath')); addpath(buradaki); addpath(fullfile(buradaki,'ortak'));
if ~exist(fullfile(buradaki,'loglar'),'dir'), mkdir(fullfile(buradaki,'loglar')); end
if nargin < 1
adlar = {'hafta02_yerel_global_ornek','hafta04_simpleks_kontrol_ornek','hafta05_adim_buyuklugu_ornek','hafta05_gradyan_newton_ornek','hafta06_ornek_cozumler_ornek', ...
 'hafta08_rastgele_arama_ornek','hafta08_kara_kutu_pid_ornek','hafta09_tabu_elle_ornek','hafta09_sa_ornek','hafta09_tabu_sa_delme_ornek', ...
 'hafta10_ga_elle_ornek','hafta10_ga_rastrigin_ornek','hafta10_ga_pid_ornek','hafta11_pso_elle_ornek','hafta11_pso_rastrigin_ornek', ...
 'hafta11_pso_pid_ornek','hafta11_eee_anten_ornek','hafta12_agirlikli_toplam_ornek','hafta12_nsga2_zdt_ornek','hafta12_eee_buck_ornek'};
end
for i = 1:numel(adlar)
    fprintf('== %s\n', adlar{i});
    try
        txt = evalc('tekli(adlar{i})');
    catch e
        txt = sprintf('HATA: %s\n%s', e.message, getReport(e));
    end
    fid = fopen(fullfile(buradaki,'loglar',[adlar{i} '.log']),'w'); fwrite(fid, txt); fclose(fid);
    close all;
end
end
function tekli(ad)
% Betikler 'clear' cagirdigi icin kendi calisma alaninda calistirilir
run(ad);
end
