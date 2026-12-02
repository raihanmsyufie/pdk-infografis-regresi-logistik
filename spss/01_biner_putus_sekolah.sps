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
CROSSTABS
  /TABLES=usia jk kota anak_kandung BY putus_sekolah
  /FORMAT=AVALUE TABLES
  /CELLS=COUNT ROW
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
