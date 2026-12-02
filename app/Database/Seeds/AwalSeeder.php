<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

/**
 * Data awal untuk pengujian (hanya untuk lingkungan pengembangan).
 * Akun uji mengikuti skenario pengujian: 1 Owner, 2 Anak Owner (izin nonaktif & aktif), 2 Customer.
 *
 *   owner@misspastry.test    / Owner123!
 *   anak1@misspastry.test    / Anak1234!  (izin keuangan & resep NONAKTIF)
 *   anak2@misspastry.test    / Anak1234!  (izin keuangan & resep AKTIF)
 *   cust1@misspastry.test    / Cust1234!
 *   cust2@misspastry.test    / Cust1234!
 */
class AwalSeeder extends Seeder
{
    public function run()
    {
        $now = date('Y-m-d H:i:s');
        $akun = [
            ['Owner Miss Pastry', 'owner@misspastry.test', 'Owner123!', 'OWNER', 1, 1],
            ['Anak Owner 1', 'anak1@misspastry.test', 'Anak1234!', 'ANAK_OWNER', 0, 0],
            ['Anak Owner 2', 'anak2@misspastry.test', 'Anak1234!', 'ANAK_OWNER', 1, 1],
            ['Customer Satu', 'cust1@misspastry.test', 'Cust1234!', 'CUSTOMER', 0, 0],
            ['Customer Dua', 'cust2@misspastry.test', 'Cust1234!', 'CUSTOMER', 0, 0],
        ];
        foreach ($akun as [$nama, $email, $pass, $role, $keu, $resep]) {
            if ($this->db->table('pengguna')->where('username_email', $email)->countAllResults() > 0) {
                continue; // aman dijalankan ulang
            }
            $this->db->table('pengguna')->insert([
                'nama' => $nama, 'username_email' => $email,
                'password_hash' => password_hash($pass, PASSWORD_DEFAULT),
                'role' => $role, 'izin_akses_keuangan' => $keu, 'izin_lihat_resep' => $resep,
                'is_active' => 1, 'created_at' => $now, 'updated_at' => $now,
            ]);
            if ($role === 'CUSTOMER') {
                $this->db->table('customer')->insert([
                    'id_pengguna' => $this->db->insertID(),
                    'no_telepon'  => '0812000000' . random_int(10, 99),
                    'alamat_kontak' => 'Medan',
                ]);
            }
        }

        if ($this->db->table('produk')->countAllResults() === 0) {
            $this->db->table('produk')->insertBatch([
                ['nama_kue' => 'Brownies Coklat', 'kategori' => 'Brownies', 'harga' => 45000, 'deskripsi' => 'Brownies coklat panggang', 'status_ketersediaan' => 'TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
                ['nama_kue' => 'Bolu Pandan', 'kategori' => 'Bolu', 'harga' => 38000, 'deskripsi' => 'Bolu pandan lembut', 'status_ketersediaan' => 'TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
                ['nama_kue' => 'Cheesecake Mini', 'kategori' => 'Cheesecake', 'harga' => 55000, 'deskripsi' => 'Cheesecake porsi kecil', 'status_ketersediaan' => 'TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
                ['nama_kue' => 'Kue Musiman (nonaktif)', 'kategori' => 'Lainnya', 'harga' => 60000, 'deskripsi' => 'Untuk uji produk nonaktif', 'status_ketersediaan' => 'TIDAK_TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
            ]);
        }

        if ($this->db->table('stok_bahan')->countAllResults() === 0) {
            $this->db->table('stok_bahan')->insertBatch([
                ['nama_bahan' => 'Tepung terigu', 'jumlah_stok' => 10, 'satuan' => 'kg'],
                ['nama_bahan' => 'Coklat batang', 'jumlah_stok' => 5, 'satuan' => 'kg'],
            ]);
        }

        if ($this->db->table('resep')->countAllResults() === 0) {
            $idProduk = $this->db->table('produk')->where('nama_kue', 'Brownies Coklat')->get()->getRow('id_produk');
            $this->db->table('resep')->insert(['id_produk' => $idProduk, 'nama_resep' => 'Resep Brownies Coklat', 'langkah_pembuatan' => 'Lelehkan coklat, campur adonan, panggang.']);
            $idResep = $this->db->insertID();
            $bahan = $this->db->table('stok_bahan')->get()->getResultArray();
            foreach ($bahan as $b) {
                $this->db->table('detail_resep')->insert(['id_resep' => $idResep, 'id_bahan' => $b['id_bahan'], 'takaran' => 0.5, 'satuan_takaran' => $b['satuan']]);
            }
        }
    }
}
