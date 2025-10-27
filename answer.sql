use cb1;

-- ============================================
-- CASE 1: Query Dasar (SELECT dan WHERE)
-- ============================================

-- DASAR: Tampilkan daftar pasien berusia >= 50 tahun, urut berdasarkan umur tertua
SELECT 
    patient_id,
    name,
    birth_date,
    TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age
FROM patient
WHERE TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) >= 50
ORDER BY age DESC;

-- MENENGAH: Tambahkan kolom kategori umur (< 18: Anak, 18-59: Dewasa, >= 60: Lansia)
SELECT 
    patient_id,
    name,
    birth_date,
    TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) < 18 THEN 'Anak'
        WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) BETWEEN 18 AND 59 THEN 'Dewasa'
        ELSE 'Lansia'
    END AS kategori_umur
FROM patient
ORDER BY age DESC;

-- LANJUT: Hitung persentase pasien lansia dibanding total pasien
SELECT 
    COUNT(*) AS total_pasien,
    SUM(CASE WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) >= 60 THEN 1 ELSE 0 END) AS jumlah_lansia,
    ROUND(
        (SUM(CASE WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) >= 60 THEN 1 ELSE 0 END) * 100.0) / COUNT(*), 
        2
    ) AS persentase_lansia
FROM patient;


-- ============================================
-- CASE 2: Manipulasi Data (INSERT, UPDATE, DELETE)
-- ============================================

-- DASAR: Tambah 5 pasien baru
INSERT INTO patient (name, birth_date, gender, phone) VALUES
('Ahmad Yani', '1980-05-15', 'L', '081234567920'),
('Sari Wulandari', '1992-08-20', 'P', '081234567921'),
('Bambang Hermawan', '1975-12-10', 'L', '081234567922'),
('Ratna Sari', '1988-03-25', 'P', '081234567923'),
('Hadi Purnomo', '1965-07-08', 'L', '081234567924');

-- DASAR: Ubah status 'No-Show' menjadi 'Cancelled'
UPDATE appointment
SET status = 'Cancelled'
WHERE status = 'No-Show';

-- DASAR: Hapus resep dengan qty = 0
DELETE FROM prescription
WHERE qty = 0;

-- MENENGAH: Tambah kolom created_at pada appointment
ALTER TABLE appointment
ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

-- LANJUT: Buat tabel patient_archive dan salin pasien usia >= 60
CREATE TABLE IF NOT EXISTS patient_archive (
    patient_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    gender CHAR(1) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    archived_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO patient_archive (patient_id, name, birth_date, gender, phone)
SELECT patient_id, name, birth_date, gender, phone
FROM patient
WHERE TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) >= 60;


-- ============================================
-- CASE 3: JOIN Dasar
-- ============================================

-- DASAR: Tampilkan daftar appointment beserta nama pasien dan dokter
SELECT 
    a.appt_id,
    p.name AS nama_pasien,
    d.name AS nama_dokter,
    a.appt_date,
    a.appt_time,
    a.status
FROM appointment a
INNER JOIN patient p ON a.patient_id = p.patient_id
INNER JOIN doctor d ON a.doctor_id = d.doctor_id
ORDER BY a.appt_date, a.appt_time;

-- MENENGAH: Tampilkan appointment yang belum memiliki diagnosis (LEFT JOIN)
SELECT 
    a.appt_id,
    p.name AS nama_pasien,
    d.name AS nama_dokter,
    a.appt_date,
    a.status
FROM appointment a
INNER JOIN patient p ON a.patient_id = p.patient_id
INNER JOIN doctor d ON a.doctor_id = d.doctor_id
LEFT JOIN diagnosis dg ON a.appt_id = dg.appt_id
WHERE dg.diag_id IS NULL;

-- LANJUT: Hitung jumlah appointment per dokter (termasuk yang belum punya)
SELECT 
    d.doctor_id,
    d.name AS nama_dokter,
    d.specialty,
    COUNT(a.appt_id) AS jumlah_appointment
FROM doctor d
LEFT JOIN appointment a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name, d.specialty
ORDER BY jumlah_appointment DESC;


-- ============================================
-- CASE 4: Fungsi Skalar & Formatting
-- ============================================

-- DASAR: Tampilkan patient_id, NAMA huruf besar, umur, dan tanggal kunjungan terakhir
SELECT 
    p.patient_id,
    UPPER(p.name) AS nama_upper,
    TIMESTAMPDIFF(YEAR, p.birth_date, CURDATE()) AS umur,
    MAX(a.appt_date) AS kunjungan_terakhir
FROM patient p
LEFT JOIN appointment a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.name, p.birth_date
ORDER BY p.patient_id;

