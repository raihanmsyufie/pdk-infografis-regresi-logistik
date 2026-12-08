* Encoding: UTF-8.
* Regresi logistik multinomial, jenis metode kontrasepsi wanita kawin pengguna KB, SDKI 2017.
* Kalau folder dipindah, ubah path di baris CD saja.

SET PRINTBACK=NONE TVARS=LABELS TNUMBERS=LABELS ONUMBERS=LABELS OVARS=LABELS.
CD 'GANTI-DENGAN-FOLDER-DATA'.
GET FILE='multinomial_jenis_kb.sav'.
DATASET NAME multinomial WINDOW=FRONT.
OUTPUT CLOSE ALL.
OUTPUT NEW NAME=multinomial.

TITLE 'Regresi Logistik Multinomial, Jenis Metode KB'.

* Label variabel memakai notasi penelitian supaya output sama dengan notebook.
VARIABLE LABELS
  jenis_kb 'Y Jenis metode kontrasepsi'
  metode_rinci 'Metode kontrasepsi rinci (dasar pengelompokan Y)'
  usia 'X1 Usia (tahun)'
  jumlah_anak 'X2 Jumlah anak masih hidup (orang)'
  lama_sekolah 'X3 Lama sekolah (tahun)'
  skor_kekayaan 'X4 Skor kekayaan'
  kota 'X5 Daerah tempat tinggal'
  asuransi 'X6 Kepemilikan asuransi kesehatan'
  kunjungan_plkb 'X7 Kunjungan petugas KB 6 bulan terakhir'.
VALUE LABELS asuransi 0 'Tidak punya' 1 'Punya'.

* 1. Gambaran data.
FREQUENCIES VARIABLES=jenis_kb metode_rinci kota asuransi kunjungan_plkb
  /BARCHART PERCENT
  /ORDER=ANALYSIS.
DESCRIPTIVES VARIABLES=usia jumlah_anak lama_sekolah skor_kekayaan
  /STATISTICS=MEAN STDDEV MIN MAX.
CROSSTABS
  /TABLES=metode_rinci BY jenis_kb
  /FORMAT=AVALUE TABLES
  /CELLS=COUNT ROW
  /COUNT ROUND CELL.

* 1b. Pemeriksaan imbalanced data ada di tabel frekuensi jenis_kb di atas.

* 1c. Uji independensi chi-square tiap prediktor terhadap Y.
* Prediktor rasio dan interval dikelompokkan dulu, hanya untuk uji ini. Di model tetap satuan asli.
RECODE usia (15 THRU 24=1) (25 THRU 34=2) (35 THRU 44=3) (45 THRU 49=4) INTO usia_kel.
RECODE jumlah_anak (LOWEST THRU 1=1) (2=2) (3=3) (4=4) (5 THRU HIGHEST=5) INTO anak_kel.
RECODE lama_sekolah (LOWEST THRU 5=1) (6 THRU 8=2) (9 THRU 11=3) (12=4) (13 THRU HIGHEST=5) INTO sekolah_kel.
RANK VARIABLES=skor_kekayaan (A) /NTILES(5) INTO kekayaan_kuintil /PRINT=NO /TIES=MEAN.
VARIABLE LABELS usia_kel 'X1 Usia (kelompok)' anak_kel 'X2 Jumlah anak (kelompok)'
  sekolah_kel 'X3 Lama sekolah (jenjang)' kekayaan_kuintil 'X4 Skor kekayaan (kuintil)'.
VALUE LABELS usia_kel 1 '15-24' 2 '25-34' 3 '35-44' 4 '45-49'
  /anak_kel 1 '0-1' 2 '2' 3 '3' 4 '4' 5 '5+'
  /sekolah_kel 1 'Tidak tamat SD' 2 'SD' 3 'SMP' 4 'SMA' 5 'Perguruan tinggi'.
EXECUTE.
CROSSTABS
  /TABLES=usia_kel anak_kel sekolah_kel kekayaan_kuintil kota asuransi kunjungan_plkb BY jenis_kb
  /FORMAT=AVALUE TABLES
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT ROW EXPECTED
  /COUNT ROUND CELL.

* 2. Pemeriksaan multikolinearitas ketujuh prediktor (kolom VIF di tabel Coefficients).
REGRESSION
  /STATISTICS COEFF COLLIN TOL
  /DEPENDENT jenis_kb
  /METHOD=ENTER usia jumlah_anak lama_sekolah skor_kekayaan kota asuransi kunjungan_plkb.

* 3. Model awal, tujuh prediktor. Referensi Y adalah MKJP (BASE=FIRST).
* Variabel 0/1 masuk sebagai kovariat, koefisiennya efek kode 1.
NOMREG jenis_kb (BASE=FIRST ORDER=ASCENDING)
    WITH usia jumlah_anak lama_sekolah skor_kekayaan kota asuransi kunjungan_plkb
  /CRITERIA CIN(95) DELTA(0) MXITER(100) MXSTEP(5) CHKSEP(20) LCONVERGE(0) PCONVERGE(0.000001)
    SINGULAR(0.00000001)
  /MODEL
  /INTERCEPT=INCLUDE
  /PRINT=CPS MFI PARAMETER SUMMARY LRT.

* 4. Model akhir. X7 kunjungan petugas KB dikeluarkan karena tidak signifikan (LR p-value 0,545).
NOMREG jenis_kb (BASE=FIRST ORDER=ASCENDING)
    WITH usia jumlah_anak lama_sekolah skor_kekayaan kota asuransi
  /CRITERIA CIN(95) DELTA(0) MXITER(100) MXSTEP(5) CHKSEP(20) LCONVERGE(0) PCONVERGE(0.000001)
    SINGULAR(0.00000001)
  /MODEL
  /INTERCEPT=INCLUDE
  /PRINT=CLASSTABLE FIT PARAMETER SUMMARY LRT CPS MFI.

* Tabel Goodness-of-Fit (Pearson dan Deviance) dipakai untuk uji kesesuaian model.
* Tabel Classification menjadi confusion matrix, metrik per kelas dihitung dari tabel itu.

* 5. Ekspor output (folder Output SPSS harus sudah ada).
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /HTML DOCUMENTFILE='Output SPSS\02 Multinomial Jenis KB.htm' IMAGEFORMAT=PNG STYLING=YES.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /DOC DOCUMENTFILE='Output SPSS\02 Multinomial Jenis KB.doc' NOTESCAPTIONS=NO WIDETABLES=SHRINK
     PAGESIZE=MM(297, 210) TOPMARGIN=MM(15) BOTTOMMARGIN=MM(15) LEFTMARGIN=MM(15) RIGHTMARGIN=MM(15).
