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
                ['nama_kue' => 'Donat Klasik', 'kategori' => 'Donat', 'harga' => 25000, 'deskripsi' => 'Donat empuk tabur gula halus / glaze coklat (isi 6)', 'status_ketersediaan' => 'TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
                ['nama_kue' => 'Kue Musiman (nonaktif)', 'kategori' => 'Lainnya', 'harga' => 60000, 'deskripsi' => 'Untuk uji produk nonaktif', 'status_ketersediaan' => 'TIDAK_TERSEDIA', 'created_at' => $now, 'updated_at' => $now],
            ]);
        }

        if ($this->db->table('stok_bahan')->countAllResults() === 0) {
            $this->db->table('stok_bahan')->insertBatch([
                ['nama_bahan' => 'Tepung terigu', 'jumlah_stok' => 10, 'satuan' => 'kg'],
                ['nama_bahan' => 'Coklat batang', 'jumlah_stok' => 5, 'satuan' => 'kg'],
                ['nama_bahan' => 'Gula pasir', 'jumlah_stok' => 8, 'satuan' => 'kg'],
                ['nama_bahan' => 'Mentega', 'jumlah_stok' => 4, 'satuan' => 'kg'],
                ['nama_bahan' => 'Telur ayam', 'jumlah_stok' => 60, 'satuan' => 'butir'],
                ['nama_bahan' => 'Susu cair', 'jumlah_stok' => 6, 'satuan' => 'liter'],
                ['nama_bahan' => 'Keju cheddar', 'jumlah_stok' => 3, 'satuan' => 'kg'],
                ['nama_bahan' => 'Pasta pandan', 'jumlah_stok' => 1, 'satuan' => 'liter'],
                ['nama_bahan' => 'Ragi instan', 'jumlah_stok' => 500, 'satuan' => 'gram'],
            ]);
        }

        if ($this->db->table('resep')->countAllResults() === 0) {
            $bahanMap = [];
            foreach ($this->db->table('stok_bahan')->get()->getResultArray() as $b) {
                $bahanMap[$b['nama_bahan']] = $b;
            }

            $seedResep = [
                [
                    'produk'  => 'Brownies Coklat',
                    'nama'    => 'Resep Brownies Coklat',
                    'langkah' => 'Lelehkan coklat dan mentega, kocok telur & gula, campur tepung lalu panggang.',
                    'detail'  => [
                        ['Tepung terigu', 0.5, 'kg'],
                        ['Coklat batang', 0.5, 'kg'],
                        ['Gula pasir', 0.25, 'kg'],
                        ['Mentega', 0.2, 'kg'],
                        ['Telur ayam', 4, 'butir'],
                    ],
                ],
                [
                    'produk'  => 'Bolu Pandan',
                    'nama'    => 'Resep Bolu Pandan',
                    'langkah' => 'Kocok telur dan gula hingga mengembang, masukkan tepung, susu, mentega cair, dan pasta pandan.',
                    'detail'  => [
                        ['Tepung terigu', 0.4, 'kg'],
                        ['Gula pasir', 0.25, 'kg'],
                        ['Telur ayam', 5, 'butir'],
                        ['Mentega', 0.15, 'kg'],
                        ['Susu cair', 0.2, 'liter'],
                        ['Pasta pandan', 0.02, 'liter'],
                    ],
                ],
                [
                    'produk'  => 'Cheesecake Mini',
                    'nama'    => 'Resep Cheesecake Mini',
                    'langkah' => 'Campur keju parut, susu cair, mentega, telur, dan tepung, panggang dengan teknik au bain-marie.',
                    'detail'  => [
                        ['Keju cheddar', 0.3, 'kg'],
                        ['Susu cair', 0.25, 'liter'],
                        ['Tepung terigu', 0.15, 'kg'],
                        ['Mentega', 0.1, 'kg'],
                        ['Telur ayam', 3, 'butir'],
                    ],
                ],
                [
                    'produk'  => 'Donat Klasik',
                    'nama'    => 'Resep Donat Klasik',
                    'langkah' => 'Uleni tepung, ragi, gula, telur, susu cair, dan mentega hingga kalis, proofing lalu goreng.',
                    'detail'  => [
                        ['Tepung terigu', 0.5, 'kg'],
                        ['Gula pasir', 0.1, 'kg'],
                        ['Ragi instan', 11, 'gram'],
                        ['Telur ayam', 2, 'butir'],
                        ['Susu cair', 0.25, 'liter'],
                        ['Mentega', 0.08, 'kg'],
                    ],
                ],
            ];

            foreach ($seedResep as $r) {
                $idProduk = $this->db->table('produk')->where('nama_kue', $r['produk'])->get()->getRow('id_produk');
                if (! $idProduk) {
                    continue;
                }
                $this->db->table('resep')->insert([
                    'id_produk'         => $idProduk,
                    'nama_resep'        => $r['nama'],
                    'langkah_pembuatan' => $r['langkah'],
                ]);
                $idResep = $this->db->insertID();
                foreach ($r['detail'] as [$namaBahan, $takaran, $satuan]) {
                    if (! isset($bahanMap[$namaBahan])) {
                        continue;
                    }
                    $this->db->table('detail_resep')->insert([
                        'id_resep'       => $idResep,
                        'id_bahan'       => $bahanMap[$namaBahan]['id_bahan'],
                        'takaran'        => $takaran,
                        'satuan_takaran' => $satuan,
                    ]);
                }
            }
        }
    }
}
