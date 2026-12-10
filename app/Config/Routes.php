<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->get('/', static fn () => service('response')->setJSON(['app' => 'Miss Pastry API', 'status' => 'ok']));

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function (RouteCollection $routes) {
    // Preflight CORS untuk Flutter Web / browser
    $routes->options('(:any)', static fn () => service('response')->setStatusCode(204));

    // Publik
    $routes->get('health', 'HealthController::index');
    $routes->get('produk/gambar/(:segment)', 'ProdukController::gambar/$1');
    $routes->get('pesanan/bukti-pembayaran/(:segment)', 'PesananController::buktiPembayaran/$1');
    $routes->post('auth/register', 'AuthController::register');   // SD-02 Registrasi
    $routes->post('auth/login', 'AuthController::login');         // SD-01 Login

    // Wajib login (semua role)
    $routes->group('', ['filter' => 'auth'], static function (RouteCollection $routes) {
        $routes->post('auth/logout', 'AuthController::logout');   // SD-12 Logout
        $routes->get('auth/me', 'AuthController::me');

        $routes->get('produk', 'ProdukController::index');        // SD-03 Katalog
        $routes->get('produk/(:num)', 'ProdukController::show/$1'); // SD-03 Detail

        // Keranjang Belanja (Customer)
        $routes->get('keranjang', 'KeranjangController::index');
        $routes->post('keranjang', 'KeranjangController::tambah');
        $routes->put('keranjang/(:num)', 'KeranjangController::ubahJumlah/$1');
        $routes->delete('keranjang/(:num)', 'KeranjangController::hapusItem/$1');

        // Pesanan & Pembayaran
        $routes->get('pesanan', 'PesananController::index');
        $routes->get('pesanan/(:num)', 'PesananController::show/$1');
        $routes->post('pesanan/checkout', 'PesananController::checkout');
        $routes->post('pesanan/manual', 'PesananController::buatManual');
        $routes->put('pesanan/(:num)/status', 'PesananController::ubahStatus/$1');
        $routes->put('pesanan/(:num)/selesai-dibuat', 'PesananController::selesaiDibuat/$1');
        $routes->post('pesanan/konfirmasi-antrian', 'PesananController::konfirmasiAntrian');
        $routes->post('pesanan/(:num)/bayar', 'PesananController::bayar/$1');
        $routes->put('pesanan/(:num)/konfirmasi-lunas', 'PesananController::konfirmasiLunas/$1');
        $routes->put('pesanan/(:num)/info-driver', 'PesananController::simpanInfoDriver/$1');
        $routes->post('pesanan/(:num)/info-driver', 'PesananController::simpanInfoDriver/$1');
        $routes->post('pesanan/(:num)/kurir-dipesan', 'PesananController::kurirDipesan/$1');
        $routes->put('pesanan/(:num)/kirim', 'PesananController::kirim/$1');
        $routes->post('pesanan/(:num)/konfirmasi-terima', 'PesananController::konfirmasiTerima/$1');

        // Komplain (FR-60, FR-61, FR-69)
        $routes->get('komplain', 'KomplainController::index');
        $routes->post('komplain', 'KomplainController::create');
        $routes->put('komplain/(:num)', 'KomplainController::update/$1');

        // Stok Bahan Baku (Lihat: Owner & Anak Owner; Penyesuaian: Owner / Anak Owner berizin)
        $routes->get('stok-bahan', 'StokBahanController::index');
        $routes->get('bahan-baku', 'StokBahanController::index');
        $routes->get('stok-bahan/riwayat', 'StokBahanController::riwayat');
        $routes->post('stok-bahan/penyesuaian', 'StokBahanController::penyesuaian');

        // Resep (Lihat: Owner & Anak Owner berizin; Kelola: Owner)
        $routes->get('resep', 'ResepController::index');
        $routes->get('resep/(:num)', 'ResepController::show/$1');

        // Produksi H-1 (Owner & Anak Owner)
        $routes->get('produksi', 'ProduksiController::index');
        $routes->get('produksi/(:num)', 'ProduksiController::show/$1');
        $routes->post('produksi', 'ProduksiController::create');
        $routes->put('produksi/(:num)', 'ProduksiController::update/$1');
        $routes->post('produksi/gagal', 'ProduksiController::catatGagal');
        $routes->post('produksi/reset-harian', 'ProduksiController::resetHarian');

        // Keuangan / Pengeluaran (Lihat: Owner & Anak Owner berizin; Catat/Kelola: Khusus Owner)
        $routes->get('pengeluaran', 'PengeluaranController::index');

        // Khusus Owner
        $routes->group('', ['filter' => 'role:OWNER'], static function (RouteCollection $routes) {
            $routes->post('produk', 'ProdukController::create');                  // SD-04 Tambah
            $routes->put('produk/(:num)', 'ProdukController::update/$1');         // SD-04 Ubah
            $routes->delete('produk/(:num)', 'ProdukController::nonaktifkan/$1'); // SD-04 Nonaktifkan

            $routes->post('stok-bahan', 'StokBahanController::create');
            $routes->put('stok-bahan/(:num)', 'StokBahanController::update/$1');
            $routes->delete('stok-bahan/(:num)', 'StokBahanController::delete/$1');
            $routes->post('stok-bahan/pembelian', 'StokBahanController::pembelian');
            $routes->post('stok-bahan/opname', 'StokBahanController::opname');
            $routes->post('stok-bahan/opname/reset-mingguan', 'StokBahanController::resetMingguanOpname');

            $routes->post('pengeluaran', 'PengeluaranController::create');
            $routes->put('pengeluaran/(:num)', 'PengeluaranController::update/$1');
            $routes->delete('pengeluaran/(:num)', 'PengeluaranController::delete/$1');

            $routes->post('resep', 'ResepController::create');
            $routes->put('resep/(:num)', 'ResepController::update/$1');
            $routes->delete('resep/(:num)', 'ResepController::delete/$1');

            $routes->get('pengguna/anak-owner', 'PenggunaController::daftarAnakOwner');
            $routes->put('pengguna/(:num)/izin', 'PenggunaController::aturIzin/$1');
        });
    });
});