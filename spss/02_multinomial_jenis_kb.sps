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
  /TABLES=metode_rinci kota asuransi kunjungan_plkb BY jenis_kb
  /FORMAT=AVALUE TABLES
  /CELLS=COUNT ROW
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
  /PRINT=CLASSTABLE PARAMETER SUMMARY LRT CPS MFI.

* 5. Ekspor output (folder Output SPSS harus sudah ada).
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /HTML DOCUMENTFILE='Output SPSS\02 Multinomial Jenis KB.htm' IMAGEFORMAT=PNG STYLING=YES.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /DOC DOCUMENTFILE='Output SPSS\02 Multinomial Jenis KB.doc' NOTESCAPTIONS=NO WIDETABLES=SHRINK
     PAGESIZE=MM(297, 210) TOPMARGIN=MM(15) BOTTOMMARGIN=MM(15) LEFTMARGIN=MM(15) RIGHTMARGIN=MM(15).