-- MENENGAH: Format nama menjadi "Nama (Umur Tahun)"
SELECT 
    patient_id,
    CONCAT(name, ' (', TIMESTAMPDIFF(YEAR, birth_date, CURDATE()), ' Tahun)') AS nama_format
FROM patient
ORDER BY patient_id;

-- LANJUT: Hitung rata-rata umur pasien per gender
SELECT 
    gender,
    CASE 
        WHEN gender = 'L' THEN 'Laki-laki'
        WHEN gender = 'P' THEN 'Perempuan'
    END AS jenis_kelamin,
    COUNT(*) AS jumlah_pasien,
    ROUND(AVG(TIMESTAMPDIFF(YEAR, birth_date, CURDATE())), 2) AS rata_rata_umur
FROM patient
GROUP BY gender
ORDER BY gender;


-- ============================================
-- CASE 5: Agregasi dan GROUP BY
-- ============================================

-- DASAR: Jumlah appointment per dokter dan rata-rata pembayaran > 300.000
SELECT 
    d.doctor_id,
    d.name AS nama_dokter,
    d.specialty,
    COUNT(a.appt_id) AS jumlah_appointment,
    ROUND(AVG(pay.amount), 2) AS rata_rata_pembayaran
FROM doctor d
INNER JOIN appointment a ON d.doctor_id = a.doctor_id
INNER JOIN payment pay ON a.appt_id = pay.appt_id
GROUP BY d.doctor_id, d.name, d.specialty
HAVING AVG(pay.amount) > 300000
ORDER BY rata_rata_pembayaran DESC;

-- MENENGAH: Total pembayaran per pasien dengan kategori (< 300rb, 300-600rb, > 600rb)
SELECT 
    p.patient_id,
    p.name AS nama_pasien,
    SUM(pay.amount) AS total_pembayaran,
    CASE 
        WHEN SUM(pay.amount) < 300000 THEN '< 300rb'
        WHEN SUM(pay.amount) BETWEEN 300000 AND 600000 THEN '300-600rb'
        ELSE '> 600rb'
    END AS kategori_pembayaran
FROM patient p
INNER JOIN appointment a ON p.patient_id = a.patient_id
INNER JOIN payment pay ON a.appt_id = pay.appt_id
GROUP BY p.patient_id, p.name
ORDER BY total_pembayaran DESC;

-- LANJUT: 5 pasien dengan total pembayaran tertinggi
SELECT 
    p.patient_id,
    p.name AS nama_pasien,
    COUNT(a.appt_id) AS jumlah_kunjungan,
    SUM(pay.amount) AS total_pembayaran
FROM patient p
INNER JOIN appointment a ON p.patient_id = a.patient_id
INNER JOIN payment pay ON a.appt_id = pay.appt_id
GROUP BY p.patient_id, p.name
ORDER BY total_pembayaran DESC
LIMIT 5;


-- ============================================
-- CASE 6: Subquery (Non-Correlated)
-- ============================================

-- DASAR: Pasien yang pernah ke dokter Cardiology
SELECT DISTINCT
    p.patient_id,
    p.name AS nama_pasien,
    p.phone
FROM patient p
INNER JOIN appointment a ON p.patient_id = a.patient_id
WHERE a.doctor_id IN (
    SELECT doctor_id 
    FROM doctor 
    WHERE specialty = 'Cardiology'
);

-- MENENGAH: Pasien yang belum pernah membayar
SELECT 
    p.patient_id,
    p.name AS nama_pasien,
    p.phone
FROM patient p
WHERE p.patient_id NOT IN (
    SELECT DISTINCT a.patient_id
    FROM appointment a
    INNER JOIN payment pay ON a.appt_id = pay.appt_id
);

-- LANJUT: Dokter dengan pendapatan > rata-rata semua dokter
SELECT 
    d.doctor_id,
    d.name AS nama_dokter,
    d.specialty,
    SUM(pay.amount) AS total_pendapatan
FROM doctor d
INNER JOIN appointment a ON d.doctor_id = a.doctor_id
INNER JOIN payment pay ON a.appt_id = pay.appt_id
GROUP BY d.doctor_id, d.name, d.specialty
HAVING SUM(pay.amount) > (
    SELECT AVG(total_per_dokter)
    FROM (
        SELECT SUM(pay2.amount) AS total_per_dokter
        FROM doctor d2
        INNER JOIN appointment a2 ON d2.doctor_id = a2.doctor_id
        INNER JOIN payment pay2 ON a2.appt_id = pay2.appt_id
        GROUP BY d2.doctor_id
    ) AS subquery
)
ORDER BY total_pendapatan DESC;


