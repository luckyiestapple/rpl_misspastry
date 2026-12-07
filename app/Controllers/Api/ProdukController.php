<?php

namespace App\Controllers\Api;

use App\Libraries\CatalogService;
use App\Models\ProdukModel;

class ProdukController extends BaseApiController
{
    private const RULES = [
        'nama_kue'            => 'required|max_length[100]',
        'kategori'            => 'required|max_length[50]',
        'harga'               => 'required|decimal|greater_than[0]',
        'foto_url'            => 'permit_empty|max_length[255]',
        'deskripsi'           => 'permit_empty',
        'status_ketersediaan' => 'permit_empty|in_list[TERSEDIA,TIDAK_TERSEDIA]',
    ];

    /** SD-03 katalog (semua role) & daftar produk SD-04 (Owner melihat semua status). */
    public function index()
    {
        CatalogService::ensureDefaultCatalog(db_connect());
        $model = new ProdukModel();
        if ($this->pengguna()['role'] !== 'OWNER') {
            $model->where('status_ketersediaan', 'TERSEDIA');
        }
        return $this->ok($model->orderBy('id_produk', 'ASC')->findAll());
    }

    /** SD-03 detail produk. Produk nonaktif tidak terlihat oleh selain Owner. */
    public function show($id = null)
    {
        $produk = (new ProdukModel())->find($id);
        if (! $produk || ($produk['status_ketersediaan'] !== 'TERSEDIA' && $this->pengguna()['role'] !== 'OWNER')) {
            return $this->gagal('Produk tidak ditemukan.', 404);
        }
        return $this->ok($produk);
    }

    /** GET /api/produk/gambar/{namaFile} — menyajikan foto produk statis dengan header CORS */
    public function gambar($namaFile = null)
    {
        $aman = basename((string) $namaFile);
        if ($aman === '' || ! preg_match('/^[a-zA-Z0-9._-]+$/', $aman)) {
            return $this->response->setStatusCode(404);
        }

        $path = FCPATH . 'images' . DIRECTORY_SEPARATOR . 'produk' . DIRECTORY_SEPARATOR . $aman;
        if (! is_file($path)) {
            return $this->response->setStatusCode(404);
        }

        $mime = mime_content_type($path) ?: 'image/jpeg';
        return $this->response
            ->setHeader('Content-Type', $mime)
            ->setHeader('Cache-Control', 'public, max-age=86400')
            ->setBody((string) file_get_contents($path));
    }

    /** SD-04 tambah produk (Owner). */
    public function create()
    {
        $data = $this->input();
        if (! $this->validateData($data, self::RULES)) {
            return $this->gagal('Data produk tidak valid.', 422, $this->validator->getErrors());
        }
        $id = (new ProdukModel())->insert($this->ambil($data) + ['status_ketersediaan' => 'TERSEDIA']);
        return $this->ok((new ProdukModel())->find($id), 'Produk tersimpan', 201);
    }

    /** SD-04 ubah informasi produk (Owner). */
    public function update($id = null)
    {
        $model = new ProdukModel();
        if (! $model->find($id)) {
            return $this->gagal('Produk tidak ditemukan.', 404);
        }
        $data = $this->input();
        if (! $this->validateData($data, self::RULES)) {
            return $this->gagal('Data produk tidak valid.', 422, $this->validator->getErrors());
        }
        $model->update($id, $this->ambil($data));
        return $this->ok($model->find($id), 'Produk diperbarui');
    }

    /** SD-04 hapus = nonaktifkan: produk hilang dari katalog, datanya tetap ada (FR-09). */
    public function nonaktifkan($id = null)
    {
        $model = new ProdukModel();
        if (! $model->find($id)) {
            return $this->gagal('Produk tidak ditemukan.', 404);
        }
        $model->update($id, ['status_ketersediaan' => 'TIDAK_TERSEDIA']);
        return $this->ok(null, 'Produk dinonaktifkan');
    }

    private function ambil(array $d): array
    {
        $boleh = ['nama_kue', 'kategori', 'harga', 'foto_url', 'deskripsi', 'status_ketersediaan'];
        return array_intersect_key($d, array_flip($boleh));
    }
}
