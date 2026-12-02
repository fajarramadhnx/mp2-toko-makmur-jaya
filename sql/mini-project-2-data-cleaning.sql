-- MINI PROJECT 2
-- Nama: Fajar Ramadhan

-- Cek: Mencari ID transaksi yang duplikat
SELECT
    id_transaksi,
    COUNT(*) AS jumlah_kemunculan
FROM mp2_transaksi_raw
GROUP BY id_transaksi
HAVING COUNT(*) > 1
ORDER BY id_transaksi;

-- Cek: Melihat seluruh baris yang memiliki ID duplikat
SELECT *
FROM mp2_transaksi_raw
WHERE id_transaksi IN (
    SELECT id_transaksi
    FROM mp2_transaksi_raw
    GROUP BY id_transaksi
    HAVING COUNT(*) > 1
)
ORDER BY id_transaksi;

-- Hapus tabel hasil cleaning sebelumnya jika ada
DROP TABLE IF EXISTS mp2_transaksi_bersih;

-- Buat tabel salinan dengan satu baris per ID transaksi
CREATE TABLE mp2_transaksi_bersih AS
SELECT DISTINCT ON (id_transaksi) *
FROM mp2_transaksi_raw
ORDER BY id_transaksi;

-- Pasang PRIMARY KEY untuk memastikan ID unik
ALTER TABLE mp2_transaksi_bersih
ADD PRIMARY KEY (id_transaksi);

-- Cek: Periksa jumlah baris setelah duplikat dibuang
SELECT COUNT(*) AS jumlah_baris
FROM mp2_transaksi_bersih;

-- Cek: Profiling missing values
SELECT
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (WHERE id_transaksi IS NULL) AS id_transaksi_kosong,
    ROUND(COUNT(*) FILTER (WHERE id_transaksi IS NULL) * 100.0 / COUNT(*), 2) AS persen_id_transaksi,
    COUNT(*) FILTER (WHERE tanggal IS NULL) AS tanggal_kosong,
    ROUND(COUNT(*) FILTER (WHERE tanggal IS NULL) * 100.0 / COUNT(*), 2) AS persen_tanggal,
    COUNT(*) FILTER (WHERE kode_cabang IS NULL) AS kode_cabang_kosong,
    ROUND(COUNT(*) FILTER (WHERE kode_cabang IS NULL) * 100.0 / COUNT(*), 2) AS persen_kode_cabang,
    COUNT(*) FILTER (WHERE nama_pelanggan IS NULL) AS nama_pelanggan_kosong,
    ROUND(COUNT(*) FILTER (WHERE nama_pelanggan IS NULL) * 100.0 / COUNT(*), 2) AS persen_nama_pelanggan,
    COUNT(*) FILTER (WHERE kode_produk IS NULL) AS kode_produk_kosong,
    ROUND(COUNT(*) FILTER (WHERE kode_produk IS NULL) * 100.0 / COUNT(*), 2) AS persen_kode_produk,
    COUNT(*) FILTER (WHERE nama_produk IS NULL) AS nama_produk_kosong,
    ROUND(COUNT(*) FILTER (WHERE nama_produk IS NULL) * 100.0 / COUNT(*), 2) AS persen_nama_produk,
    COUNT(*) FILTER (WHERE kategori IS NULL) AS kategori_kosong,
    ROUND(COUNT(*) FILTER (WHERE kategori IS NULL) * 100.0 / COUNT(*), 2) AS persen_kategori,
    COUNT(*) FILTER (WHERE jumlah IS NULL) AS jumlah_kosong,
    ROUND(COUNT(*) FILTER (WHERE jumlah IS NULL) * 100.0 / COUNT(*), 2) AS persen_jumlah,
    COUNT(*) FILTER (WHERE harga_satuan IS NULL) AS harga_satuan_kosong,
    ROUND(COUNT(*) FILTER (WHERE harga_satuan IS NULL) * 100.0 / COUNT(*), 2) AS persen_harga_satuan,
    COUNT(*) FILTER (WHERE diskon_persen IS NULL) AS diskon_persen_kosong,
    ROUND(COUNT(*) FILTER (WHERE diskon_persen IS NULL) * 100.0 / COUNT(*), 2) AS persen_diskon_persen,
    COUNT(*) FILTER (WHERE metode_pembayaran IS NULL) AS metode_pembayaran_kosong,
    ROUND(COUNT(*) FILTER (WHERE metode_pembayaran IS NULL) * 100.0 / COUNT(*), 2) AS persen_metode_pembayaran
FROM mp2_transaksi_bersih;

-- Cek: Memeriksa variasi format tanggal
SELECT
    tanggal,
    COUNT(*) AS jumlah
