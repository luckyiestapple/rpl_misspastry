<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 *
 * Seluruh endpoint berada di bawah /api. Filter 'auth' dan 'role' didaftarkan
 * pada app/Config/Filters.php (lihat README langkah 4).
 */
$routes->get('/', static fn () => service('response')->setJSON(['app' => 'Miss Pastry API', 'status' => 'ok']));

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function (RouteCollection $routes) {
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

        // Khusus Owner
        $routes->group('', ['filter' => 'role:OWNER'], static function (RouteCollection $routes) {
            $routes->post('produk', 'ProdukController::create');             // SD-04 Tambah
            $routes->put('produk/(:num)', 'ProdukController::update/$1');    // SD-04 Ubah
            $routes->delete('produk/(:num)', 'ProdukController::nonaktifkan/$1'); // SD-04 Nonaktifkan

            $routes->get('pengguna/anak-owner', 'PenggunaController::daftarAnakOwner');
            $routes->put('pengguna/(:num)/izin', 'PenggunaController::aturIzin/$1'); // Use case Hak Akses Anak Owner
        });
    });
});
