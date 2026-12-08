* Encoding: UTF-8.
* Regresi logistik ordinal, status merokok penduduk 15 tahun ke atas, GATS Indonesia 2021.
* Kalau folder dipindah, ubah path di baris CD saja.

SET PRINTBACK=NONE TVARS=LABELS TNUMBERS=LABELS ONUMBERS=LABELS OVARS=LABELS.
CD 'GANTI-DENGAN-FOLDER-DATA'.
GET FILE='ordinal_status_rokok.sav'.
DATASET NAME ordinal WINDOW=FRONT.
OUTPUT CLOSE ALL.
OUTPUT NEW NAME=ordinal.

TITLE 'Regresi Logistik Ordinal, Status Merokok Usia 15+'.

* PLUM memakai kategori terakhir faktor sebagai referensi.
* Tidak tamat SD dipindah ke kode 9 supaya jadi referensi, sama dengan versi Python.
RECODE pendidikan (0=9) (ELSE=COPY) INTO pendidikan_ref.
VARIABLE LABELS pendidikan_ref 'X3 Pendidikan (referensi tidak tamat SD)'.

* Label variabel memakai notasi penelitian supaya output sama dengan notebook.
VARIABLE LABELS
  status_rokok 'Y Status merokok'
  usia 'X1 Usia (tahun)'
  jk 'X2 Jenis kelamin'
  pendidikan 'X3 Pendidikan'
  bekerja 'X4 Status pekerjaan'
  kota 'X5 Daerah tempat tinggal'
  aset 'X6 Aset rumah tangga (jenis barang)'
  perokok_lain 'X7 Perokok lain di rumah (orang)'.
VALUE LABELS pendidikan_ref 1 'SD' 2 'SMP' 3 'SMA' 4 'Perguruan tinggi' 9 'Tidak tamat SD (referensi)'.
FORMATS pendidikan_ref (F1.0).
EXECUTE.

* 1. Gambaran data.
FREQUENCIES VARIABLES=status_rokok jk pendidikan bekerja kota
  /BARCHART PERCENT
  /ORDER=ANALYSIS.
DESCRIPTIVES VARIABLES=usia aset perokok_lain
  /STATISTICS=MEAN STDDEV MIN MAX.
* 1b. Pemeriksaan imbalanced data ada di tabel frekuensi status_rokok di atas.

* 1c. Uji independensi chi-square tiap prediktor terhadap Y.
* Prediktor rasio dikelompokkan dulu, hanya untuk uji ini. Di model tetap satuan asli.
RECODE usia (15 THRU 24=1) (25 THRU 44=2) (45 THRU 64=3) (65 THRU HIGHEST=4) INTO usia_kel.
RECODE aset (0 THRU 3=1) (4 THRU 6=2) (7 THRU 9=3) (10 THRU 14=4) INTO aset_kel.
RECODE perokok_lain (0=0) (1=1) (2=2) (3 THRU HIGHEST=3) INTO perokok_kel.
VARIABLE LABELS usia_kel 'X1 Usia (kelompok)' aset_kel 'X6 Aset (kelompok)' perokok_kel 'X7 Perokok lain (kelompok)'.
VALUE LABELS usia_kel 1 '15-24' 2 '25-44' 3 '45-64' 4 '65+'
  /aset_kel 1 '0-3' 2 '4-6' 3 '7-9' 4 '10-14'
  /perokok_kel 0 '0' 1 '1' 2 '2' 3 '3+'.
EXECUTE.
CROSSTABS
  /TABLES=usia_kel jk pendidikan bekerja kota aset_kel perokok_kel BY status_rokok
  /FORMAT=AVALUE TABLES
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT ROW EXPECTED
  /COUNT ROUND CELL.

* 2. Pemeriksaan multikolinearitas. Pendidikan dibuat empat dummy dulu, referensi tidak tamat SD.
COMPUTE x3_sd = (pendidikan = 1).
COMPUTE x3_smp = (pendidikan = 2).
COMPUTE x3_sma = (pendidikan = 3).
COMPUTE x3_pt = (pendidikan = 4).
VARIABLE LABELS x3_sd 'X3(1) SD' x3_smp 'X3(2) SMP' x3_sma 'X3(3) SMA' x3_pt 'X3(4) Perguruan tinggi'.
EXECUTE.
REGRESSION
  /STATISTICS COEFF COLLIN TOL
  /DEPENDENT status_rokok
  /METHOD=ENTER usia jk x3_sd x3_smp x3_sma x3_pt bekerja kota aset perokok_lain.

* PLUM menampilkan nama variabel, jadi nama diganti ke notasi penelitian.
RENAME VARIABLES (usia jk pendidikan_ref bekerja kota aset perokok_lain
  = X1_usia X2_jk X3_pendidikan X4_bekerja X5_kota X6_aset X7_perokok_lain).

* 3. Model awal, tujuh prediktor. Variabel 0/1 masuk sebagai kovariat, koefisiennya efek kode 1.
PLUM status_rokok BY X3_pendidikan WITH X1_usia X2_jk X4_bekerja X5_kota X6_aset X7_perokok_lain
  /CRITERIA=CIN(95) DELTA(0) LCONVERGE(0) MXITER(100) MXSTEP(5) PCONVERGE(1.0E-6) SINGULAR(1.0E-8)
  /LINK=LOGIT
  /PRINT=FIT PARAMETER SUMMARY.

* 4. Model akhir. X5 daerah tempat tinggal dikeluarkan karena tidak signifikan (p-value 0,647).
* Exp(B) tidak dicetak PLUM, hitung manual e^B (ada di notebook Python).
* Tabel Goodness-of-Fit (Pearson dan Deviance) dipakai untuk uji kesesuaian model.
* Karena ada kovariat kontinu, banyak pola kovariat berisi satu responden, jadi dibaca hati-hati.
PLUM status_rokok BY X3_pendidikan WITH X1_usia X2_jk X4_bekerja X6_aset X7_perokok_lain
  /CRITERIA=CIN(95) DELTA(0) LCONVERGE(0) MXITER(100) MXSTEP(5) PCONVERGE(1.0E-6) SINGULAR(1.0E-8)
  /LINK=LOGIT
  /PRINT=FIT PARAMETER SUMMARY TPARALLEL
  /SAVE=PREDCAT.

* 5. Tabel klasifikasi dari kategori prediksi (PRE_1), menjadi confusion matrix untuk metrik per kelas.
RENAME VARIABLES (PRE_1 = prediksi_status).
VARIABLE LABELS prediksi_status 'Status merokok prediksi'.
VALUE LABELS prediksi_status 0 'Tidak merokok' 1 'Merokok tidak setiap hari' 2 'Merokok setiap hari'.
CROSSTABS
  /TABLES=status_rokok BY prediksi_status
  /FORMAT=AVALUE TABLES
  /CELLS=COUNT ROW TOTAL
  /COUNT ROUND CELL.

* 6. Ekspor output (folder Output SPSS harus sudah ada).
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /HTML DOCUMENTFILE='Output SPSS\03 Ordinal Status Rokok.htm' IMAGEFORMAT=PNG STYLING=YES.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /DOC DOCUMENTFILE='Output SPSS\03 Ordinal Status Rokok.doc' NOTESCAPTIONS=NO WIDETABLES=SHRINK
     PAGESIZE=MM(297, 210) TOPMARGIN=MM(15) BOTTOMMARGIN=MM(15) LEFTMARGIN=MM(15) RIGHTMARGIN=MM(15).
