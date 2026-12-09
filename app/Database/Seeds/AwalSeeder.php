<?php

namespace App\Database\Seeds;

use App\Libraries\CatalogService;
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
            $this->db->table('produk')->insertBatch(CatalogService::defaultCatalogProducts($now));
        }

        $daftarBahan = [
            ['Tepung terigu protein sedang', 10000, 'gram'],
            ['Tepung terigu protein rendah', 10000, 'gram'],
            ['Tepung maizena', 5000, 'gram'],
            ['Tepung tapioka / kanji', 5000, 'gram'],
            ['Tepung beras', 5000, 'gram'],
            ['Tepung panir / roti', 5000, 'gram'],
            ['Air', 50000, 'gram'],
            ['Susu cair UHT', 10000, 'gram'],
            ['Susu bubuk', 3000, 'gram'],
            ['Santan kental', 10000, 'gram'],
            ['Margarin / butter', 10000, 'gram'],
            ['Minyak goreng', 10000, 'gram'],
            ['Whipping cream cair / minyak sayur', 3000, 'gram'],
            ['Telur utuh', 10000, 'gram'],
            ['Kuning telur', 5000, 'gram'],
            ['Putih telur / larutan pencelup', 5000, 'gram'],
            ['Gula pasir', 15000, 'gram'],
            ['Gula halus', 5000, 'gram'],
            ['Garam', 5000, 'gram'],
            ['Emulsifier (SP)', 1000, 'gram'],
            ['Pasta vanila', 1000, 'gram'],
            ['Pasta mocca', 1000, 'gram'],
            ['Pasta pandan / pewarna makanan', 1000, 'gram'],
            ['Dark cooking chocolate (DCC)', 5000, 'gram'],
            ['White cooking chocolate (WCC)', 3000, 'gram'],
            ['Cokelat bubuk', 3000, 'gram'],
            ['Buttercream mocca', 5000, 'gram'],
            ['Buttercream putih / WCC leleh', 3000, 'gram'],
            ['Dark chocolate serut / choco chips', 3000, 'gram'],
            ['Ceri merah tangkai', 2000, 'gram'],
            ['Bubuk agar-agar plain', 1000, 'gram'],
            ['Biskuit Oreo', 5000, 'gram'],
            ['Daging ayam rebus cincang/suwir', 5000, 'gram'],
            ['Daging ayam cincang', 5000, 'gram'],
            ['Dada ayam rebus suwir', 5000, 'gram'],
            ['Wortel', 5000, 'gram'],
            ['Kentang', 5000, 'gram'],
            ['Bawang bombay', 3000, 'gram'],
            ['Bawang putih', 3000, 'gram'],
            ['Bawang merah', 3000, 'gram'],
            ['Daun bawang', 2000, 'gram'],
            ['Daun pandan', 1000, 'gram'],
            ['Daun pisang bersih', 3000, 'gram'],
            ['Kulit samosa / lumpia kuning', 5000, 'gram'],
            ['Beras ketan putih', 10000, 'gram'],
            ['Stroberi segar', 3000, 'gram'],
            ['Kiwi segar', 3000, 'gram'],
            ['Anggur merah/hijau', 3000, 'gram'],
            ['Nanas matang parut', 10000, 'gram'],
            ['Kayu manis batang', 500, 'gram'],
            ['Cengkeh', 500, 'gram'],
            ['Bubuk kunyit / pewarna kuning', 500, 'gram'],
            ['Bubuk kari', 1000, 'gram'],
            ['Kemiri sangrai', 1000, 'gram'],
            ['Ketumbar bubuk', 500, 'gram'],
            ['Bumbu ragout (garam, lada, kaldu bubuk)', 2000, 'gram'],
            ['Bumbu samosa (garam, gula, merica, kaldu bubuk)', 2000, 'gram'],
            ['Bumbu aromatik (serai, daun salam, daun jeruk)', 2000, 'gram'],
            ['Bumbu lemper (garam & kaldu bubuk)', 2000, 'gram'],
        ];

        foreach ($daftarBahan as [$namaBahan, $stokAwal, $satuan]) {
            if ($this->db->table('stok_bahan')->where('nama_bahan', $namaBahan)->countAllResults() === 0) {
                $this->db->table('stok_bahan')->insert([
                    'nama_bahan'  => $namaBahan,
                    'jumlah_stok' => $stokAwal,
                    'satuan'      => $satuan,
                ]);
            }
        }

        $bahanMap = [];
        foreach ($this->db->table('stok_bahan')->get()->getResultArray() as $b) {
            $bahanMap[$b['nama_bahan']] = $b;
        }

        $seedResep = [
            [
                'produk'       => 'Eclair (Topping Cokelat Bergaris)',
                'nama'         => 'Resep Eclair (Topping Cokelat Bergaris)',
                'hasil_jadi'   => 20,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Buat adonan choux, panggang hingga mengembang, isi vla vanila, lalu celup DCC dan beri motif garis WCC.',
                'detail'       => [
                    ['Tepung terigu protein sedang', 150, 'gram'],
                    ['Air', 250, 'gram'],
                    ['Margarin / butter', 125, 'gram'],
                    ['Telur utuh', 200, 'gram'],
                    ['Gula pasir', 105, 'gram'],
                    ['Garam', 2, 'gram'],
                    ['Susu cair UHT', 500, 'gram'],
                    ['Tepung maizena', 45, 'gram'],
                    ['Kuning telur', 40, 'gram'],
                    ['Pasta vanila', 3, 'gram'],
                    ['Dark cooking chocolate (DCC)', 150, 'gram'],
                    ['White cooking chocolate (WCC)', 40, 'gram'],
                    ['Whipping cream cair / minyak sayur', 30, 'gram'],
                ],
            ],
            [
                'produk'       => 'Risoles (Ragout Ayam Sayur)',
                'nama'         => 'Resep Risoles (Ragout Ayam Sayur)',
                'hasil_jadi'   => 25,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Buat kulit dadar, isi ragout ayam sayur, celupkan ke pelapis, balur tepung panir, lalu goreng hingga keemasan.',
                'detail'       => [
                    ['Tepung terigu protein sedang', 290, 'gram'],
                    ['Susu cair UHT', 900, 'gram'],
                    ['Telur utuh', 50, 'gram'],
                    ['Tepung tapioka / kanji', 25, 'gram'],
                    ['Minyak goreng', 220, 'gram'],
                    ['Garam', 4, 'gram'],
                    ['Daging ayam rebus cincang/suwir', 250, 'gram'],
                    ['Wortel', 150, 'gram'],
                    ['Kentang', 150, 'gram'],
                    ['Bawang bombay', 50, 'gram'],
                    ['Margarin / butter', 25, 'gram'],
                    ['Bawang putih', 15, 'gram'],
                    ['Gula pasir', 15, 'gram'],
                    ['Bumbu ragout (garam, lada, kaldu bubuk)', 10, 'gram'],
                    ['Tepung panir / roti', 250, 'gram'],
                    ['Putih telur / larutan pencelup', 100, 'gram'],
                ],
            ],
            [
                'produk'       => 'Mini Roll Cake Mocca',
                'nama'         => 'Resep Mini Roll Cake Mocca',
                'hasil_jadi'   => 24,
                'satuan_hasil' => 'potong',
                'langkah'      => 'Kocok telur, gula, dan SP hingga mengembang, campur bahan kering dan butter leleh, panggang di 2 loyang 24x24 cm, oles buttercream mocca, gulung, dan beri garis krim putih.',
                'detail'       => [
                    ['Telur utuh', 300, 'gram'],
                    ['Kuning telur', 60, 'gram'],
                    ['Gula pasir', 140, 'gram'],
                    ['Margarin / butter', 130, 'gram'],
                    ['Tepung terigu protein rendah', 110, 'gram'],
                    ['Tepung maizena', 15, 'gram'],
                    ['Susu bubuk', 15, 'gram'],
                    ['Emulsifier (SP)', 10, 'gram'],
                    ['Pasta mocca', 8, 'gram'],
                    ['Buttercream mocca', 150, 'gram'],
                    ['Buttercream putih / WCC leleh', 80, 'gram'],
                ],
            ],
            [
                'produk'       => 'Mini Tart Mocca',
                'nama'         => 'Resep Mini Tart Mocca',
                'hasil_jadi'   => 20,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Buat base cake mocca, cetak bulat 6-7 cm, cover seluruh permukaan dengan buttercream mocca, hias choco chips dan belahan ceri merah.',
                'detail'       => [
                    ['Telur utuh', 250, 'gram'],
                    ['Gula pasir', 150, 'gram'],
                    ['Tepung terigu protein rendah', 140, 'gram'],
                    ['Margarin / butter', 120, 'gram'],
                    ['Tepung maizena', 20, 'gram'],
                    ['Cokelat bubuk', 10, 'gram'],
                    ['Emulsifier (SP)', 8, 'gram'],
                    ['Pasta mocca', 8, 'gram'],
                    ['Buttercream mocca', 350, 'gram'],
                    ['Dark chocolate serut / choco chips', 60, 'gram'],
                    ['Ceri merah tangkai', 50, 'gram'],
                ],
            ],
            [
                'produk'       => 'Pie Buah (Stroberi, Kiwi, Anggur)',
                'nama'         => 'Resep Pie Buah (Stroberi, Kiwi, Anggur)',
                'hasil_jadi'   => 25,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Cetak dan panggang kulit pie diameter 6 cm, isi vla vanila, tata irisan stroberi, kiwi, anggur, lalu siram glaze bening.',
                'detail'       => [
                    ['Tepung terigu protein rendah', 300, 'gram'],
                    ['Margarin / butter', 200, 'gram'],
                    ['Gula halus', 50, 'gram'],
                    ['Kuning telur', 60, 'gram'],
                    ['Air', 165, 'gram'],
                    ['Susu cair UHT', 500, 'gram'],
                    ['Gula pasir', 105, 'gram'],
                    ['Tepung maizena', 45, 'gram'],
                    ['Pasta vanila', 3, 'gram'],
                    ['Stroberi segar', 150, 'gram'],
                    ['Kiwi segar', 120, 'gram'],
                    ['Anggur merah/hijau', 120, 'gram'],
                    ['Bubuk agar-agar plain', 4, 'gram'],
                ],
            ],
            [
                'produk'       => 'Pie Nenas',
                'nama'         => 'Resep Pie Nenas',
                'hasil_jadi'   => 25,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Masak selai nanas hingga kesat, cetak kulit pie, isi selai, tutup dengan kisi adonan, oles kuning telur + susu cair, lalu panggang.',
                'detail'       => [
                    ['Tepung terigu protein rendah', 350, 'gram'],
                    ['Margarin / butter', 200, 'gram'],
                    ['Gula halus', 60, 'gram'],
                    ['Kuning telur', 40, 'gram'],
                    ['Susu bubuk', 15, 'gram'],
                    ['Air', 15, 'gram'],
                    ['Nanas matang parut', 600, 'gram'],
                    ['Gula pasir', 150, 'gram'],
                    ['Kayu manis batang', 3, 'gram'],
                    ['Cengkeh', 1, 'gram'],
                    ['Garam', 1, 'gram'],
                    ['Susu cair UHT', 5, 'gram'],
                ],
            ],
            [
                'produk'       => 'Lapis Kanji',
                'nama'         => 'Resep Lapis Kanji',
                'hasil_jadi'   => 24,
                'satuan_hasil' => 'potong',
                'langkah'      => 'Campur santan, tepung tapioka, tepung beras, gula, dan garam. Bagi adonan (putih & pandan), kukus berlapis di loyang 20x20 cm.',
                'detail'       => [
                    ['Santan kental', 1000, 'gram'],
                    ['Tepung tapioka / kanji', 300, 'gram'],
                    ['Gula pasir', 300, 'gram'],
                    ['Tepung beras', 150, 'gram'],
                    ['Minyak goreng', 10, 'gram'],
                    ['Garam', 5, 'gram'],
                    ['Daun pandan', 5, 'gram'],
                    ['Pasta pandan / pewarna makanan', 5, 'gram'],
                ],
            ],
            [
                'produk'       => 'Chic Samosa (Segitiga Kuning)',
                'nama'         => 'Resep Chic Samosa (Segitiga Kuning)',
                'hasil_jadi'   => 30,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Tumis isian ayam kari dan kentang, lipat segitiga menggunakan kulit samosa kuning, rekatkan dengan larutan terigu, lalu goreng.',
                'detail'       => [
                    ['Kulit samosa / lumpia kuning', 300, 'gram'],
                    ['Bubuk kunyit / pewarna kuning', 3, 'gram'],
                    ['Tepung terigu protein sedang', 20, 'gram'],
                    ['Air', 30, 'gram'],
                    ['Daging ayam cincang', 300, 'gram'],
                    ['Kentang', 150, 'gram'],
                    ['Bawang bombay', 80, 'gram'],
                    ['Daun bawang', 20, 'gram'],
                    ['Bawang putih', 15, 'gram'],
                    ['Bumbu samosa (garam, gula, merica, kaldu bubuk)', 12, 'gram'],
                    ['Bubuk kari', 10, 'gram'],
                    ['Minyak goreng', 200, 'gram'],
                ],
            ],
            [
                'produk'       => 'Lemper (Lemper Ayam)',
                'nama'         => 'Resep Lemper (Lemper Ayam)',
                'hasil_jadi'   => 25,
                'satuan_hasil' => 'pcs',
                'langkah'      => 'Kukus beras ketan dengan santan, garam, dan pandan. Masak ayam suwir berbumbu santan, bentuk dan isi ketan, lalu bungkus daun pisang.',
                'detail'       => [
                    ['Beras ketan putih', 500, 'gram'],
                    ['Santan kental', 500, 'gram'],
                    ['Garam', 6, 'gram'],
                    ['Daun pandan', 5, 'gram'],
                    ['Dada ayam rebus suwir', 300, 'gram'],
                    ['Bawang merah', 30, 'gram'],
                    ['Minyak goreng', 20, 'gram'],
                    ['Bawang putih', 15, 'gram'],
                    ['Gula pasir', 15, 'gram'],
                    ['Kemiri sangrai', 10, 'gram'],
                    ['Bumbu aromatik (serai, daun salam, daun jeruk)', 10, 'gram'],
                    ['Bumbu lemper (garam & kaldu bubuk)', 8, 'gram'],
                    ['Ketumbar bubuk', 3, 'gram'],
                    ['Daun pisang bersih', 150, 'gram'],
                ],
            ],
            [
                'produk'       => 'Pudding Oreo',
                'nama'         => 'Resep Pudding Oreo',
                'hasil_jadi'   => 20,
                'satuan_hasil' => 'cup',
                'langkah'      => 'Masak susu UHT, gula, agar-agar, maizena, dan cokelat hingga mendidih. Tuang ke cup bersama remahan Oreo dan beri topping Oreo.',
                'detail'       => [
                    ['Susu cair UHT', 1200, 'gram'],
                    ['Gula pasir', 160, 'gram'],
                    ['Cokelat bubuk', 35, 'gram'],
                    ['Tepung maizena', 20, 'gram'],
                    ['Bubuk agar-agar plain', 14, 'gram'],
                    ['Garam', 1, 'gram'],
                    ['Biskuit Oreo', 270, 'gram'],
                ],
            ],
        ];

        $hasHasilJadi = $this->db->fieldExists('hasil_jadi', 'resep');
        $hasSatuanHasil = $this->db->fieldExists('satuan_hasil', 'resep');

        foreach ($seedResep as $r) {
            if ($this->db->table('resep')->where('nama_resep', $r['nama'])->countAllResults() > 0) {
                continue;
            }
            $idProduk = $this->db->table('produk')->where('nama_kue', $r['produk'])->get()->getRow('id_produk');
            $resepRow = [
                'id_produk'         => $idProduk ?: null,
                'nama_resep'        => $r['nama'],
                'langkah_pembuatan' => $r['langkah'],
            ];
            if ($hasHasilJadi) {
                $resepRow['hasil_jadi'] = $r['hasil_jadi'];
            }
            if ($hasSatuanHasil) {
                $resepRow['satuan_hasil'] = $r['satuan_hasil'];
            }

            $this->db->table('resep')->insert($resepRow);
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
