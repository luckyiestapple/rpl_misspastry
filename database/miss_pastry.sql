-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Dec 10, 2026 at 06:17 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `miss_pastry`
--

-- --------------------------------------------------------

--
-- Table structure for table `api_token`
--

CREATE TABLE `api_token` (
  `id_token` int(10) UNSIGNED NOT NULL,
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customer`
--

CREATE TABLE `customer` (
  `id_customer` int(10) UNSIGNED NOT NULL,
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `no_telepon` varchar(20) NOT NULL,
  `alamat_kontak` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `customer`
--

INSERT INTO `customer` (`id_customer`, `id_pengguna`, `no_telepon`, `alamat_kontak`) VALUES
(1, 4, '081200000071', 'Medan'),
(2, 5, '081200000092', 'Medan');

-- --------------------------------------------------------

--
-- Table structure for table `detail_keranjang`
--

CREATE TABLE `detail_keranjang` (
  `id_detail_keranjang` int(10) UNSIGNED NOT NULL,
  `id_keranjang` int(10) UNSIGNED NOT NULL,
  `id_produk` int(10) UNSIGNED NOT NULL,
  `jumlah` int(10) UNSIGNED NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `catatan_item` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `detail_pesanan`
--

CREATE TABLE `detail_pesanan` (
  `id_detail_pesanan` int(10) UNSIGNED NOT NULL,
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `id_produk` int(10) UNSIGNED NOT NULL,
  `jumlah` int(10) UNSIGNED NOT NULL,
  `harga_satuan_saat_pesan` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `catatan_item` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `detail_resep`
--

CREATE TABLE `detail_resep` (
  `id_detail_resep` int(10) UNSIGNED NOT NULL,
  `id_resep` int(10) UNSIGNED NOT NULL,
  `id_bahan` int(10) UNSIGNED NOT NULL,
  `takaran` decimal(12,2) NOT NULL,
  `satuan_takaran` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `detail_resep`
--

INSERT INTO `detail_resep` (`id_detail_resep`, `id_resep`, `id_bahan`, `takaran`, `satuan_takaran`) VALUES
(1, 1, 1, 150.00, 'gram'),
(2, 1, 10, 250.00, 'gram'),
(3, 1, 11, 125.00, 'gram'),
(4, 1, 13, 200.00, 'gram'),
(5, 1, 7, 105.00, 'gram'),
(6, 1, 9, 2.00, 'gram'),
(7, 1, 16, 500.00, 'gram'),
(8, 1, 3, 45.00, 'gram'),
(9, 1, 14, 40.00, 'gram'),
(10, 1, 25, 3.00, 'gram'),
(11, 1, 19, 150.00, 'gram'),
(12, 1, 20, 40.00, 'gram'),
(13, 1, 22, 30.00, 'gram'),
(14, 2, 1, 290.00, 'gram'),
(15, 2, 16, 900.00, 'gram'),
(16, 2, 13, 50.00, 'gram'),
(17, 2, 4, 25.00, 'gram'),
(18, 2, 12, 220.00, 'gram'),
(19, 2, 9, 4.00, 'gram'),
(20, 2, 31, 250.00, 'gram'),
(21, 2, 32, 150.00, 'gram'),
(22, 2, 33, 150.00, 'gram'),
(23, 2, 34, 50.00, 'gram'),
(24, 2, 11, 25.00, 'gram'),
(25, 2, 35, 15.00, 'gram'),
(26, 2, 7, 15.00, 'gram'),
(27, 2, 38, 10.00, 'gram'),
(28, 2, 6, 250.00, 'gram'),
(29, 2, 15, 100.00, 'gram'),
(30, 3, 13, 300.00, 'gram'),
(31, 3, 14, 60.00, 'gram'),
(32, 3, 7, 140.00, 'gram'),
(33, 3, 11, 130.00, 'gram'),
(34, 3, 2, 110.00, 'gram'),
(35, 3, 3, 15.00, 'gram'),
(36, 3, 17, 15.00, 'gram'),
(37, 3, 28, 10.00, 'gram'),
(38, 3, 26, 8.00, 'gram'),
(39, 3, 23, 150.00, 'gram'),
(40, 3, 24, 80.00, 'gram'),
(41, 4, 13, 250.00, 'gram'),
(42, 4, 7, 150.00, 'gram'),
(43, 4, 2, 140.00, 'gram'),
(44, 4, 11, 120.00, 'gram'),
(45, 4, 3, 20.00, 'gram'),
(46, 4, 21, 10.00, 'gram'),
(47, 4, 28, 8.00, 'gram'),
(48, 4, 26, 8.00, 'gram'),
(49, 4, 23, 350.00, 'gram'),
(50, 4, 19, 60.00, 'gram'),
(51, 4, 49, 50.00, 'gram'),
(52, 5, 2, 300.00, 'gram'),
(53, 5, 11, 200.00, 'gram'),
(54, 5, 8, 50.00, 'gram'),
(55, 5, 14, 60.00, 'gram'),
(56, 5, 10, 165.00, 'gram'),
(57, 5, 16, 500.00, 'gram'),
(58, 5, 7, 105.00, 'gram'),
(59, 5, 3, 45.00, 'gram'),
(60, 5, 25, 3.00, 'gram'),
(61, 5, 46, 150.00, 'gram'),
(62, 5, 47, 120.00, 'gram'),
(63, 5, 48, 120.00, 'gram'),
(64, 5, 29, 4.00, 'gram'),
(65, 6, 2, 350.00, 'gram'),
(66, 6, 11, 200.00, 'gram'),
(67, 6, 8, 60.00, 'gram'),
(68, 6, 14, 40.00, 'gram'),
(69, 6, 17, 15.00, 'gram'),
(70, 6, 10, 15.00, 'gram'),
(71, 6, 50, 600.00, 'gram'),
(72, 6, 7, 150.00, 'gram'),
(73, 6, 44, 3.00, 'gram'),
(74, 6, 45, 1.00, 'gram'),
(75, 6, 9, 1.00, 'gram'),
(76, 6, 16, 5.00, 'gram'),
(77, 7, 18, 1000.00, 'gram'),
(78, 7, 4, 300.00, 'gram'),
(79, 7, 7, 300.00, 'gram'),
(80, 7, 5, 150.00, 'gram'),
(81, 7, 12, 10.00, 'gram'),
(82, 7, 9, 5.00, 'gram'),
(83, 7, 43, 5.00, 'gram'),
(84, 7, 27, 5.00, 'gram'),
(85, 8, 51, 300.00, 'gram'),
(86, 8, 40, 3.00, 'gram'),
(87, 8, 1, 20.00, 'gram'),
(88, 8, 10, 30.00, 'gram'),
(89, 8, 31, 300.00, 'gram'),
(90, 8, 33, 150.00, 'gram'),
(91, 8, 34, 80.00, 'gram'),
(92, 8, 37, 20.00, 'gram'),
(93, 8, 35, 15.00, 'gram'),
(94, 8, 38, 12.00, 'gram'),
(95, 8, 39, 10.00, 'gram'),
(96, 8, 12, 200.00, 'gram'),
(97, 9, 52, 500.00, 'gram'),
(98, 9, 18, 500.00, 'gram'),
(99, 9, 9, 6.00, 'gram'),
(100, 9, 43, 5.00, 'gram'),
(101, 9, 31, 300.00, 'gram'),
(102, 9, 36, 30.00, 'gram'),
(103, 9, 12, 20.00, 'gram'),
(104, 9, 35, 15.00, 'gram'),
(105, 9, 7, 15.00, 'gram'),
(106, 9, 41, 10.00, 'gram'),
(107, 9, 42, 10.00, 'gram'),
(108, 9, 38, 11.00, 'gram'),
(109, 9, 53, 150.00, 'gram'),
(110, 10, 16, 1200.00, 'gram'),
(111, 10, 7, 160.00, 'gram'),
(112, 10, 21, 35.00, 'gram'),
(113, 10, 3, 20.00, 'gram'),
(114, 10, 29, 14.00, 'gram'),
(115, 10, 9, 1.00, 'gram'),
(116, 10, 30, 270.00, 'gram');

-- --------------------------------------------------------

--
-- Table structure for table `keranjang`
--

CREATE TABLE `keranjang` (
  `id_keranjang` int(10) UNSIGNED NOT NULL,
  `id_customer` int(10) UNSIGNED NOT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `komplain`
--

CREATE TABLE `komplain` (
  `id_komplain` int(10) UNSIGNED NOT NULL,
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `id_customer` int(10) UNSIGNED NOT NULL,
  `alasan_komplain` varchar(100) DEFAULT NULL,
  `deskripsi_komplain` text NOT NULL,
  `bukti_foto_url` varchar(255) DEFAULT NULL,
  `status_komplain` enum('Menunggu','Diproses','Selesai','Ditolak') NOT NULL DEFAULT 'Menunggu',
  `tanggapan_admin` text DEFAULT NULL,
  `tanggal_komplain` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `log_status_pesanan`
--

CREATE TABLE `log_status_pesanan` (
  `id_log` int(10) UNSIGNED NOT NULL,
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `diubah_oleh` int(10) UNSIGNED NOT NULL,
  `status_sebelumnya` varchar(30) DEFAULT NULL,
  `status_baru` varchar(30) NOT NULL,
  `waktu_perubahan` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `version` varchar(255) NOT NULL,
  `class` varchar(255) NOT NULL,
  `group` varchar(255) NOT NULL,
  `namespace` varchar(255) NOT NULL,
  `time` int(11) NOT NULL,
  `batch` int(11) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `version`, `class`, `group`, `namespace`, `time`, `batch`) VALUES
(1, '2026-11-25-000001', 'App\\Database\\Migrations\\BuatSemuaTabel', 'default', 'App', 1795619203, 1);

-- --------------------------------------------------------

--
-- Table structure for table `pemakaian_bahan_produksi`
--

CREATE TABLE `pemakaian_bahan_produksi` (
  `id_pemakaian` int(10) UNSIGNED NOT NULL,
  `id_produksi` int(10) UNSIGNED NOT NULL,
  `id_bahan` int(10) UNSIGNED NOT NULL,
  `jumlah_digunakan` decimal(10,2) NOT NULL,
  `satuan` varchar(50) NOT NULL,
  `catatan` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pembayaran`
--

CREATE TABLE `pembayaran` (
  `id_pembayaran` int(10) UNSIGNED NOT NULL,
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `tanggal_pembayaran` datetime DEFAULT NULL,
  `nominal` decimal(12,2) NOT NULL,
  `metode_pembayaran` varchar(50) DEFAULT NULL,
  `status_pembayaran` enum('BELUM_LUNAS','LUNAS') NOT NULL DEFAULT 'BELUM_LUNAS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pengeluaran`
--

CREATE TABLE `pengeluaran` (
  `id_pengeluaran` int(10) UNSIGNED NOT NULL,
  `dicatat_oleh` int(10) UNSIGNED NOT NULL,
  `tanggal_pengeluaran` date NOT NULL,
  `kategori` varchar(50) NOT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `nominal` decimal(12,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pengguna`
--

CREATE TABLE `pengguna` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `nama` varchar(100) NOT NULL,
  `username_email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('OWNER','ANAK_OWNER','CUSTOMER') NOT NULL,
  `izin_akses_keuangan` tinyint(1) NOT NULL DEFAULT 0,
  `izin_lihat_resep` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pengguna`
--

INSERT INTO `pengguna` (`id_pengguna`, `nama`, `username_email`, `password_hash`, `role`, `izin_akses_keuangan`, `izin_lihat_resep`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Owner Miss Pastry', 'owner@misspastry.test', '$2y$10$vbDJxeFuTH05u0fkx4V6DOv2.u67WU3Bma2Dmhr0Yd7t2UuZswT0.', 'OWNER', 1, 1, 1, '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(2, 'Anak Owner 1', 'anak1@misspastry.test', '$2y$10$Ar1ETCoj4YHQ7VsFEfEmZeDsCacIbqQwMYfT/ztnDXz0xkPhiO6Uq', 'ANAK_OWNER', 0, 0, 1, '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(3, 'Anak Owner 2', 'anak2@misspastry.test', '$2y$10$pGMtkPoiTf1UXNpALDwWZumZoPn34.GtgvGQnMrPuWbdnxXEgJWPG', 'ANAK_OWNER', 1, 1, 1, '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(4, 'Customer Satu', 'cust1@misspastry.test', '$2y$10$JxbW7lhLX/8e08yELNjozeZlxaDQLorm2kNCdELiQeh9h5.tW038q', 'CUSTOMER', 0, 0, 1, '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(5, 'Customer Dua', 'cust2@misspastry.test', '$2y$10$N1JJE81EBdOpO5th6VFXN.CHgqe7AwT9ISp.9LNppgRraUs7EXmMe', 'CUSTOMER', 0, 0, 1, '2026-11-25 15:06:50', '2026-11-25 15:06:50');

-- --------------------------------------------------------

--
-- Table structure for table `pesanan`
--

CREATE TABLE `pesanan` (
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `kode_antrian` varchar(20) DEFAULT NULL,
  `id_customer` int(10) UNSIGNED DEFAULT NULL,
  `nama_pelanggan_manual` varchar(100) DEFAULT NULL,
  `no_telepon_manual` varchar(20) DEFAULT NULL,
  `sumber_pesanan` varchar(50) NOT NULL DEFAULT 'Aplikasi',
  `tanggal_pemesanan` datetime NOT NULL,
  `tanggal_kebutuhan` date NOT NULL,
  `nama_kurir` varchar(100) DEFAULT NULL,
  `tanggal_diterima` datetime DEFAULT NULL,
  `catatan_pesanan` text DEFAULT NULL,
  `total_transaksi` decimal(12,2) NOT NULL,
  `status_pesanan` enum('PESANAN_DITERIMA','MENUNGGU_PRODUKSI','DALAM_PRODUKSI','PESANAN_SIAP','KURIR_DIPESAN','DALAM_PENGIRIMAN','SELESAI') NOT NULL DEFAULT 'PESANAN_DITERIMA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `produk`
--

CREATE TABLE `produk` (
  `id_produk` int(10) UNSIGNED NOT NULL,
  `nama_kue` varchar(100) NOT NULL,
  `kategori` varchar(50) NOT NULL,
  `harga` decimal(12,2) NOT NULL,
  `foto_url` varchar(255) DEFAULT NULL,
  `deskripsi` text DEFAULT NULL,
  `status_ketersediaan` enum('TERSEDIA','TIDAK_TERSEDIA') NOT NULL DEFAULT 'TERSEDIA',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `produk`
--

INSERT INTO `produk` (`id_produk`, `nama_kue`, `kategori`, `harga`, `foto_url`, `deskripsi`, `status_ketersediaan`, `created_at`, `updated_at`) VALUES
(1, 'Eclair (Topping Cokelat Bergaris)', 'Pastry', 5000.00, NULL, 'Choux pastry isi vla vanila dengan topping cokelat bergaris', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(2, 'Risoles (Ragout Ayam Sayur)', 'Gorengan / Gurih', 6000.00, NULL, 'Risoles kulit lembut dengan isian ragout ayam dan sayur', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(3, 'Mini Roll Cake Mocca', 'Cake', 5500.00, NULL, 'Bolu gulung mocca mini bergaris krim putih', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(4, 'Mini Tart Mocca', 'Cake', 7000.00, NULL, 'Mini tart mocca dengan cover buttercream dan ceri merah', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(5, 'Pie Buah (Stroberi, Kiwi, Anggur)', 'Pie', 6500.00, NULL, 'Pie renyah isi vla vanila dengan topping buah segar', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(6, 'Pie Nenas', 'Pie', 5500.00, NULL, 'Pie dengan isian selai nanas homemade dan kisi atas', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(7, 'Lapis Kanji', 'Kue Tradisional', 4000.00, NULL, 'Kue lapis kanji kenyal aroma pandan', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(8, 'Chic Samosa (Segitiga Kuning)', 'Gorengan / Gurih', 5000.00, NULL, 'Samosa segitiga kuning renyah isi ayam kari', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(9, 'Lemper Ayam', 'Kue Tradisional', 5000.00, NULL, 'Lemper ketan gurih isi ayam suwir bungkus daun pisang', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25'),
(10, 'Pudding Oreo', 'Pudding', 6000.00, NULL, 'Puding susu dan cokelat lapis dengan remah dan keping Oreo', 'TERSEDIA', '2026-12-10 11:44:25', '2026-12-10 11:44:25');

-- --------------------------------------------------------

--
-- Table structure for table `produksi`
--

CREATE TABLE `produksi` (
  `id_produksi` int(10) UNSIGNED NOT NULL,
  `id_pesanan` int(10) UNSIGNED NOT NULL,
  `dikelola_oleh` int(10) UNSIGNED NOT NULL,
  `tanggal_produksi_h1` date NOT NULL,
  `hasil_hitung_kue_manual` int(10) UNSIGNED DEFAULT NULL,
  `catatan_kebutuhan_manual` text DEFAULT NULL,
  `status_produksi` enum('BELUM_MULAI','DALAM_PRODUKSI','SELESAI') NOT NULL DEFAULT 'BELUM_MULAI',
  `is_kerja_harian_aktif` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `resep`
--

CREATE TABLE `resep` (
  `id_resep` int(10) UNSIGNED NOT NULL,
  `id_produk` int(10) UNSIGNED DEFAULT NULL,
  `nama_resep` varchar(100) NOT NULL,
  `hasil_jadi` decimal(10,2) NOT NULL DEFAULT 1.00,
  `satuan_hasil` varchar(50) NOT NULL DEFAULT 'Pcs',
  `langkah_pembuatan` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `resep`
--

INSERT INTO `resep` (`id_resep`, `id_produk`, `nama_resep`, `hasil_jadi`, `satuan_hasil`, `langkah_pembuatan`) VALUES
(1, 1, 'Resep Eclair Topping Cokelat Bergaris', 20.00, 'Pcs', 'Buat kulit choux, panggang, isi vla vanila, celup DCC dan beri garis WCC.'),
(2, 2, 'Resep Risoles Ragout Ayam Sayur', 25.00, 'Pcs', 'Buat kulit dadar, masak isian ragout ayam sayur, lipat, balur panir, goreng.'),
(3, 3, 'Resep Mini Roll Cake Mocca', 24.00, 'Potong', 'Panggang bolu mocca di 2 loyang 24x24 cm, oles buttercream mocca, gulung, beri garis krim putih.'),
(4, 4, 'Resep Mini Tart Mocca', 20.00, 'Pcs', 'Panggang base cake mocca, cover buttercream mocca, hias DCC serut dan ceri merah.'),
(5, 5, 'Resep Pie Buah', 25.00, 'Pcs', 'Panggang kulit pie, isi vla vanila, susun stroberi, kiwi, anggur, siram glaze bening.'),
(6, 6, 'Resep Pie Nenas', 25.00, 'Pcs', 'Masak selai nanas, cetak kulit pie, isi selai, tutup kisi, oles kuning telur, panggang.'),
(7, 7, 'Resep Lapis Kanji', 24.00, 'Potong', 'Campur santan, tepung tapioka, tepung beras, gula, kukus berlapis di loyang 20x20 cm.'),
(8, 8, 'Resep Chic Samosa', 30.00, 'Pcs', 'Masak isian ayam kari, lipat segitiga dengan kulit samosa, rekatkan, goreng.'),
(9, 9, 'Resep Lemper Ayam', 25.00, 'Pcs', 'Kukus ketan santan, masak ayam suwir berbumbu, bentuk dan bungkus daun pisang.'),
(10, 10, 'Resep Pudding Oreo', 20.00, 'Cup', 'Masak lapisan puding susu dan cokelat, tuang ke cup bersama remah Oreo, beri topping Oreo.');

-- --------------------------------------------------------

--
-- Table structure for table `riwayat_stok`
--

CREATE TABLE `riwayat_stok` (
  `id_riwayat_stok` int(10) UNSIGNED NOT NULL,
  `id_bahan` int(10) UNSIGNED NOT NULL,
  `id_pengeluaran` int(10) UNSIGNED DEFAULT NULL,
  `dicatat_oleh` int(10) UNSIGNED NOT NULL,
  `jenis_mutasi` enum('Masuk','Keluar','Penyesuaian') NOT NULL,
  `jumlah_perubahan` decimal(10,2) NOT NULL,
  `stok_sebelum` decimal(10,2) NOT NULL,
  `stok_sesudah` decimal(10,2) NOT NULL,
  `stok_nyata` decimal(10,2) DEFAULT NULL,
  `selisih` decimal(10,2) DEFAULT NULL,
  `keterangan` text DEFAULT NULL,
  `waktu_mutasi` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stok_bahan`
--

CREATE TABLE `stok_bahan` (
  `id_bahan` int(10) UNSIGNED NOT NULL,
  `nama_bahan` varchar(100) NOT NULL,
  `jumlah_stok` decimal(12,2) NOT NULL DEFAULT 0.00,
  `satuan` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `stok_bahan`
--

INSERT INTO `stok_bahan` (`id_bahan`, `nama_bahan`, `jumlah_stok`, `satuan`) VALUES
(1, 'Tepung Terigu Protein Sedang', 5000.00, 'gram'),
(2, 'Tepung Terigu Protein Rendah', 5000.00, 'gram'),
(3, 'Tepung Maizena', 5000.00, 'gram'),
(4, 'Tepung Tapioka / Kanji', 5000.00, 'gram'),
(5, 'Tepung Beras', 5000.00, 'gram'),
(6, 'Tepung Panir / Roti', 5000.00, 'gram'),
(7, 'Gula Pasir', 5000.00, 'gram'),
(8, 'Gula Halus', 5000.00, 'gram'),
(9, 'Garam', 5000.00, 'gram'),
(10, 'Air', 5000.00, 'gram'),
(11, 'Margarin / Butter', 5000.00, 'gram'),
(12, 'Minyak Goreng', 5000.00, 'gram'),
(13, 'Telur Utuh', 5000.00, 'gram'),
(14, 'Kuning Telur', 5000.00, 'gram'),
(15, 'Putih Telur', 5000.00, 'gram'),
(16, 'Susu Cair UHT', 5000.00, 'gram'),
(17, 'Susu Bubuk', 5000.00, 'gram'),
(18, 'Santan Kental', 5000.00, 'gram'),
(19, 'Dark Cooking Chocolate (DCC)', 5000.00, 'gram'),
(20, 'White Cooking Chocolate (WCC)', 5000.00, 'gram'),
(21, 'Cokelat Bubuk', 5000.00, 'gram'),
(22, 'Whipping Cream Cair', 5000.00, 'gram'),
(23, 'Buttercream Mocca', 5000.00, 'gram'),
(24, 'Buttercream Putih', 5000.00, 'gram'),
(25, 'Pasta Vanila', 5000.00, 'gram'),
(26, 'Pasta Mocca', 5000.00, 'gram'),
(27, 'Pasta Pandan / Pewarna Makanan', 5000.00, 'gram'),
(28, 'Emulsifier (SP)', 5000.00, 'gram'),
(29, 'Bubuk Agar-Agar Plain', 5000.00, 'gram'),
(30, 'Biskuit Oreo', 5000.00, 'gram'),
(31, 'Daging Ayam', 5000.00, 'gram'),
(32, 'Wortel', 5000.00, 'gram'),
(33, 'Kentang', 5000.00, 'gram'),
(34, 'Bawang Bombay', 5000.00, 'gram'),
(35, 'Bawang Putih', 5000.00, 'gram'),
(36, 'Bawang Merah', 5000.00, 'gram'),
(37, 'Daun Bawang', 5000.00, 'gram'),
(38, 'Bumbu Halus / Rempah (Lada, Kaldu, Ketumbar)', 5000.00, 'gram'),
(39, 'Bubuk Kari', 5000.00, 'gram'),
(40, 'Bubuk Kunyit / Pewarna Kuning', 5000.00, 'gram'),
(41, 'Kemiri Sangrai', 5000.00, 'gram'),
(42, 'Rempah Daun (Serai, Salam, Jeruk)', 5000.00, 'gram'),
(43, 'Daun Pandan', 5000.00, 'gram'),
(44, 'Kayu Manis Batang', 5000.00, 'gram'),
(45, 'Cengkeh', 5000.00, 'gram'),
(46, 'Stroberi Segar', 5000.00, 'gram'),
(47, 'Kiwi Segar', 5000.00, 'gram'),
(48, 'Anggur Segar', 5000.00, 'gram'),
(49, 'Ceri Merah Tangkai', 5000.00, 'gram'),
(50, 'Nanas Matang Parut', 5000.00, 'gram'),
(51, 'Kulit Samosa / Lumpia Kuning', 5000.00, 'gram'),
(52, 'Beras Ketan Putih', 5000.00, 'gram'),
(53, 'Daun Pisang', 5000.00, 'gram');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `api_token`
--
ALTER TABLE `api_token`
  ADD PRIMARY KEY (`id_token`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `api_token_id_pengguna_foreign` (`id_pengguna`);

--
-- Indexes for table `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`id_customer`),
  ADD UNIQUE KEY `id_pengguna` (`id_pengguna`);

--
-- Indexes for table `detail_keranjang`
--
ALTER TABLE `detail_keranjang`
  ADD PRIMARY KEY (`id_detail_keranjang`),
  ADD KEY `detail_keranjang_id_keranjang_foreign` (`id_keranjang`),
  ADD KEY `detail_keranjang_id_produk_foreign` (`id_produk`);

--
-- Indexes for table `detail_pesanan`
--
ALTER TABLE `detail_pesanan`
  ADD PRIMARY KEY (`id_detail_pesanan`),
  ADD KEY `detail_pesanan_id_pesanan_foreign` (`id_pesanan`),
  ADD KEY `detail_pesanan_id_produk_foreign` (`id_produk`);

--
-- Indexes for table `detail_resep`
--
ALTER TABLE `detail_resep`
  ADD PRIMARY KEY (`id_detail_resep`),
  ADD KEY `detail_resep_id_resep_foreign` (`id_resep`),
  ADD KEY `detail_resep_id_bahan_foreign` (`id_bahan`);

--
-- Indexes for table `keranjang`
--
ALTER TABLE `keranjang`
  ADD PRIMARY KEY (`id_keranjang`),
  ADD UNIQUE KEY `id_customer` (`id_customer`);

--
-- Indexes for table `komplain`
--
ALTER TABLE `komplain`
  ADD PRIMARY KEY (`id_komplain`),
  ADD KEY `fk_komplain_pesanan` (`id_pesanan`),
  ADD KEY `fk_komplain_customer` (`id_customer`);

--
-- Indexes for table `log_status_pesanan`
--
ALTER TABLE `log_status_pesanan`
  ADD PRIMARY KEY (`id_log`),
  ADD KEY `log_status_pesanan_id_pesanan_foreign` (`id_pesanan`),
  ADD KEY `log_status_pesanan_diubah_oleh_foreign` (`diubah_oleh`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `pemakaian_bahan_produksi`
--
ALTER TABLE `pemakaian_bahan_produksi`
  ADD PRIMARY KEY (`id_pemakaian`),
  ADD KEY `fk_pbp_produksi` (`id_produksi`),
  ADD KEY `fk_pbp_bahan` (`id_bahan`);

--
-- Indexes for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD PRIMARY KEY (`id_pembayaran`),
  ADD UNIQUE KEY `id_pesanan` (`id_pesanan`);

--
-- Indexes for table `pengeluaran`
--
ALTER TABLE `pengeluaran`
  ADD PRIMARY KEY (`id_pengeluaran`),
  ADD KEY `pengeluaran_dicatat_oleh_foreign` (`dicatat_oleh`);

--
-- Indexes for table `pengguna`
--
ALTER TABLE `pengguna`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD UNIQUE KEY `username_email` (`username_email`);

--
-- Indexes for table `pesanan`
--
ALTER TABLE `pesanan`
  ADD PRIMARY KEY (`id_pesanan`),
  ADD UNIQUE KEY `uniq_pesanan_kode_antrian` (`kode_antrian`),
  ADD KEY `pesanan_id_customer_foreign` (`id_customer`),
  ADD KEY `tanggal_kebutuhan` (`tanggal_kebutuhan`);

--
-- Indexes for table `produk`
--
ALTER TABLE `produk`
  ADD PRIMARY KEY (`id_produk`);

--
-- Indexes for table `produksi`
--
ALTER TABLE `produksi`
  ADD PRIMARY KEY (`id_produksi`),
  ADD KEY `produksi_id_pesanan_foreign` (`id_pesanan`),
  ADD KEY `produksi_dikelola_oleh_foreign` (`dikelola_oleh`);

--
-- Indexes for table `resep`
--
ALTER TABLE `resep`
  ADD PRIMARY KEY (`id_resep`),
  ADD UNIQUE KEY `id_produk` (`id_produk`);

--
-- Indexes for table `riwayat_stok`
--
ALTER TABLE `riwayat_stok`
  ADD PRIMARY KEY (`id_riwayat_stok`),
  ADD KEY `fk_rs_bahan` (`id_bahan`),
  ADD KEY `fk_rs_pengeluaran` (`id_pengeluaran`),
  ADD KEY `fk_rs_pengguna` (`dicatat_oleh`);

--
-- Indexes for table `stok_bahan`
--
ALTER TABLE `stok_bahan`
  ADD PRIMARY KEY (`id_bahan`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `api_token`
--
ALTER TABLE `api_token`
  MODIFY `id_token` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `customer`
--
ALTER TABLE `customer`
  MODIFY `id_customer` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `detail_keranjang`
--
ALTER TABLE `detail_keranjang`
  MODIFY `id_detail_keranjang` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `detail_pesanan`
--
ALTER TABLE `detail_pesanan`
  MODIFY `id_detail_pesanan` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `detail_resep`
--
ALTER TABLE `detail_resep`
  MODIFY `id_detail_resep` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=117;

--
-- AUTO_INCREMENT for table `keranjang`
--
ALTER TABLE `keranjang`
  MODIFY `id_keranjang` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `komplain`
--
ALTER TABLE `komplain`
  MODIFY `id_komplain` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `log_status_pesanan`
--
ALTER TABLE `log_status_pesanan`
  MODIFY `id_log` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `pemakaian_bahan_produksi`
--
ALTER TABLE `pemakaian_bahan_produksi`
  MODIFY `id_pemakaian` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pembayaran`
--
ALTER TABLE `pembayaran`
  MODIFY `id_pembayaran` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pengeluaran`
--
ALTER TABLE `pengeluaran`
  MODIFY `id_pengeluaran` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pengguna`
--
ALTER TABLE `pengguna`
  MODIFY `id_pengguna` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `pesanan`
--
ALTER TABLE `pesanan`
  MODIFY `id_pesanan` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `produk`
--
ALTER TABLE `produk`
  MODIFY `id_produk` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `produksi`
--
ALTER TABLE `produksi`
  MODIFY `id_produksi` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `resep`
--
ALTER TABLE `resep`
  MODIFY `id_resep` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `riwayat_stok`
--
ALTER TABLE `riwayat_stok`
  MODIFY `id_riwayat_stok` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stok_bahan`
--
ALTER TABLE `stok_bahan`
  MODIFY `id_bahan` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=54;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `api_token`
--
ALTER TABLE `api_token`
  ADD CONSTRAINT `api_token_id_pengguna_foreign` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `customer`
--
ALTER TABLE `customer`
  ADD CONSTRAINT `customer_id_pengguna_foreign` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;

--
-- Constraints for table `detail_keranjang`
--
ALTER TABLE `detail_keranjang`
  ADD CONSTRAINT `detail_keranjang_id_keranjang_foreign` FOREIGN KEY (`id_keranjang`) REFERENCES `keranjang` (`id_keranjang`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `detail_keranjang_id_produk_foreign` FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`) ON UPDATE CASCADE;

--
-- Constraints for table `detail_pesanan`
--
ALTER TABLE `detail_pesanan`
  ADD CONSTRAINT `detail_pesanan_id_pesanan_foreign` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `detail_pesanan_id_produk_foreign` FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`) ON UPDATE CASCADE;

--
-- Constraints for table `detail_resep`
--
ALTER TABLE `detail_resep`
  ADD CONSTRAINT `detail_resep_id_bahan_foreign` FOREIGN KEY (`id_bahan`) REFERENCES `stok_bahan` (`id_bahan`) ON UPDATE CASCADE,
  ADD CONSTRAINT `detail_resep_id_resep_foreign` FOREIGN KEY (`id_resep`) REFERENCES `resep` (`id_resep`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `keranjang`
--
ALTER TABLE `keranjang`
  ADD CONSTRAINT `keranjang_id_customer_foreign` FOREIGN KEY (`id_customer`) REFERENCES `customer` (`id_customer`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `komplain`
--
ALTER TABLE `komplain`
  ADD CONSTRAINT `fk_komplain_customer` FOREIGN KEY (`id_customer`) REFERENCES `customer` (`id_customer`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_komplain_pesanan` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `log_status_pesanan`
--
ALTER TABLE `log_status_pesanan`
  ADD CONSTRAINT `log_status_pesanan_diubah_oleh_foreign` FOREIGN KEY (`diubah_oleh`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE,
  ADD CONSTRAINT `log_status_pesanan_id_pesanan_foreign` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pemakaian_bahan_produksi`
--
ALTER TABLE `pemakaian_bahan_produksi`
  ADD CONSTRAINT `fk_pbp_bahan` FOREIGN KEY (`id_bahan`) REFERENCES `stok_bahan` (`id_bahan`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pbp_produksi` FOREIGN KEY (`id_produksi`) REFERENCES `produksi` (`id_produksi`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD CONSTRAINT `pembayaran_id_pesanan_foreign` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON UPDATE CASCADE;

--
-- Constraints for table `pengeluaran`
--
ALTER TABLE `pengeluaran`
  ADD CONSTRAINT `pengeluaran_dicatat_oleh_foreign` FOREIGN KEY (`dicatat_oleh`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;

--
-- Constraints for table `pesanan`
--
ALTER TABLE `pesanan`
  ADD CONSTRAINT `pesanan_id_customer_foreign` FOREIGN KEY (`id_customer`) REFERENCES `customer` (`id_customer`) ON UPDATE CASCADE;

--
-- Constraints for table `produksi`
--
ALTER TABLE `produksi`
  ADD CONSTRAINT `produksi_dikelola_oleh_foreign` FOREIGN KEY (`dikelola_oleh`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE,
  ADD CONSTRAINT `produksi_id_pesanan_foreign` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON UPDATE CASCADE;

--
-- Constraints for table `resep`
--
ALTER TABLE `resep`
  ADD CONSTRAINT `resep_id_produk_foreign` FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `riwayat_stok`
--
ALTER TABLE `riwayat_stok`
  ADD CONSTRAINT `fk_rs_bahan` FOREIGN KEY (`id_bahan`) REFERENCES `stok_bahan` (`id_bahan`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rs_pengeluaran` FOREIGN KEY (`id_pengeluaran`) REFERENCES `pengeluaran` (`id_pengeluaran`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rs_pengguna` FOREIGN KEY (`dicatat_oleh`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