FROM mp2_transaksi_bersih
GROUP BY tanggal
ORDER BY tanggal
LIMIT 30;

-- Cek: Menghitung variasi format tanggal
SELECT
    CASE
        WHEN tanggal ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN 'YYYY-MM-DD'
        WHEN tanggal ~ '^[0-9]{4}/[0-9]{2}/[0-9]{2}$'
            THEN 'YYYY/MM/DD'
        WHEN tanggal ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN 'DD-MM-YYYY'
        ELSE 'Format lainnya'
    END AS format_tanggal,
    COUNT(*) AS jumlah_baris
FROM mp2_transaksi_bersih
GROUP BY 1
ORDER BY 1;

-- Menyeragamkan seluruh format tanggal
UPDATE mp2_transaksi_bersih
SET tanggal = CASE
    WHEN tanggal ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN tanggal
    WHEN tanggal ~ '^[0-9]{4}/[0-9]{2}/[0-9]{2}$'
        THEN TO_CHAR(TO_DATE(tanggal, 'YYYY/MM/DD'), 'YYYY-MM-DD')
    WHEN tanggal ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
        THEN TO_CHAR(TO_DATE(tanggal, 'DD-MM-YYYY'), 'YYYY-MM-DD')
    ELSE tanggal
END;

-- Cek: Memastikan semua tanggal sudah seragam
SELECT
    tanggal,
    COUNT(*) AS jumlah
FROM mp2_transaksi_bersih
GROUP BY tanggal
ORDER BY tanggal;

-- Cek: Validasi rentang tanggal setelah standardisasi
SELECT
    MIN(tanggal) AS tanggal_terawal,
    MAX(tanggal) AS tanggal_terakhir,
    COUNT(*) AS total_baris
FROM mp2_transaksi_bersih;

-- Cek: Memeriksa variasi format harga
SELECT
    harga_satuan,
    COUNT(*) AS jumlah
FROM mp2_transaksi_bersih
GROUP BY harga_satuan
ORDER BY harga_satuan
LIMIT 50;

-- Membersihkan harga_satuan
UPDATE mp2_transaksi_bersih
SET harga_satuan = REGEXP_REPLACE(
    harga_satuan,
    '[^0-9]',
    '',
    'g'
);

-- Cek: Memeriksa hasil pembersihan harga
SELECT
    harga_satuan,
    COUNT(*) AS jumlah
FROM mp2_transaksi_bersih
GROUP BY harga_satuan
ORDER BY harga_satuan;

-- Cek: Menghitung nilai harga yang masih mengandung karakter selain angka.
SELECT COUNT(*) AS harga_belum_bersih
FROM mp2_transaksi_bersih
WHERE harga_satuan ~ '[^0-9]';

-- Cek: Memeriksa jumlah dan diskon sebelum konversi
SELECT
    COUNT(*) FILTER (
        WHERE jumlah !~ '^[0-9]+$'
    ) AS jumlah_tidak_valid,
    COUNT(*) FILTER (
        WHERE diskon_persen !~ '^[0-9]+(\.[0-9]+)?$'
    ) AS diskon_tidak_valid
FROM mp2_transaksi_bersih;

-- Mengubah tipe data kolom
ALTER TABLE mp2_transaksi_bersih
    ALTER COLUMN tanggal TYPE DATE
        USING TO_DATE(tanggal, 'YYYY-MM-DD'),
    ALTER COLUMN jumlah TYPE INTEGER
        USING jumlah::INTEGER,
    ALTER COLUMN harga_satuan TYPE NUMERIC(15,2)
        USING harga_satuan::NUMERIC,
    ALTER COLUMN diskon_persen TYPE NUMERIC(5,2)
        USING diskon_persen::NUMERIC;

-- Cek: Memeriksa tipe, presisi, dan skala empat kolom yang telah diubah
SELECT
    column_name,
    data_type,
    numeric_precision,
    numeric_scale
FROM information_schema.columns
WHERE table_name = 'mp2_transaksi_bersih'
  AND column_name IN (
      'tanggal',
      'jumlah',
      'harga_satuan',
      'diskon_persen'
  )
ORDER BY column_name;

-- Standarisasi kode_cabang
UPDATE mp2_transaksi_bersih
SET kode_cabang = UPPER(TRIM(kode_cabang));

-- Cek: Menampilkan setiap kode_cabang dan jumlah transaksinya setelah normalisasi
SELECT
    kode_cabang,
    COUNT(*) AS jumlah_transaksi
FROM mp2_transaksi_bersih
GROUP BY kode_cabang
ORDER BY kode_cabang;

