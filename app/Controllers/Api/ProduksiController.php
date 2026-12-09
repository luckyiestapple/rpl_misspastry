<?php

namespace App\Controllers\Api;

use App\Libraries\ProduksiService;

class ProduksiController extends BaseApiController
{
    private function bolehAkses(): bool
    {
        return in_array($this->pengguna()['role'], ['OWNER', 'ANAK_OWNER'], true);
    }

    /** Hitung tanggal H-1 dari tanggal_kebutuhan */
    private function hitungTanggalH1(string $tanggalKebutuhan): string
    {
        return date('Y-m-d', strtotime($tanggalKebutuhan . ' -1 day'));
    }

    /** Hitung takaran awal bahan baku dari detail_pesanan -> resep -> detail_resep */
    private function hitungTakaranAwalDariResep($db, int $idPesanan): array
    {
        return ProduksiService::hitungTakaranAwalDariResep($db, $idPesanan);
    }

    /** GET /api/produksi */
    public function index()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $builder = db_connect()->table('produksi pr')
            ->select('pr.*, p.tanggal_kebutuhan, p.status_pesanan, u.nama AS dikelola_oleh_nama')
            ->join('pesanan p', 'p.id_pesanan = pr.id_pesanan')
            ->join('pengguna u', 'u.id_pengguna = pr.dikelola_oleh')
            ->orderBy('pr.tanggal_produksi_h1', 'DESC');

        if ($this->request->getGet('aktif') === '1') {
            $builder->where('pr.is_kerja_harian_aktif', 1);
        }

