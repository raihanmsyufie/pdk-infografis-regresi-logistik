"""Siapkan tiga data final project infografis PDK dari data mentah, sesuai variabel yang di-ACC dosen.

Jalankan dari mana saja:  python siapkan_data_final.py
Hasil: biner_putus_sekolah.sav, multinomial_jenis_kb.sav, ordinal_status_rokok.sav di folder 02 Analisis
Butuh: pandas, numpy, pyreadstat. Data mentah tetap di folder 03 Data Mentah (tidak disebarkan).
"""
import sys, zipfile, tempfile
from pathlib import Path
import numpy as np, pandas as pd, pyreadstat

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / '03 Data Mentah'
OUT = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parent
OUT.mkdir(exist_ok=True)
tmp = Path(tempfile.mkdtemp())


def baca_dhs(zipname, savname, cols):
    with zipfile.ZipFile(ROOT / 'SDKI 2017' / zipname) as z:
        z.extract(savname, tmp)
    df, _ = pyreadstat.read_sav(str(tmp / savname), usecols=cols)
    return df


def simpan(df, nama, label, nilai, ukuran):
    pyreadstat.write_sav(df, str(OUT / nama), column_labels=[label[c] for c in df.columns],
                         variable_value_labels=nilai, variable_measure=ukuran)
    print(nama, len(df))


# ---------------- 1. Biner: putus sekolah anak 7-18 tahun (SDKI 2017, anggota rumah tangga) ----------------
pr = baca_dhs('IDPR71SV.ZIP', 'IDPR71FL.SAV', ['HHID', 'HV101', 'HV102', 'HV104', 'HV105', 'HV106', 'HV108', 'HV121',
                                              'HV025', 'HV271', 'HV009', 'HV005'])
krt = pr[pr.HV101 == 1][['HHID', 'HV108']].rename(columns={'HV108': 'SekolahKRT'}).drop_duplicates('HHID')
k = pr[(pr.HV102 == 1) & pr.HV105.between(7, 18)].merge(krt, on='HHID', how='left')
k = k[k.HV121.isin([0, 2])]                                              # 0 tidak bersekolah, 2 bersekolah
k = k[(k.HV106.isin([1, 2, 3]) | k.HV108.between(1, 30) | (k.HV121 == 2)) & k.HV108.lt(90)]   # pernah sekolah
k = k[~((k.HV121 == 0) & (k.HV108 >= 12))]                               # sudah tamat SMA, bukan putus sekolah
k = k[k.SekolahKRT.lt(90)]
b = pd.DataFrame({
    'putus_sekolah': (k.HV121 == 0).astype(int).values,
    'usia': k.HV105.astype(int).values,
    'jk': (k.HV104 == 1).astype(int).values,
    'kota': (k.HV025 == 1).astype(int).values,
    'skor_kekayaan': np.round(k.HV271.values / 1e5, 5),
    'jumlah_art': k.HV009.astype(int).values,
    'lama_sekolah_krt': k.SekolahKRT.astype(int).values,
    'anak_kandung': (k.HV101 == 3).astype(int).values,
    'bobot': np.round(k.HV005.values / 1e6, 6)})
simpan(b, 'biner_putus_sekolah.sav',
       {'putus_sekolah': 'Status putus sekolah', 'usia': 'Usia anak (tahun)',
        'jk': 'Jenis kelamin anak', 'kota': 'Daerah tempat tinggal', 'skor_kekayaan': 'Skor indeks kekayaan rumah tangga',
        'jumlah_art': 'Jumlah anggota rumah tangga', 'lama_sekolah_krt': 'Lama sekolah kepala rumah tangga (tahun)',
        'anak_kandung': 'Hubungan dengan kepala rumah tangga', 'bobot': 'Bobot survei (tidak dipakai di model)'},
       {'putus_sekolah': {0: 'Masih bersekolah', 1: 'Putus sekolah'},
        'jk': {0: 'Perempuan', 1: 'Laki-laki'}, 'kota': {0: 'Perdesaan', 1: 'Perkotaan'},
        'anak_kandung': {0: 'Lainnya (cucu, keponakan, anak angkat)', 1: 'Anak kandung'}},
       {'putus_sekolah': 'nominal', 'usia': 'scale', 'jk': 'nominal', 'kota': 'nominal',
        'skor_kekayaan': 'scale', 'jumlah_art': 'scale', 'lama_sekolah_krt': 'scale', 'anak_kandung': 'nominal',
        'bobot': 'scale'})

# ---------------- 2. Multinomial: jenis metode kontrasepsi (SDKI 2017, wanita kawin 15-49 pengguna KB) ----------------
ir = baca_dhs('IDIR71SV.ZIP', 'IDIR71FL.SAV', ['V012', 'V218', 'V133', 'V191', 'V025', 'V481', 'V393', 'V502', 'V312', 'V005'])
MKJP = [2, 6, 7, 11]                         # IUD, MOW, MOP, implan
NON_MKJP = [1, 3, 19, 5, 13, 14, 15, 16, 17, 4, 18]   # pil, suntik 3 dan 1 bulan, kondom, MAL, modern lain
TRADISIONAL = [8, 9, 10, 12]                 # pantang berkala, sanggama terputus, tradisional lain
u = ir[(ir.V502 == 1) & (ir.V312 > 0)].copy()
u['jenis_kb'] = np.select([u.V312.isin(MKJP), u.V312.isin(NON_MKJP), u.V312.isin(TRADISIONAL)], [0, 1, 2], -1)
u = u[(u.jenis_kb >= 0) & u.V133.lt(90) & u.V481.notna() & u.V393.notna()]
m = pd.DataFrame({
    'jenis_kb': u.jenis_kb.astype(int).values,
    'metode_rinci': u.V312.astype(int).values,
    'usia': u.V012.astype(int).values,
    'jumlah_anak': u.V218.astype(int).values,
    'lama_sekolah': u.V133.astype(int).values,
    'skor_kekayaan': np.round(u.V191.values / 1e5, 5),
    'kota': (u.V025 == 1).astype(int).values,
    'asuransi': u.V481.astype(int).values,
    'kunjungan_plkb': u.V393.astype(int).values,
    'bobot': np.round(u.V005.values / 1e6, 6)})