-- Cek: Mencari nama produk yang tidak konsisten
SELECT
    kode_produk,
    COUNT(DISTINCT LOWER(TRIM(nama_produk))) AS variasi_nama,
    STRING_AGG(DISTINCT TRIM(nama_produk), ' | ') AS daftar_nama
FROM mp2_transaksi_bersih
GROUP BY kode_produk
HAVING COUNT(DISTINCT LOWER(TRIM(nama_produk))) > 1
ORDER BY kode_produk;

-- Cek: Membandingkan nama produk transaksi dengan tabel referensi
SELECT
    t.kode_produk,
    STRING_AGG(
        DISTINCT TRIM(t.nama_produk),
        ' | '
    ) AS nama_di_transaksi,
    p.nama_produk AS nama_referensi
FROM mp2_transaksi_bersih t
JOIN produk p
    ON t.kode_produk = p.kode_produk
GROUP BY
    t.kode_produk,
    p.nama_produk
ORDER BY t.kode_produk;

-- Menyeragamkan nama produk berdasarkan tabel referensi
UPDATE mp2_transaksi_bersih t
SET nama_produk = p.nama_produk
FROM produk p
WHERE t.kode_produk = p.kode_produk;

-- Cek: Memastikan satu kode produk hanya memiliki satu nama
SELECT
    kode_produk,
    COUNT(DISTINCT nama_produk) AS variasi_nama,
    MIN(nama_produk) AS nama_produk
FROM mp2_transaksi_bersih
GROUP BY kode_produk
ORDER BY kode_produk;

-- Cek: Memeriksa variasi metode pembayaran
SELECT
    metode_pembayaran,
    COUNT(*) AS jumlah_transaksi
FROM mp2_transaksi_bersih
GROUP BY metode_pembayaran
ORDER BY metode_pembayaran;

-- Standarisasi metode pembayaran
UPDATE mp2_transaksi_bersih
SET metode_pembayaran = CASE
    WHEN LOWER(TRIM(metode_pembayaran))
         IN ('cash', 'tunai')
        THEN 'Tunai'
    WHEN LOWER(TRIM(metode_pembayaran))
         IN ('debit', 'kartu debit')
        THEN 'Kartu Debit'
    WHEN LOWER(TRIM(metode_pembayaran))
         IN ('kredit', 'kartu kredit')
        THEN 'Kartu Kredit'
    WHEN LOWER(TRIM(metode_pembayaran))
         = 'qris'
        THEN 'QRIS'
    ELSE metode_pembayaran
END
WHERE metode_pembayaran IS NOT NULL;

-- Cek: Menampilkan nilai akhir dan jumlah transaksi pada masing-masing metode
SELECT
    metode_pembayaran,
    COUNT(*) AS jumlah_transaksi
FROM mp2_transaksi_bersih
GROUP BY metode_pembayaran
ORDER BY metode_pembayaran;

-- Mengisi NULL metode pembayaran dengan modus
UPDATE mp2_transaksi_bersih
SET metode_pembayaran = 'Tunai'
WHERE metode_pembayaran IS NULL;

-- Cek: Memeriksa distribusi metode pembayaran setelah nilai NULL diisi
SELECT
    metode_pembayaran,
    COUNT(*) AS jumlah_transaksi
FROM mp2_transaksi_bersih
GROUP BY metode_pembayaran
ORDER BY metode_pembayaran;

-- Memeriksa kategori kosong dan kecocokan produk
SELECT
    t.kode_produk,
    COUNT(*) AS jumlah_kosong,
    p.kategori AS kategori_referensi
FROM mp2_transaksi_bersih t
LEFT JOIN produk p
    ON t.kode_produk = p.kode_produk
WHERE t.kategori IS NULL
GROUP BY
    t.kode_produk,
    p.kategori
ORDER BY t.kode_produk;

-- Mengisi kategori NULL berdasarkan tabel produk
UPDATE mp2_transaksi_bersih t
SET kategori = p.kategori
FROM produk p
WHERE t.kode_produk = p.kode_produk
  AND t.kategori IS NULL;

-- Cek: Menampilkan setiap kategori dan jumlah transaksinya
SELECT
    kategori,
    COUNT(*) AS jumlah_transaksi
FROM mp2_transaksi_bersih
GROUP BY kategori
ORDER BY kategori;

-- Cek: Menghitung sisa NULL pada kolom kategori
SELECT COUNT(*) AS kategori_masih_kosong
FROM mp2_transaksi_bersih
WHERE kategori IS NULL;

-- Mengisi nama pelanggan kosong
UPDATE mp2_transaksi_bersih
SET nama_pelanggan = 'Non-member'
WHERE nama_pelanggan IS NULL;

