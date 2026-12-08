* Encoding: UTF-8.
* Regresi logistik biner, putus sekolah anak 7-18 tahun, SDKI 2017.
* Kalau folder dipindah, ubah path di baris CD saja.

SET PRINTBACK=NONE TVARS=LABELS TNUMBERS=LABELS ONUMBERS=LABELS OVARS=LABELS.
CD 'GANTI-DENGAN-FOLDER-DATA'.
GET FILE='biner_putus_sekolah.sav'.
DATASET NAME biner WINDOW=FRONT.
OUTPUT CLOSE ALL.
OUTPUT NEW NAME=biner.

TITLE 'Regresi Logistik Biner, Putus Sekolah Anak 7-18 Tahun'.

* Label variabel memakai notasi penelitian supaya output sama dengan notebook.
VARIABLE LABELS
  putus_sekolah 'Y Status putus sekolah'
  usia 'X1 Usia anak (tahun)'
  jk 'X2 Jenis kelamin'
  kota 'X3 Daerah tempat tinggal'
  skor_kekayaan 'X4 Skor kekayaan'
  jumlah_art 'X5 Jumlah anggota rumah tangga (orang)'
  lama_sekolah_krt 'X6 Lama sekolah KRT (tahun)'
  anak_kandung 'X7 Hubungan dengan KRT'.
VALUE LABELS anak_kandung 0 'Lainnya (cucu, keponakan, anak angkat)' 1 'Anak kandung'.

* 1. Gambaran data.
FREQUENCIES VARIABLES=putus_sekolah jk kota anak_kandung
  /BARCHART PERCENT
  /ORDER=ANALYSIS.
DESCRIPTIVES VARIABLES=usia skor_kekayaan jumlah_art lama_sekolah_krt
  /STATISTICS=MEAN STDDEV MIN MAX.
* 1b. Pemeriksaan imbalanced data ada di tabel frekuensi putus_sekolah di atas (rasio kelas terbesar : terkecil).

* 1c. Uji independensi chi-square tiap prediktor terhadap Y.
* Prediktor rasio dan interval dikelompokkan dulu, hanya untuk uji ini. Di model tetap satuan asli.
RECODE usia (7 THRU 12=1) (13 THRU 15=2) (16 THRU 18=3) INTO usia_kel.
RECODE jumlah_art (LOWEST THRU 4=1) (5 THRU 6=2) (7 THRU HIGHEST=3) INTO art_kel.
RECODE lama_sekolah_krt (LOWEST THRU 5=1) (6 THRU 8=2) (9 THRU 11=3) (12=4) (13 THRU HIGHEST=5) INTO krt_kel.
RANK VARIABLES=skor_kekayaan (A) /NTILES(5) INTO kekayaan_kuintil /PRINT=NO /TIES=MEAN.
VARIABLE LABELS usia_kel 'X1 Usia (kelompok)' art_kel 'X5 Jumlah ART (kelompok)'
  krt_kel 'X6 Lama sekolah KRT (jenjang)' kekayaan_kuintil 'X4 Skor kekayaan (kuintil)'.
VALUE LABELS usia_kel 1 '7-12' 2 '13-15' 3 '16-18'
  /art_kel 1 '2-4' 2 '5-6' 3 '7+'
  /krt_kel 1 '0-5' 2 '6-8' 3 '9-11' 4 '12' 5 '13+'.
EXECUTE.
CROSSTABS
  /TABLES=usia_kel jk kota kekayaan_kuintil art_kel krt_kel anak_kandung BY putus_sekolah
  /FORMAT=AVALUE TABLES
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT ROW EXPECTED
  /COUNT ROUND CELL.

* 2. Pemeriksaan multikolinearitas ketujuh prediktor (kolom VIF di tabel Coefficients).
REGRESSION
  /STATISTICS COEFF COLLIN TOL
  /DEPENDENT putus_sekolah
  /METHOD=ENTER usia jk kota skor_kekayaan jumlah_art lama_sekolah_krt anak_kandung.

* 3. Model awal, tujuh prediktor sesuai rancangan.
* Variabel 0/1 masuk sebagai kovariat, koefisiennya efek kode 1.
LOGISTIC REGRESSION VARIABLES putus_sekolah
  /METHOD=ENTER usia jk kota skor_kekayaan jumlah_art lama_sekolah_krt anak_kandung
  /PRINT=CI(95)
  /CRITERIA=PIN(0.05) POUT(0.10) ITERATE(20) CUT(0.5).

* 4. Model akhir. X3 daerah tempat tinggal dikeluarkan karena tidak signifikan (p-value 0,788).
LOGISTIC REGRESSION VARIABLES putus_sekolah
  /METHOD=ENTER usia jk skor_kekayaan jumlah_art lama_sekolah_krt anak_kandung
  /SAVE=PRED(p_putus)
  /PRINT=GOODFIT CI(95)
  /CRITERIA=PIN(0.05) POUT(0.10) ITERATE(20) CUT(0.5).

* Tabel Classification Table di atas menjadi confusion matrix (cutoff 0,5).
* Akurasi, recall, specificity, precision, F1-score, dan balanced accuracy dihitung dari tabel itu.

* 5. Kurva ROC dan AUC model akhir.
ROC p_putus BY putus_sekolah (1)
  /PLOT=CURVE(REFERENCE)
  /PRINT=SE
  /CRITERIA=CUTOFF(INCLUDE) TESTPOS(LARGE) DISTRIBUTION(FREE) CI(95)
  /MISSING=EXCLUDE.

* 6. Ekspor output (folder Output SPSS harus sudah ada).
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /HTML DOCUMENTFILE='Output SPSS\01 Biner Putus Sekolah.htm' IMAGEFORMAT=PNG STYLING=YES.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /DOC DOCUMENTFILE='Output SPSS\01 Biner Putus Sekolah.doc' NOTESCAPTIONS=NO WIDETABLES=SHRINK
     PAGESIZE=MM(297, 210) TOPMARGIN=MM(15) BOTTOMMARGIN=MM(15) LEFTMARGIN=MM(15) RIGHTMARGIN=MM(15).
