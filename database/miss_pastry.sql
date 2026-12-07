-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 02, 2026 at 05:59 PM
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
(1, 1, 1, 0.50, 'kg'),
(2, 1, 2, 0.50, 'kg');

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
(1, 'Brownies Coklat', 'Brownies', 45000.00, NULL, 'Brownies coklat panggang', 'TERSEDIA', '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(2, 'Bolu Pandan', 'Bolu', 38000.00, NULL, 'Bolu pandan lembut', 'TERSEDIA', '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(3, 'Cheesecake Mini', 'Cheesecake', 55000.00, NULL, 'Cheesecake porsi kecil', 'TERSEDIA', '2026-11-25 15:06:50', '2026-11-25 15:06:50'),
(4, 'Kue Musiman (nonaktif)', 'Lainnya', 60000.00, NULL, 'Untuk uji produk nonaktif', 'TIDAK_TERSEDIA', '2026-11-25 15:06:50', '2026-11-25 15:06:50');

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
(1, 1, 'Resep Brownies Coklat', 1.00, 'Pcs', 'Lelehkan coklat, campur adonan, panggang.');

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
(1, 'Tepung terigu', 10.00, 'kg'),
(2, 'Coklat batang', 5.00, 'kg');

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
  MODIFY `id_detail_resep` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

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
  MODIFY `id_produk` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `produksi`
--
ALTER TABLE `produksi`
  MODIFY `id_produksi` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `resep`
--
ALTER TABLE `resep`
  MODIFY `id_resep` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `riwayat_stok`
--
ALTER TABLE `riwayat_stok`
  MODIFY `id_riwayat_stok` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stok_bahan`
--
ALTER TABLE `stok_bahan`
  MODIFY `id_bahan` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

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
