<?php

namespace App\Controllers\Api;

use App\Models\PenggunaModel;

/** Use case: Mengelola Hak Akses Anak Owner (hanya Owner). */
class PenggunaController extends BaseApiController
{
    public function daftarAnakOwner()
    {
        $daftar = (new PenggunaModel())
            ->select('id_pengguna, nama, username_email, izin_akses_keuangan, izin_lihat_resep, is_active')
            ->where('role', 'ANAK_OWNER')
            ->findAll();
        return $this->ok($daftar);
    }

    public function aturIzin($id = null)
    {
        $model = new PenggunaModel();
        $target = $model->find($id);
        if (! $target || $target['role'] !== 'ANAK_OWNER') {
            return $this->gagal('Anak Owner tidak ditemukan.', 404);
        }

        $data = $this->input();
        $ubah = [];
        foreach (['izin_akses_keuangan', 'izin_lihat_resep'] as $kolom) {
            if (array_key_exists($kolom, $data)) {
                $ubah[$kolom] = filter_var($data[$kolom], FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
            }
        }
        if ($ubah === []) {
            return $this->gagal('Tidak ada izin yang diubah.', 422);
        }
        $model->update($id, $ubah);
        return $this->ok($ubah, 'Izin Anak Owner diperbarui. Berlaku pada akses berikutnya.');
    }
}
