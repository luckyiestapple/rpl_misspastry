<?php

namespace App\Controllers\Api;

class PengeluaranController extends BaseApiController
{
    private function bolehLihatKeuangan(): bool
    {
        $user = $this->pengguna();
        if ($user['role'] === 'OWNER') {
            return true;
        }
        return $user['role'] === 'ANAK_OWNER' && (int) ($user['izin_akses_keuangan'] ?? 0) === 1;
    }

    private function bolehKelolaPengeluaran(): bool
    {
        return $this->pengguna()['role'] === 'OWNER';
    }

    /**
     * GET /api/pengeluaran?tanggal=YYYY-MM-DD atau ?bulan=YYYY-MM
     * Menampilkan laporan pemasukan, pengeluaran, dan estimasi keuntungan (FR-47 s.d. FR-52).
     */
    public function index()
    {
        if (! $this->bolehLihatKeuangan()) {
            return $this->gagal('Anda tidak memiliki izin akses keuangan.', 403);
        }

        $tanggal = $this->request->getGet('tanggal'); // opsional: YYYY-MM-DD
        $bulan   = $this->request->getGet('bulan');   // opsional: YYYY-MM

        $db = db_connect();

        $pgBuilder = $db->table('pengeluaran pg')
            ->select('pg.*, u.nama AS dicatat_oleh_nama')
            ->join('pengguna u', 'u.id_pengguna = pg.dicatat_oleh')
            ->orderBy('pg.tanggal_pengeluaran', 'DESC');

        $pbBuilder = $db->table('pembayaran pb')
            ->select('pb.*, p.sumber_pesanan, p.tanggal_kebutuhan')
            ->join('pesanan p', 'p.id_pesanan = pb.id_pesanan', 'left')
            ->where('pb.status_pembayaran', 'LUNAS')
            ->orderBy('pb.tanggal_pembayaran', 'DESC');

        if (! empty($tanggal) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $tanggal)) {
            $pgBuilder->where('DATE(pg.tanggal_pengeluaran)', $tanggal);
            $pbBuilder->where('pb.tanggal_pembayaran >=', "{$tanggal} 00:00:00")
                ->where('pb.tanggal_pembayaran <=', "{$tanggal} 23:59:59");
        } elseif (! empty($bulan) && preg_match('/^\d{4}-\d{2}$/', $bulan)) {
            $awalBulan  = "{$bulan}-01";
            $akhirBulan = date('Y-m-t', strtotime($awalBulan));
            $pgBuilder->where('pg.tanggal_pengeluaran >=', $awalBulan)
                ->where('pg.tanggal_pengeluaran <=', $akhirBulan);
            $pbBuilder->where('pb.tanggal_pembayaran >=', "{$awalBulan} 00:00:00")
                ->where('pb.tanggal_pembayaran <=', "{$akhirBulan} 23:59:59");
        }

        $listPengeluaran  = $pgBuilder->get()->getResultArray();
        $listPemasukan    = $pbBuilder->get()->getResultArray();
        $totalPengeluaran = array_sum(array_map(static fn ($r) => (float) $r['nominal'], $listPengeluaran));
        $totalPemasukan   = array_sum(array_map(static fn ($r) => (float) $r['nominal'], $listPemasukan));

        return $this->ok([
            'periode' => [
                'tanggal' => $tanggal ?: null,
                'bulan'   => $bulan ?: null,
            ],
            'ringkasan' => [
                'total_pemasukan'     => $totalPemasukan,
                'total_pengeluaran'   => $totalPengeluaran,
                'estimasi_keuntungan' => $totalPemasukan - $totalPengeluaran,
                'laba_bersih'         => $totalPemasukan - $totalPengeluaran,
            ],
            'items'     => $listPengeluaran,
            'pemasukan' => $listPemasukan,
        ]);
    }

    /** POST /api/pengeluaran (Khusus OWNER, FR-46, Subbab 6.1) */
    public function create()
    {
        if (! $this->bolehKelolaPengeluaran()) {
            return $this->gagal('Hanya Owner yang dapat mencatat pengeluaran.', 403);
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

        $id   = (int) $db->insertID();
        $baru = $db->table('pengeluaran')->where('id_pengeluaran', $id)->get()->getRowArray();

        return $this->ok($baru, 'Pengeluaran berhasil dicatat', 201);
    }

    /** PUT /api/pengeluaran/{id} (Khusus OWNER) */
    public function update($id = null)
    {
        if (! $this->bolehKelolaPengeluaran()) {
            return $this->gagal('Hanya Owner yang dapat mengubah pengeluaran.', 403);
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

    /** DELETE /api/pengeluaran/{id} (Khusus OWNER) */
    public function delete($id = null)
    {
        if (! $this->bolehKelolaPengeluaran()) {
            return $this->gagal('Hanya Owner yang dapat menghapus pengeluaran.', 403);
        }

        $db = db_connect();
        if (! $db->table('pengeluaran')->where('id_pengeluaran', $id)->get()->getRowArray()) {
            return $this->gagal('Data pengeluaran tidak ditemukan.', 404);
        }

        $db->table('pengeluaran')->where('id_pengeluaran', $id)->delete();
        return $this->ok(null, 'Data pengeluaran berhasil dihapus');
    }
}