-- Cek: Membandingkan total transaksi, jumlah Non-member, dan sisa nama pelanggan kosong
SELECT
    COUNT(*) AS total_transaksi,
    COUNT(*) FILTER (
        WHERE nama_pelanggan = 'Non-member'
    ) AS jumlah_non_member,
    COUNT(*) FILTER (
        WHERE nama_pelanggan IS NULL
    ) AS nama_masih_kosong
FROM mp2_transaksi_bersih;

-- Pemeriksaan kualitas data menyeluruh setelah proses cleaning utama
SELECT
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (WHERE id_transaksi IS NULL) AS null_id_transaksi,
    COUNT(*) FILTER (WHERE tanggal IS NULL) AS null_tanggal,
    COUNT(*) FILTER (WHERE kode_cabang IS NULL) AS null_kode_cabang,
    COUNT(*) FILTER (WHERE nama_pelanggan IS NULL) AS null_nama_pelanggan,
    COUNT(*) FILTER (WHERE kode_produk IS NULL) AS null_kode_produk,
    COUNT(*) FILTER (WHERE nama_produk IS NULL) AS null_nama_produk,
    COUNT(*) FILTER (WHERE kategori IS NULL) AS null_kategori,
    COUNT(*) FILTER (WHERE jumlah IS NULL) AS null_jumlah,
    COUNT(*) FILTER (WHERE harga_satuan IS NULL) AS null_harga_satuan,
    COUNT(*) FILTER (WHERE diskon_persen IS NULL) AS null_diskon,
    COUNT(*) FILTER (WHERE metode_pembayaran IS NULL) AS null_metode_pembayaran
FROM mp2_transaksi_bersih;

-- Cek: Memastikan tidak ada ID transaksi duplikat
SELECT
    id_transaksi,
    COUNT(*) AS jumlah
FROM mp2_transaksi_bersih
GROUP BY id_transaksi
HAVING COUNT(*) > 1;

-- Cek: Memastikan kategori dan pembayaran sesuai standar
SELECT DISTINCT kategori
FROM mp2_transaksi_bersih
ORDER BY kategori;

-- Cek: Memastikan label metode pembayaran konsisten
SELECT DISTINCT metode_pembayaran
FROM mp2_transaksi_bersih
ORDER BY metode_pembayaran;

-- Cek: Memeriksa kecocokan tabel referensi
SELECT
    COUNT(*) AS total_transaksi,
    COUNT(*) FILTER (
        WHERE p.kode_produk IS NULL
    ) AS produk_tidak_ditemukan,
    COUNT(*) FILTER (
        WHERE c.kode_cabang IS NULL
    ) AS cabang_tidak_ditemukan
FROM mp2_transaksi_bersih t
LEFT JOIN produk p
    ON t.kode_produk = p.kode_produk
LEFT JOIN cabang c
    ON t.kode_cabang = c.kode_cabang;

-- Membuat tabel final penjualan bersih
DROP TABLE IF EXISTS mp2_penjualan_bersih;

CREATE TABLE mp2_penjualan_bersih AS
SELECT
    t.id_transaksi,
    t.tanggal,
    t.nama_produk,
    t.kategori,
    t.jumlah,
    t.harga_satuan,
    t.diskon_persen,
    t.metode_pembayaran,
    c.nama_cabang,
    c.kota,
    CASE
        WHEN t.nama_pelanggan = 'Non-member'
            THEN 'Non-member'
        ELSE 'Member'
    END AS status_member,
    (
        t.jumlah
        * t.harga_satuan
        * (100 - t.diskon_persen) / 100
    ) AS total
FROM mp2_transaksi_bersih t
JOIN produk p
    ON t.kode_produk = p.kode_produk
JOIN cabang c
    ON t.kode_cabang = c.kode_cabang;

-- Cek: Memeriksa jumlah baris dan memastikan kolom hasil utama tidak bernilai NULL
SELECT
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (WHERE total IS NULL) AS total_kosong,
    COUNT(*) FILTER (WHERE nama_cabang IS NULL) AS cabang_kosong,
    COUNT(*) FILTER (WHERE kota IS NULL) AS kota_kosong,
    COUNT(*) FILTER (WHERE status_member IS NULL) AS status_kosong
FROM mp2_penjualan_bersih;

-- Cek: Data tabel final
SELECT *
FROM mp2_penjualan_bersih
LIMIT 20;

-- Merapikan tipe data kolom total menjadi 2 angka desimal
ALTER TABLE mp2_penjualan_bersih
ALTER COLUMN total TYPE NUMERIC(15,2)
USING ROUND(total, 2);
