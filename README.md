# Project Infografis Pemodelan Data Kategorik

Notebook Python dan output SPSS untuk tiga model regresi logistik yang menjadi dasar tiga infografis mata kuliah Pemodelan Data Kategorik.

Halaman notebook: https://raihanmsyufie.github.io/pdk-infografis-regresi-logistik/

| Topik | Metode | Data | Variabel respons ($Y$) |
|---|---|---|---|
| Putus sekolah anak usia 7-18 tahun | Regresi logistik biner | SDKI 2017, file anggota rumah tangga (IDPR71) | 0 = masih bersekolah, 1 = putus sekolah |
| Jenis metode kontrasepsi wanita kawin | Regresi logistik multinomial | SDKI 2017, file wanita (IDIR71) | 0 = MKJP (referensi), 1 = non-MKJP, 2 = tradisional |
| Tingkat kebiasaan merokok usia 15 tahun ke atas | Regresi logistik ordinal | GATS Indonesia 2021 | 0 = tidak merokok, 1 = merokok tidak setiap hari, 2 = merokok setiap hari |

Definisi operasional, skala, dan satuan tiap variabel ada di bagian 1 masing-masing notebook.

Tiap notebook memuat tahap analisis berikut:

1. Statistik deskriptif dan pemeriksaan *imbalanced data* pada $Y$.
2. Uji independensi chi-square tiap prediktor terhadap $Y$.
3. Estimasi parameter, uji serentak, dan uji parsial (model awal dan model akhir).
4. Uji kesesuaian model, yaitu Hosmer-Lemeshow untuk model biner serta Pearson dan deviance untuk model multinomial dan ordinal.
5. Persamaan model, interpretasi *odds ratio*, dan peluang prediksi.
6. *Confusion matrix* dan metrik evaluasi (akurasi, recall, specificity, precision, F1-score, balanced accuracy).

## Isi repositori

| File | Isi |
|---|---|
| `index.html` | Halaman pembungkus dengan panel pindah notebook |
| `notebook/*.ipynb` | Notebook Python |
| `notebook/*.html` | Hasil notebook yang sudah dijalankan |
| `spss/*.sps` | Syntax SPSS 27 |
| `spss/*.htm` | Output SPSS yang diekspor ke HTML |
| `siapkan_data_final.py` | Script penyusun tiga data analisis dari data mentah |

## Data

Mikrodata SDKI 2017 dan GATS 2021 tidak ikut diunggah karena ketentuan penggunaannya melarang penyebaran ulang.

- SDKI 2017 dapat diminta lewat akun DHS Program di dhsprogram.com (Indonesia Standard DHS 2017, file IDPR71SV.ZIP dan IDIR71SV.ZIP).
- GATS Indonesia 2021 dapat diunduh dari WHO NCD Microdata Repository, katalog 955.

## Menjalankan ulang

1. Siapkan data mentah dalam satu folder berisi subfolder `SDKI 2017` (file ZIP DHS) dan `GATS 2021` (file .dta), lalu jalankan `python siapkan_data_final.py <folder data mentah> <folder keluaran>`. Hasilnya tiga file .sav di folder keluaran.
2. Salin notebook ke folder yang sama dengan file .sav, lalu jalankan dari atas. Paket yang belum terpasang akan dipasang otomatis.
3. Untuk SPSS, ganti `GANTI-DENGAN-FOLDER-DATA` di baris `CD` pada tiap syntax dengan folder file .sav, lalu jalankan.

Bobot survei tidak dipakai, sehingga hasil berlaku untuk sampel dan bukan estimasi resmi nasional.
