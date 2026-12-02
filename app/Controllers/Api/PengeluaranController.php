<?php

namespace App\Controllers\Api;

class PengeluaranController extends BaseApiController
{
    private function bolehAksesKeuangan(): bool
    {
        $user = $this->pengguna();
        if ($user['role'] === 'OWNER') {
            return true;
        }
        return $user['role'] === 'ANAK_OWNER' && (int) ($user['izin_akses_keuangan'] ?? 0) === 1;
    }

    /** GET /api/pengeluaran */
    public function index()
    {
        if (! $this->bolehAksesKeuangan()) {
            return $this->gagal('Anda tidak memiliki izin akses keuangan.', 403);
        }

        $db = db_connect();
        $list = $db->table('pengeluaran pg')
            ->select('pg.*, u.nama AS dicatat_oleh_nama')
            ->join('pengguna u', 'u.id_pengguna = pg.dicatat_oleh')
            ->orderBy('pg.tanggal_pengeluaran', 'DESC')
            ->get()
            ->getResultArray();

        $totalPengeluaran = array_sum(array_column($list, 'nominal'));

        // Hitung juga total pemasukan dari pembayaran LUNAS untuk ringkasan keuangan
        $pemasukan = $db->table('pembayaran')
            ->selectSum('nominal')
            ->where('status_pembayaran', 'LUNAS')
            ->get()
            ->getRowArray();

        $totalPemasukan = (float) ($pemasukan['nominal'] ?? 0);

        return $this->ok([
            'ringkasan' => [
                'total_pemasukan'   => $totalPemasukan,
                'total_pengeluaran' => $totalPengeluaran,
                'laba_bersih'       => $totalPemasukan - $totalPengeluaran,
            ],
            'items' => $list,
        ]);
    }

    /** POST /api/pengeluaran */
    public function create()
    {
        if (! $this->bolehAksesKeuangan()) {
            return $this->gagal('Anda tidak memiliki izin akses keuangan.', 403);
        }

        $data = $this->input();
        $rules = [
            'tanggal_pengeluaran' => 'required|valid_date[Y-m-d]',
            'kategori'            => 'required|max_length[50]',
            'keterangan'          => 'permit_empty|max_length[255]',
            'nominal'             => 'required|decimal|greater_than[0]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data pengeluaran tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $db->table('pengeluaran')->insert([
            'dicatat_oleh'        => $this->pengguna()['id_pengguna'],
            'tanggal_pengeluaran' => $data['tanggal_pengeluaran'],
            'kategori'            => $data['kategori'],
            'keterangan'          => $data['keterangan'] ?? null,
            'nominal'             => $data['nominal'],
        ]);

        $id = (int) $db->insertID();
        $baru = $db->table('pengeluaran')->where('id_pengeluaran', $id)->get()->getRowArray();

        return $this->ok($baru, 'Pengeluaran berhasil dicatat', 201);
    }

    /** PUT /api/pengeluaran/{id} */
    public function update($id = null)
    {
        if (! $this->bolehAksesKeuangan()) {
            return $this->gagal('Anda tidak memiliki izin akses keuangan.', 403);
        }

        $db = db_connect();
        if (! $db->table('pengeluaran')->where('id_pengeluaran', $id)->get()->getRowArray()) {
            return $this->gagal('Data pengeluaran tidak ditemukan.', 404);
        }

        $data = $this->input();
        $rules = [
            'tanggal_pengeluaran' => 'required|valid_date[Y-m-d]',
            'kategori'            => 'required|max_length[50]',
            'keterangan'          => 'permit_empty|max_length[255]',
            'nominal'             => 'required|decimal|greater_than[0]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data pengeluaran tidak valid.', 422, $this->validator->getErrors());
        }

        $db->table('pengeluaran')->where('id_pengeluaran', $id)->update([
            'tanggal_pengeluaran' => $data['tanggal_pengeluaran'],
            'kategori'            => $data['kategori'],
            'keterangan'          => $data['keterangan'] ?? null,
            'nominal'             => $data['nominal'],
        ]);

        return $this->ok(null, 'Data pengeluaran berhasil diperbarui');
    }

    /** DELETE /api/pengeluaran/{id} */
    public function delete($id = null)
    {
        if (! $this->bolehAksesKeuangan()) {
            return $this->gagal('Anda tidak memiliki izin akses keuangan.', 403);
        }

        $db = db_connect();
        if (! $db->table('pengeluaran')->where('id_pengeluaran', $id)->get()->getRowArray()) {
            return $this->gagal('Data pengeluaran tidak ditemukan.', 404);
        }

        $db->table('pengeluaran')->where('id_pengeluaran', $id)->delete();
        return $this->ok(null, 'Data pengeluaran berhasil dihapus');
    }
}