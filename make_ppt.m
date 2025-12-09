
function make_ppt(M_all, K, L, lamA, lamAcl, lamAest)
import mlreportgen.ppt.*;
ppt = Presentation('Laporan_LQR_LQG_PegasMassaPeredam.pptx');
open(ppt);

% Title
slide = add(ppt,'Title Slide');
replace(slide,'Title','Rancang LQR & LQG – Sistem Pegas–Massa–Peredam');
replace(slide,'Subtitle','Regulator posisi dari deviasi awal – Disusun otomatis');

% Deskripsi sistem
slide = add(ppt,'Title and Content');
replace(slide,'Title','Deskripsi Sistem');
txt = [ ...
"Model fisik: m·y¨ + c·y˙ + k·y = u + d(t)", newline, ...
"State: x = [y, y˙]^T; Keluaran: y", newline, ...
"Ruang keadaan: A=[0 1; -k/m -c/m], B=[0; 1/m], C=[1 0]" ];
replace(slide,'Content',txt);

% Gain & poles
slide = add(ppt,'Title and Content');
replace(slide,'Title','Desain & Kestabilan');
txt = sprintf("K (LQR) = [%.4f  %.4f]\nL (Kalman) = [%.4f; %.4f]\nEigen(A) = %s\nEigen(A-BK) = %s\nEigen(A-LC) = %s", ...
    K(1), K(2), L(1), L(2), mat2str(lamA.',4), mat2str(lamAcl.',4), mat2str(lamAest.',4));
replace(slide,'Content',txt);

% Gambar
for nm = ["plot_posisi_semua.png","plot_u_lqr.png","plot_u_lqg.png"]
    slide = add(ppt,'Title and Picture');
    replace(slide,'Title', erase(nm,".png"));
    pic = Picture(char(nm));
    replace(slide,'Picture', pic);
end

% Tabel metrik
slide = add(ppt,'Title and Content');
replace(slide,'Title','Ringkasan Performa');
% render tabel sebagai teks sederhana
replace(slide,'Content', evalc('disp(M_all)'));

close(ppt);
disp('PPT berhasil dibuat: Laporan_LQR_LQG_PegasMassaPeredam.pptx');
end