        return $this->ok($builder->get()->getResultArray());
    }

    /** GET /api/produksi/{id} — menampilkan takaran awal resep & pemakaian yang tersimpan */
    public function show($id = null)
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db       = db_connect();
        $produksi = $db->table('produksi pr')
            ->select('pr.*, p.tanggal_kebutuhan, p.status_pesanan')
            ->join('pesanan p', 'p.id_pesanan = pr.id_pesanan')
            ->where('pr.id_produksi', $id)
            ->get()
            ->getRowArray();

        if (! $produksi) {
            return $this->gagal('Data produksi tidak ditemukan.', 404);
        }

        $pemakaian = $db->table('pemakaian_bahan_produksi pb')
            ->select('pb.*, sb.nama_bahan, sb.jumlah_stok, sb.satuan AS satuan_stok')
            ->join('stok_bahan sb', 'sb.id_bahan = pb.id_bahan')
            ->where('pb.id_produksi', $id)
            ->get()
            ->getResultArray();

        $produksi['takaran_awal_resep'] = $this->hitungTakaranAwalDariResep($db, (int) $produksi['id_pesanan']);
        $produksi['pemakaian_bahan']    = $pemakaian;

        return $this->ok($produksi);
    }

    /** POST /api/produksi (Validasi H-1: FR-25, FR-26, Subbab 6.3) */
    public function create()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $data  = $this->input();
        $rules = [
            'id_pesanan'               => 'required|is_natural_no_zero',
            'hasil_hitung_kue_manual'  => 'permit_empty|is_natural',
            'catatan_kebutuhan_manual' => 'permit_empty',
            'status_produksi'          => 'permit_empty|in_list[BELUM_MULAI,DALAM_PRODUKSI,SELESAI]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data produksi tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        $pesanan = $db->table('pesanan')->where('id_pesanan', $data['id_pesanan'])->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        // Validasi Aturan H-1 (Subbab 6.3)
        $tanggalH1 = $this->hitungTanggalH1($pesanan['tanggal_kebutuhan']);
        $hariIni   = date('Y-m-d');
        if ($hariIni < $tanggalH1) {
            return $this->gagal("Pengelolaan produksi terkunci sebelum H-1. Baru dapat dimulai pada tanggal {$tanggalH1}.", 403);
        }

        $statusProduksi = $data['status_produksi'] ?? 'DALAM_PRODUKSI';
        $pemakaianInput = ! empty($data['pemakaian']) && is_array($data['pemakaian'])
            ? $data['pemakaian']
            : $this->hitungTakaranAwalDariResep($db, (int) $pesanan['id_pesanan']);

        $db->transStart();
        $db->table('produksi')->insert([
            'id_pesanan'               => $data['id_pesanan'],
            'dikelola_oleh'            => $this->pengguna()['id_pengguna'],
            'tanggal_produksi_h1'      => $tanggalH1,
            'hasil_hitung_kue_manual'  => $data['hasil_hitung_kue_manual'] ?? null,
            'catatan_kebutuhan_manual' => $data['catatan_kebutuhan_manual'] ?? null,
            'status_produksi'          => $statusProduksi,
            'is_kerja_harian_aktif'    => 1,
            'sudah_potong_stok'        => 0,
        ]);
        $idProduksi = (int) $db->insertID();

        foreach ($pemakaianInput as $p) {
            if (empty($p['id_bahan']) || ! isset($p['jumlah_digunakan'])) {
                continue;
            }
            $db->table('pemakaian_bahan_produksi')->insert([
                'id_produksi'      => $idProduksi,
                'id_bahan'         => (int) $p['id_bahan'],
                'jumlah_digunakan' => (float) $p['jumlah_digunakan'],
                'satuan'           => $p['satuan'] ?? 'g',
                'catatan'          => $p['catatan'] ?? null,
            ]);
        }

        $potongan = [];
        if ($statusProduksi === 'DALAM_PRODUKSI') {
            $potongan = ProduksiService::potongStokDariPemakaian(
                $db,
                $idProduksi,
                (int) $pesanan['id_pesanan'],
                $pemakaianInput,
                (int) $this->pengguna()['id_pengguna'],
                'Pengurangan otomatis mulai produksi'
            );
            $db->table('pesanan')->where('id_pesanan', $data['id_pesanan'])->update(['status_pesanan' => 'DALAM_PRODUKSI']);
            $db->table('log_status_pesanan')->insert([
                'id_pesanan'        => $data['id_pesanan'],
                'diubah_oleh'       => $this->pengguna()['id_pengguna'],
                'status_sebelumnya' => $pesanan['status_pesanan'],
                'status_baru'       => 'DALAM_PRODUKSI',
                'waktu_perubahan'   => date('Y-m-d H:i:s'),
            ]);
        } elseif ($statusProduksi === 'SELESAI') {
            $this->selesaikanDanPotongStok($db, $idProduksi, $pesanan, $pemakaianInput);
        }
        $db->transComplete();

        return $this->ok(
            ['id_produksi' => $idProduksi, 'potongan_stok' => $potongan],
            'Stok berhasil dipotong otomatis! Produksi dimulai.',
            201
        );
    }

    /**
     * PUT /api/produksi/{id}
     * Jika status diubah menjadi SELESAI, stok bahan baku otomatis berkurang & tercatat di riwayat_stok (FR-64, FR-67).
     */
    public function update($id = null)
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db       = db_connect();
        $produksi = $db->table('produksi')->where('id_produksi', $id)->get()->getRowArray();
        if (! $produksi) {
            return $this->gagal('Data produksi tidak ditemukan.', 404);
        }

        $pesanan = $db->table('pesanan')->where('id_pesanan', $produksi['id_pesanan'])->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan terkait tidak ditemukan.', 404);
        }

        $tanggalH1 = $this->hitungTanggalH1($pesanan['tanggal_kebutuhan']);
        if (date('Y-m-d') < $tanggalH1) {
            return $this->gagal("Pengelolaan produksi terkunci sebelum H-1 ({$tanggalH1}).", 403);
        }

        $data  = $this->input();
        $rules = [
            'hasil_hitung_kue_manual'  => 'permit_empty|is_natural',
            'catatan_kebutuhan_manual' => 'permit_empty',
            'status_produksi'          => 'required|in_list[BELUM_MULAI,DALAM_PRODUKSI,SELESAI]',
            'is_kerja_harian_aktif'    => 'permit_empty|in_list[0,1]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data produksi tidak valid.', 422, $this->validator->getErrors());
        }

        $db->transStart();
        $db->table('produksi')->where('id_produksi', $id)->update([
            'status_produksi'          => $data['status_produksi'],
            'hasil_hitung_kue_manual'  => $data['hasil_hitung_kue_manual'] ?? $produksi['hasil_hitung_kue_manual'],
            'catatan_kebutuhan_manual' => $data['catatan_kebutuhan_manual'] ?? $produksi['catatan_kebutuhan_manual'],
            'is_kerja_harian_aktif'    => $data['is_kerja_harian_aktif'] ?? $produksi['is_kerja_harian_aktif'],
        ]);

        // Simpan penyesuaian takaran tanpa mengubah resep induk (FR-63)
        if (! empty($data['pemakaian']) && is_array($data['pemakaian'])) {
            $db->table('pemakaian_bahan_produksi')->where('id_produksi', $id)->delete();
            foreach ($data['pemakaian'] as $p) {
                if (empty($p['id_bahan']) || ! isset($p['jumlah_digunakan'])) {
                    continue;
                }
                $db->table('pemakaian_bahan_produksi')->insert([
                    'id_produksi'      => $id,
                    'id_bahan'         => (int) $p['id_bahan'],
                    'jumlah_digunakan' => (float) $p['jumlah_digunakan'],
                    'satuan'           => $p['satuan'] ?? 'g',
                    'catatan'          => $p['catatan'] ?? null,
                ]);
            }
        }

        if ($data['status_produksi'] === 'DALAM_PRODUKSI' && $pesanan['status_pesanan'] !== 'DALAM_PRODUKSI') {
            $db->table('pesanan')->where('id_pesanan', $pesanan['id_pesanan'])->update(['status_pesanan' => 'DALAM_PRODUKSI']);
            $db->table('log_status_pesanan')->insert([
                'id_pesanan'        => $pesanan['id_pesanan'],
                'diubah_oleh'       => $this->pengguna()['id_pengguna'],
                'status_sebelumnya' => $pesanan['status_pesanan'],
                'status_baru'       => 'DALAM_PRODUKSI',
                'waktu_perubahan'   => date('Y-m-d H:i:s'),
            ]);
        } elseif ($data['status_produksi'] === 'SELESAI' && $produksi['status_produksi'] !== 'SELESAI') {
            $pemakaian = $db->table('pemakaian_bahan_produksi')->where('id_produksi', $id)->get()->getResultArray();
            if (empty($pemakaian)) {
                $pemakaian = $this->hitungTakaranAwalDariResep($db, (int) $pesanan['id_pesanan']);
            }
            $this->selesaikanDanPotongStok($db, (int) $id, $pesanan, $pemakaian);
        }
        $db->transComplete();

        return $this->ok(null, 'Data produksi berhasil diperbarui');
    }

    private function selesaikanDanPotongStok($db, int $idProduksi, array $pesanan, array $pemakaian): void
    {
        ProduksiService::selesaikanProduksiDanSiapkanPesanan(
            $db,
            $idProduksi,
            $pesanan,
            $pemakaian,
            (int) $this->pengguna()['id_pengguna']
        );
    }

    /**
     * POST /api/produksi/reset-harian (FR-31, FR-32, Subbab 6.7)
     * Menonaktifkan data kerja harian produksi yang sudah selesai atau lewat tanggalnya tanpa menghapus data permanen.
     */
    public function resetHarian()
    {
        if (! $this->bolehAkses()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        $db->table('produksi')
            ->groupStart()
                ->where('status_produksi', 'SELESAI')
                ->orWhere('tanggal_produksi_h1 <', date('Y-m-d'))
            ->groupEnd()
            ->where('is_kerja_harian_aktif', 1)
            ->update(['is_kerja_harian_aktif' => 0]);

        return $this->ok(null, 'Data kerja produksi harian berhasil direset tanpa menghapus riwayat.');
    }

    /**
     * POST /api/produksi/gagal (Owner & Anak Owner berizin)
     * Mencatat kue gagal produksi tanpa memotong ulang stok_bahan mentah.
     */
    public function catatGagal()
    {
        $user = $this->pengguna();
        $boleh = $user['role'] === 'OWNER'
            || ($user['role'] === 'ANAK_OWNER' && (int) ($user['izin_kelola_stok'] ?? 0) === 1);

        if (! $boleh) {
            return $this->gagal('Akses ditolak. Anda tidak memiliki izin mencatat kegagalan produksi.', 403);
        }

        date_default_timezone_set('Asia/Jakarta');

        $data = $this->input();
        $rules = [
            'id_produksi'  => 'permit_empty|is_natural_no_zero',
            'id_produk'    => 'permit_empty|is_natural_no_zero',
            'nama_kue'     => 'required|max_length[150]',
            'jumlah_gagal' => 'required|decimal|greater_than[0]',
            'satuan'       => 'permit_empty|max_length[30]',
            'keterangan'   => 'required|min_length[3]|max_length[500]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data kegagalan produksi tidak valid. Keterangan wajib diisi.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        if (! $db->tableExists('log_gagal_produksi')) {
            $db->query("
                CREATE TABLE `log_gagal_produksi` (
                    `id_log` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                    `id_produksi` INT UNSIGNED NULL,
                    `id_produk` INT UNSIGNED NULL,
                    `nama_kue` VARCHAR(150) NOT NULL,
                    `jumlah_gagal` DECIMAL(10,2) NOT NULL,
                    `satuan` VARCHAR(30) NOT NULL DEFAULT 'pcs',
                    `keterangan` VARCHAR(500) NOT NULL,
                    `dicatat_oleh` INT UNSIGNED NOT NULL,
                    `waktu_catat` DATETIME NOT NULL,
                    PRIMARY KEY (`id_log`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            ");
        }

        $waktu = date('Y-m-d H:i:s');
        $db->table('log_gagal_produksi')->insert([
            'id_produksi'  => ! empty($data['id_produksi']) ? (int) $data['id_produksi'] : null,
            'id_produk'    => ! empty($data['id_produk']) ? (int) $data['id_produk'] : null,
            'nama_kue'     => trim((string) $data['nama_kue']),
            'jumlah_gagal' => (float) $data['jumlah_gagal'],
            'satuan'       => ! empty($data['satuan']) ? trim((string) $data['satuan']) : 'pcs',
            'keterangan'   => trim((string) $data['keterangan']),
            'dicatat_oleh' => (int) $user['id_pengguna'],
            'waktu_catat'  => $waktu,
        ]);

        return $this->ok([
            'id_log'      => (int) $db->insertID(),
            'nama_kue'    => trim((string) $data['nama_kue']),
            'waktu_catat' => $waktu,
        ], 'Log kue gagal produksi dicatat tanpa memotong stok bahan baku.', 201);
    }
}