-- ============================================
-- CASE 7: Subquery Correlated
-- ============================================

-- DASAR: Appointment dengan total biaya resep
SELECT 
    a.appt_id,
    p.name AS nama_pasien,
    d.name AS nama_dokter,
    a.appt_date,
    (SELECT COALESCE(SUM(pr.qty * pr.price), 0)
     FROM prescription pr
     WHERE pr.appt_id = a.appt_id) AS total_biaya_resep
FROM appointment a
INNER JOIN patient p ON a.patient_id = p.patient_id
INNER JOIN doctor d ON a.doctor_id = d.doctor_id
ORDER BY total_biaya_resep DESC;

-- MENENGAH: Tambahkan kategori biaya (< 100rb, 100-300rb, > 300rb)
SELECT 
    a.appt_id,
    p.name AS nama_pasien,
    d.name AS nama_dokter,
    a.appt_date,
    (SELECT COALESCE(SUM(pr.qty * pr.price), 0)
     FROM prescription pr
     WHERE pr.appt_id = a.appt_id) AS total_biaya_resep,
    CASE 
        WHEN (SELECT COALESCE(SUM(pr.qty * pr.price), 0)
              FROM prescription pr
              WHERE pr.appt_id = a.appt_id) < 100000 THEN '< 100rb'
        WHEN (SELECT COALESCE(SUM(pr.qty * pr.price), 0)
              FROM prescription pr
              WHERE pr.appt_id = a.appt_id) BETWEEN 100000 AND 300000 THEN '100-300rb'
        ELSE '> 300rb'
    END AS kategori_biaya
FROM appointment a
INNER JOIN patient p ON a.patient_id = p.patient_id
INNER JOIN doctor d ON a.doctor_id = d.doctor_id
ORDER BY total_biaya_resep DESC;

-- LANJUT: 5 appointment termahal per dokter
SELECT *
FROM (
    SELECT 
        d.name AS nama_dokter,
        a.appt_id,
        p.name AS nama_pasien,
        a.appt_date,
        (SELECT COALESCE(SUM(pr.qty * pr.price), 0)
         FROM prescription pr
         WHERE pr.appt_id = a.appt_id) AS total_biaya_resep
    FROM appointment a
    INNER JOIN patient p ON a.patient_id = p.patient_id
    INNER JOIN doctor d ON a.doctor_id = d.doctor_id
) AS subquery
WHERE (
    SELECT COUNT(*)
    FROM (
        SELECT 
            a2.appt_id,
            a2.doctor_id,
            (SELECT COALESCE(SUM(pr2.qty * pr2.price), 0)
             FROM prescription pr2
             WHERE pr2.appt_id = a2.appt_id) AS biaya
        FROM appointment a2
    ) AS inner_sub
    WHERE inner_sub.doctor_id = (
        SELECT doctor_id 
        FROM appointment a3 
        WHERE a3.appt_id = subquery.appt_id
    )
    AND inner_sub.biaya >= subquery.total_biaya_resep
) <= 5
ORDER BY nama_dokter, total_biaya_resep DESC;


-- ============================================
-- CASE 8: Advanced Query & Analisis Lanjutan
-- ============================================

-- DASAR: 3 pasien paling sering datang ke klinik
SELECT 
    p.patient_id,
    p.name AS nama_pasien,
    p.phone,
    COUNT(a.appt_id) AS jumlah_kunjungan
FROM patient p
INNER JOIN appointment a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.name, p.phone
ORDER BY jumlah_kunjungan DESC
LIMIT 3;

-- MENENGAH: Jumlah pasien unik per dokter
SELECT 
    d.doctor_id,
    d.name AS nama_dokter,
    d.specialty,
    COUNT(DISTINCT a.patient_id) AS jumlah_pasien_unik
FROM doctor d
INNER JOIN appointment a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name, d.specialty
ORDER BY jumlah_pasien_unik DESC;

-- LANJUT: 3 pasien teratas per dokter (ROW_NUMBER OVER PARTITION BY)
SELECT *
FROM (
    SELECT 
        d.name AS nama_dokter,
        p.patient_id,
        p.name AS nama_pasien,
        COUNT(a.appt_id) AS jumlah_kunjungan,
        ROW_NUMBER() OVER (PARTITION BY d.doctor_id ORDER BY COUNT(a.appt_id) DESC) AS ranking
    FROM doctor d
    INNER JOIN appointment a ON d.doctor_id = a.doctor_id
    INNER JOIN patient p ON a.patient_id = p.patient_id
    GROUP BY d.doctor_id, d.name, p.patient_id, p.name
) AS ranked
WHERE ranking <= 3
ORDER BY nama_dokter, ranking;
