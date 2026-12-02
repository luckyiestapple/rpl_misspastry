<?php

namespace App\Controllers\Api;

class ProduksiController extends BaseApiController
{
    private function bolehAkses(): bool
    {
        return in_array($this->pengguna()['role'], ['OWNER', 'ANAK_OWNER'], true);
    }

    /** GET /api/produksi */
    public function index()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $data = db_connect()->table('produksi pr')
            ->select('pr.*, p.tanggal_kebutuhan, p.status_pesanan, u.nama AS dikelola_oleh_nama')
            ->join('pesanan p', 'p.id_pesanan = pr.id_pesanan')
            ->join('pengguna u', 'u.id_pengguna = pr.dikelola_oleh')
            ->orderBy('pr.tanggal_produksi_h1', 'DESC')
            ->get()
            ->getResultArray();

        return $this->ok($data);
    }

    /** POST /api/produksi */
    public function create()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $data = $this->input();
        $rules = [
            'id_pesanan'               => 'required|is_natural_no_zero',
            'tanggal_produksi_h1'      => 'required|valid_date[Y-m-d]',
            'hasil_hitung_kue_manual'  => 'permit_empty|is_natural',
            'catatan_kebutuhan_manual' => 'permit_empty',
            'status_produksi'          => 'permit_empty|in_list[BELUM_MULAI,DALAM_PRODUKSI,SELESAI]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data produksi tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        if (! $db->table('pesanan')->where('id_pesanan', $data['id_pesanan'])->get()->getRowArray()) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $statusProduksi = $data['status_produksi'] ?? 'BELUM_MULAI';

        $db->transStart();
        $db->table('produksi')->insert([
            'id_pesanan'               => $data['id_pesanan'],
            'dikelola_oleh'            => $this->pengguna()['id_pengguna'],
            'tanggal_produksi_h1'      => $data['tanggal_produksi_h1'],
            'hasil_hitung_kue_manual'  => $data['hasil_hitung_kue_manual'] ?? null,
            'catatan_kebutuhan_manual' => $data['catatan_kebutuhan_manual'] ?? null,
            'status_produksi'          => $statusProduksi,
            'is_kerja_harian_aktif'    => 1,
        ]);
        $idProduksi = (int) $db->insertID();

        if ($statusProduksi === 'DALAM_PRODUKSI') {
            $db->table('pesanan')->where('id_pesanan', $data['id_pesanan'])->update(['status_pesanan' => 'DALAM_PRODUKSI']);
        }
        $db->transComplete();

        return $this->ok(['id_produksi' => $idProduksi], 'Jadwal produksi berhasil disimpan', 201);
    }

    /** PUT /api/produksi/{id} */
    public function update($id = null)
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        $produksi = $db->table('produksi')->where('id_produksi', $id)->get()->getRowArray();
        if (! $produksi) {
            return $this->gagal('Data produksi tidak ditemukan.', 404);
        }

        $data = $this->input();
        $rules = [
            'tanggal_produksi_h1'      => 'permit_empty|valid_date[Y-m-d]',
            'hasil_hitung_kue_manual'  => 'permit_empty|is_natural',
            'catatan_kebutuhan_manual' => 'permit_empty',
            'status_produksi'          => 'required|in_list[BELUM_MULAI,DALAM_PRODUKSI,SELESAI]',
            'is_kerja_harian_aktif'    => 'permit_empty|in_list[0,1]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data produksi tidak valid.', 422, $this->validator->getErrors());
        }

        $updateData = [
            'status_produksi'          => $data['status_produksi'],
            'hasil_hitung_kue_manual'  => $data['hasil_hitung_kue_manual'] ?? $produksi['hasil_hitung_kue_manual'],
            'catatan_kebutuhan_manual' => $data['catatan_kebutuhan_manual'] ?? $produksi['catatan_kebutuhan_manual'],
            'is_kerja_harian_aktif'    => $data['is_kerja_harian_aktif'] ?? $produksi['is_kerja_harian_aktif'],
        ];
        if (! empty($data['tanggal_produksi_h1'])) {
            $updateData['tanggal_produksi_h1'] = $data['tanggal_produksi_h1'];
        }

        $db->transStart();
        $db->table('produksi')->where('id_produksi', $id)->update($updateData);

        // Sinkronkan status pesanan saat produksi berjalan/selesai
        if ($data['status_produksi'] === 'DALAM_PRODUKSI') {
            $db->table('pesanan')->where('id_pesanan', $produksi['id_pesanan'])->update(['status_pesanan' => 'DALAM_PRODUKSI']);
        } elseif ($data['status_produksi'] === 'SELESAI') {
            $db->table('pesanan')->where('id_pesanan', $produksi['id_pesanan'])->update(['status_pesanan' => 'SELESAI']);
        }
        $db->transComplete();

        return $this->ok(null, 'Data produksi berhasil diperbarui');
    }
}