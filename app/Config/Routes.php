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
        $routes->put('pesanan/(:num)/status', 'PesananController::ubahStatus/$1');
        $routes->post('pesanan/(:num)/bayar', 'PesananController::bayar/$1');

        // Stok Bahan Baku (Owner & Anak Owner)
        $routes->get('stok-bahan', 'StokBahanController::index');
        $routes->post('stok-bahan', 'StokBahanController::create');
        $routes->put('stok-bahan/(:num)', 'StokBahanController::update/$1');
        $routes->delete('stok-bahan/(:num)', 'StokBahanController::delete/$1');

        // Resep (Lihat: Owner & Anak Owner berizin; Kelola: Owner)
        $routes->get('resep', 'ResepController::index');
        $routes->get('resep/(:num)', 'ResepController::show/$1');

        // Produksi H-1 (Owner & Anak Owner)
        $routes->get('produksi', 'ProduksiController::index');
        $routes->post('produksi', 'ProduksiController::create');
        $routes->put('produksi/(:num)', 'ProduksiController::update/$1');

        // Keuangan / Pengeluaran (Owner & Anak Owner berizin)
        $routes->get('pengeluaran', 'PengeluaranController::index');
        $routes->post('pengeluaran', 'PengeluaranController::create');
        $routes->put('pengeluaran/(:num)', 'PengeluaranController::update/$1');
        $routes->delete('pengeluaran/(:num)', 'PengeluaranController::delete/$1');

        // Khusus Owner
        $routes->group('', ['filter' => 'role:OWNER'], static function (RouteCollection $routes) {
            $routes->post('produk', 'ProdukController::create');                  // SD-04 Tambah
            $routes->put('produk/(:num)', 'ProdukController::update/$1');         // SD-04 Ubah
            $routes->delete('produk/(:num)', 'ProdukController::nonaktifkan/$1'); // SD-04 Nonaktifkan

            $routes->post('resep', 'ResepController::create');
            $routes->put('resep/(:num)', 'ResepController::update/$1');
            $routes->delete('resep/(:num)', 'ResepController::delete/$1');

            $routes->get('pengguna/anak-owner', 'PenggunaController::daftarAnakOwner');
            $routes->put('pengguna/(:num)/izin', 'PenggunaController::aturIzin/$1');
        });
    });
});