simpan(m, 'multinomial_jenis_kb.sav',
       {'jenis_kb': 'Jenis metode kontrasepsi (BKKBN)', 'metode_rinci': 'Metode kontrasepsi rinci (V312)',
        'usia': 'Usia (tahun)', 'jumlah_anak': 'Jumlah anak masih hidup', 'lama_sekolah': 'Lama sekolah (tahun)',
        'skor_kekayaan': 'Skor indeks kekayaan rumah tangga', 'kota': 'Daerah tempat tinggal',
        'asuransi': 'Kepemilikan asuransi kesehatan', 'kunjungan_plkb': 'Dikunjungi petugas lapangan KB (6 bulan terakhir)',
        'bobot': 'Bobot survei (tidak dipakai di model)'},
       {'jenis_kb': {0: 'MKJP', 1: 'Non-MKJP', 2: 'Tradisional'},
        'metode_rinci': {1: 'Pil', 2: 'IUD', 3: 'Suntik 3 bulan', 5: 'Kondom', 6: 'MOW', 7: 'MOP', 8: 'Pantang berkala',
                         9: 'Sanggama terputus', 10: 'Tradisional lain', 11: 'Implan', 13: 'MAL', 17: 'Modern lain',
                         19: 'Suntik 1 bulan'},
        'kota': {0: 'Perdesaan', 1: 'Perkotaan'}, 'asuransi': {0: 'Tidak', 1: 'Ya'},
        'kunjungan_plkb': {0: 'Tidak', 1: 'Ya'}},
       {'jenis_kb': 'nominal', 'metode_rinci': 'nominal', 'usia': 'scale', 'jumlah_anak': 'scale', 'lama_sekolah': 'scale',
        'skor_kekayaan': 'scale', 'kota': 'nominal', 'asuransi': 'nominal', 'kunjungan_plkb': 'nominal', 'bobot': 'scale'})

# ---------------- 3. Ordinal: status merokok penduduk 15+ (GATS Indonesia 2021) ----------------
g = pd.io.stata.StataReader(str(ROOT / 'GATS 2021' / 'ID_2021_GATS_Public_Use.dta')).read(convert_categoricals=False)
aset = [f'A06{c}' for c in 'ABCDEFGHIJKLMN']
hh = [f'HH4E{i:02d}' for i in range(1, 21)]
diri = g.apply(lambda r: r[f'HH4E{int(r.Selectee):02d}'] == 1, axis=1).astype(int)
o = pd.DataFrame({
    'status_rokok': g.B01.map({3: 0, 2: 1, 1: 2}),
    'usia': g.AGE,
    'jk': (g.A01 == 1).astype(int),
    'pendidikan': g.A04.map({1: 0, 2: 1, 3: 2, 4: 3, 5: 4, 6: 4}),
    'bekerja': np.where(g.A05.isin([1, 2, 3]), 1, np.where(g.A05.isin([4, 5, 6, 7, 8]), 0, np.nan)),
    'kota': (g.Residence == 1).astype(int),
    'aset': (g[aset] == 1).sum(axis=1),
    'perokok_lain': (g[hh] == 1).sum(axis=1) - diri,
    'bobot': g.gatsweight})
o = o[o.status_rokok.notna() & o.pendidikan.notna() & o.bekerja.notna() & ((g[aset] < 0).sum(axis=1) == 0)]
for c in o.columns.drop('bobot'):
    o[c] = o[c].astype(int)
simpan(o.reset_index(drop=True), 'ordinal_status_rokok.sav',
       {'status_rokok': 'Status merokok saat ini', 'usia': 'Usia (tahun)', 'jk': 'Jenis kelamin',
        'pendidikan': 'Pendidikan tertinggi yang ditamatkan', 'bekerja': 'Status pekerjaan',
        'kota': 'Daerah tempat tinggal', 'aset': 'Jumlah jenis barang rumah tangga (0-14)',
        'perokok_lain': 'Jumlah anggota rumah tangga lain yang merokok', 'bobot': 'Bobot survei (tidak dipakai di model)'},
       {'status_rokok': {0: 'Tidak merokok', 1: 'Merokok tidak setiap hari', 2: 'Merokok setiap hari'},
        'jk': {0: 'Perempuan', 1: 'Laki-laki'},
        'pendidikan': {0: 'Tidak tamat SD', 1: 'SD', 2: 'SMP', 3: 'SMA', 4: 'Perguruan tinggi'},
        'bekerja': {0: 'Tidak bekerja', 1: 'Bekerja'}, 'kota': {0: 'Perdesaan', 1: 'Perkotaan'}},
       {'status_rokok': 'ordinal', 'usia': 'scale', 'jk': 'nominal', 'pendidikan': 'ordinal',
        'bekerja': 'nominal', 'kota': 'nominal', 'aset': 'scale', 'perokok_lain': 'scale', 'bobot': 'scale'})
