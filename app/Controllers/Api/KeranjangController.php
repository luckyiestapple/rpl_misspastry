<?php

namespace App\Controllers\Api;

use App\Libraries\CatalogService;

class KeranjangController extends BaseApiController
{
    private function ambilCustomer()
    {
        $db = db_connect();
        return $db->table('customer')
            ->where('id_pengguna', $this->pengguna()['id_pengguna'])
            ->get()
            ->getRowArray();
    }

    private function ambilAtauBuatKeranjang(int $idCustomer): int
    {
        $db = db_connect();
        $keranjang = $db->table('keranjang')->where('id_customer', $idCustomer)->get()->getRowArray();

        if (! $keranjang) {
            $db->table('keranjang')->insert([
                'id_customer' => $idCustomer,
                'updated_at'  => date('Y-m-d H:i:s'),
            ]);
            return (int) $db->insertID();
        }

        return (int) $keranjang['id_keranjang'];
    }

    public function index()
    {
        if ($this->pengguna()['role'] !== 'CUSTOMER') {
            return $this->gagal('Fitur keranjang hanya untuk Customer.', 403);
        }

        $customer = $this->ambilCustomer();
        if (! $customer) {
            return $this->gagal('Profil customer tidak ditemukan.', 404);
        }

        $idKeranjang = $this->ambilAtauBuatKeranjang((int) $customer['id_customer']);
        $db = db_connect();
        CatalogService::ensureCatatanItemColumns($db);

        $items = $db->table('detail_keranjang dk')
            ->select('dk.id_detail_keranjang, dk.id_produk, p.nama_kue, p.kategori, p.harga, p.foto_url, dk.jumlah, dk.subtotal, dk.catatan_item')
            ->join('produk p', 'p.id_produk = dk.id_produk')
            ->where('dk.id_keranjang', $idKeranjang)
            ->get()
            ->getResultArray();

        $totalHarga = array_sum(array_column($items, 'subtotal'));

        return $this->ok([
            'id_keranjang' => $idKeranjang,
            'items'        => $items,
            'total_harga'  => $totalHarga,
        ]);
    }

    public function tambah()
    {
        if ($this->pengguna()['role'] !== 'CUSTOMER') {
            return $this->gagal('Fitur keranjang hanya untuk Customer.', 403);
        }

        $data = $this->input();
        $rules = [
            'id_produk'    => 'required|is_natural_no_zero',
            'jumlah'       => 'required|is_natural_no_zero',
            'catatan_item' => 'permit_empty',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data keranjang tidak valid.', 422, $this->validator->getErrors());
        }

        $customer = $this->ambilCustomer();
        if (! $customer) {
            return $this->gagal('Profil customer tidak ditemukan.', 404);
        }

        $db = db_connect();
        CatalogService::ensureCatatanItemColumns($db);
        $produk = $db->table('produk')
            ->where('id_produk', $data['id_produk'])
            ->where('status_ketersediaan', 'TERSEDIA')
            ->get()
            ->getRowArray();

        if (! $produk) {
            return $this->gagal('Produk tidak ditemukan atau sedang tidak tersedia.', 404);
        }

        $catatanItem = trim((string) ($data['catatan_item'] ?? ''));
        $idKeranjang = $this->ambilAtauBuatKeranjang((int) $customer['id_customer']);

        $builder = $db->table('detail_keranjang')
            ->where('id_keranjang', $idKeranjang)
            ->where('id_produk', $produk['id_produk']);
        if ($catatanItem === '') {
            $builder->groupStart()
                ->where('catatan_item', null)
                ->orWhere('catatan_item', '')
            ->groupEnd();
        } else {
            $builder->where('catatan_item', $catatanItem);
        }
        $cekItem = $builder->get()->getRowArray();

        if ($cekItem) {
            $jumlahBaru = (int) $cekItem['jumlah'] + (int) $data['jumlah'];
            $subtotalBaru = $jumlahBaru * (float) $produk['harga'];

            $db->table('detail_keranjang')
                ->where('id_detail_keranjang', $cekItem['id_detail_keranjang'])
                ->update([
                    'jumlah'   => $jumlahBaru,
                    'subtotal' => $subtotalBaru,
                ]);
        } else {
            $jumlah = (int) $data['jumlah'];
            $subtotal = $jumlah * (float) $produk['harga'];

            $db->table('detail_keranjang')->insert([
                'id_keranjang' => $idKeranjang,
                'id_produk'    => $produk['id_produk'],
                'jumlah'       => $jumlah,
                'subtotal'     => $subtotal,
                'catatan_item' => $catatanItem !== '' ? $catatanItem : null,
            ]);
        }

        $db->table('keranjang')
            ->where('id_keranjang', $idKeranjang)
            ->update(['updated_at' => date('Y-m-d H:i:s')]);

        return $this->ok(null, 'Produk ditambahkan ke keranjang', 201);
    }

    public function ubahJumlah($idDetail = null)
    {
        if ($this->pengguna()['role'] !== 'CUSTOMER') {
            return $this->gagal('Fitur keranjang hanya untuk Customer.', 403);
        }

        $data = $this->input();
        if (! $this->validateData($data, ['jumlah' => 'required|is_natural_no_zero'])) {
            return $this->gagal('Jumlah harus lebih dari 0.', 422, $this->validator->getErrors());
        }

        $customer = $this->ambilCustomer();
        $db = db_connect();

        $item = $db->table('detail_keranjang dk')
            ->select('dk.*, p.harga, k.id_customer')
            ->join('keranjang k', 'k.id_keranjang = dk.id_keranjang')
            ->join('produk p', 'p.id_produk = dk.id_produk')
            ->where('dk.id_detail_keranjang', $idDetail)
            ->where('k.id_customer', $customer['id_customer'] ?? 0)
            ->get()
            ->getRowArray();

        if (! $item) {
            return $this->gagal('Item keranjang tidak ditemukan.', 404);
        }

        $jumlahBaru = (int) $data['jumlah'];
        $db->table('detail_keranjang')
            ->where('id_detail_keranjang', $idDetail)
            ->update([
                'jumlah'   => $jumlahBaru,
                'subtotal' => $jumlahBaru * (float) $item['harga'],
            ]);

        return $this->ok(null, 'Jumlah keranjang diperbarui');
    }

    public function hapusItem($idDetail = null)
    {
        if ($this->pengguna()['role'] !== 'CUSTOMER') {
            return $this->gagal('Fitur keranjang hanya untuk Customer.', 403);
        }

        $customer = $this->ambilCustomer();
        $db = db_connect();

        $item = $db->table('detail_keranjang dk')
            ->select('dk.id_detail_keranjang')
            ->join('keranjang k', 'k.id_keranjang = dk.id_keranjang')
            ->where('dk.id_detail_keranjang', $idDetail)
            ->where('k.id_customer', $customer['id_customer'] ?? 0)
            ->get()
            ->getRowArray();

        if (! $item) {
            return $this->gagal('Item keranjang tidak ditemukan.', 404);
        }

        $db->table('detail_keranjang')->where('id_detail_keranjang', $idDetail)->delete();

        return $this->ok(null, 'Item dihapus dari keranjang');
    }
}