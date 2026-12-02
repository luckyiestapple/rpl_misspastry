<?php

namespace App\Controllers\Api;

class StokBahanController extends BaseApiController
{
    private function bolehAkses(): bool
    {
        return in_array($this->pengguna()['role'], ['OWNER', 'ANAK_OWNER'], true);
    }

    /** GET /api/stok-bahan */
    public function index()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $data = db_connect()->table('stok_bahan')
            ->orderBy('nama_bahan', 'ASC')
            ->get()
            ->getResultArray();

        return $this->ok($data);
    }

    /** POST /api/stok-bahan */
    public function create()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $data = $this->input();
        $rules = [
            'nama_bahan'  => 'required|max_length[100]',
            'jumlah_stok' => 'required|decimal|greater_than_equal_to[0]',
            'satuan'      => 'required|max_length[20]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data stok bahan tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $db->table('stok_bahan')->insert([
            'nama_bahan'  => $data['nama_bahan'],
            'jumlah_stok' => $data['jumlah_stok'],
            'satuan'      => $data['satuan'],
        ]);

        $id = (int) $db->insertID();
        $baru = $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray();

        return $this->ok($baru, 'Stok bahan berhasil ditambahkan', 201);
    }

    /** PUT /api/stok-bahan/{id} */
    public function update($id = null)
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        if (! $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray()) {
            return $this->gagal('Bahan baku tidak ditemukan.', 404);
        }

        $data = $this->input();
        $rules = [
            'nama_bahan'  => 'required|max_length[100]',
            'jumlah_stok' => 'required|decimal|greater_than_equal_to[0]',
            'satuan'      => 'required|max_length[20]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data stok bahan tidak valid.', 422, $this->validator->getErrors());
        }

        $db->table('stok_bahan')->where('id_bahan', $id)->update([
            'nama_bahan'  => $data['nama_bahan'],
            'jumlah_stok' => $data['jumlah_stok'],
            'satuan'      => $data['satuan'],
        ]);

        $terbaru = $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray();
        return $this->ok($terbaru, 'Stok bahan berhasil diperbarui');
    }

    /** DELETE /api/stok-bahan/{id} */
    public function delete($id = null)
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        if (! $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray()) {
            return $this->gagal('Bahan baku tidak ditemukan.', 404);
        }

        $dipakai = $db->table('detail_resep')->where('id_bahan', $id)->countAllResults();
        if ($dipakai > 0) {
            return $this->gagal('Bahan baku tidak bisa dihapus karena masih digunakan pada resep.', 400);
        }

        $db->table('stok_bahan')->where('id_bahan', $id)->delete();
        return $this->ok(null, 'Bahan baku berhasil dihapus');
    }
}