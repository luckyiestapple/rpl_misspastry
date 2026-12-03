<?php

namespace App\Controllers\Api;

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
        $items = $db->table('detail_pesanan dp')
            ->select('dp.id_produk, dp.jumlah, r.id_resep, r.hasil_jadi')
            ->join('resep r', 'r.id_produk = dp.id_produk', 'left')
            ->where('dp.id_pesanan', $idPesanan)
            ->get()
            ->getResultArray();

        $kebutuhan = [];
        foreach ($items as $item) {
            if (empty($item['id_resep'])) {
                continue;
            }
            $hasilJadi = max(1.0, (float) ($item['hasil_jadi'] ?? 1));
            $faktor    = (float) $item['jumlah'] / $hasilJadi;

            $bahanResep = $db->table('detail_resep dr')
                ->select('dr.id_bahan, dr.takaran, dr.satuan_takaran, sb.nama_bahan, sb.satuan AS satuan_stok')
                ->join('stok_bahan sb', 'sb.id_bahan = dr.id_bahan')
                ->where('dr.id_resep', $item['id_resep'])
                ->get()
                ->getResultArray();

            foreach ($bahanResep as $b) {
                $idBahan = (int) $b['id_bahan'];
                $jumlah  = (float) $b['takaran'] * $faktor;
                if (! isset($kebutuhan[$idBahan])) {
                    $kebutuhan[$idBahan] = [
                        'id_bahan'         => $idBahan,
                        'nama_bahan'       => $b['nama_bahan'],
                        'jumlah_digunakan' => 0.0,
                        'satuan'           => $b['satuan_takaran'] ?: $b['satuan_stok'],
                        'satuan_stok'      => $b['satuan_stok'],
                    ];
                }
                $kebutuhan[$idBahan]['jumlah_digunakan'] += $jumlah;
            }
        }

        return array_values($kebutuhan);
    }

    private function konversiSatuan(float $qty, string $dari, string $ke): float
    {
        $f = strtolower(trim($dari));
        $t = strtolower(trim($ke));
        if ($f === $t) {
            return $qty;
        }
        if ($f === 'g' && $t === 'kg') {
            return $qty / 1000.0;
        }
        if ($f === 'kg' && $t === 'g') {
            return $qty * 1000.0;
        }
        if ($f === 'ml' && $t === 'l') {
            return $qty / 1000.0;
        }
        if ($f === 'l' && $t === 'ml') {
            return $qty * 1000.0;
        }
        return $qty;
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

        $db      = db_connect();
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

        if ($statusProduksi === 'DALAM_PRODUKSI') {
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

        return $this->ok(['id_produksi' => $idProduksi], 'Data produksi berhasil disimpan', 201);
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
        $now    = date('Y-m-d H:i:s');
        $userId = $this->pengguna()['id_pengguna'];

        foreach ($pemakaian as $p) {
            $idBahan = (int) ($p['id_bahan'] ?? 0);
            $pakai   = (float) ($p['jumlah_digunakan'] ?? 0);
            if ($idBahan <= 0 || $pakai <= 0) {
                continue;
            }
            $bahan = $db->table('stok_bahan')->where('id_bahan', $idBahan)->get()->getRowArray();
            if (! $bahan) {
                continue;
            }

            $pakaiDalamSatuanStok = $this->konversiSatuan($pakai, (string) ($p['satuan'] ?? $bahan['satuan']), (string) $bahan['satuan']);
            $stokSebelum          = (float) $bahan['jumlah_stok'];
            $stokSesudah          = max(0.0, $stokSebelum - $pakaiDalamSatuanStok);

            $db->table('stok_bahan')->where('id_bahan', $idBahan)->update([
                'jumlah_stok' => $stokSesudah,
            ]);

            $db->table('riwayat_stok')->insert([
                'id_bahan'         => $idBahan,
                'dicatat_oleh'     => $userId,
                'jenis_mutasi'     => 'Keluar',
                'jumlah_perubahan' => $pakaiDalamSatuanStok,
                'stok_sebelum'     => $stokSebelum,
                'stok_sesudah'     => $stokSesudah,
                'keterangan'       => "Pengurangan otomatis produksi selesai (Pesanan #{$pesanan['id_pesanan']}, Produksi #{$idProduksi})",
                'waktu_mutasi'     => $now,
            ]);
        }

        $db->table('pesanan')->where('id_pesanan', $pesanan['id_pesanan'])->update(['status_pesanan' => 'PESANAN_SIAP']);
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $pesanan['id_pesanan'],
            'diubah_oleh'       => $userId,
            'status_sebelumnya' => $pesanan['status_pesanan'],
            'status_baru'       => 'PESANAN_SIAP',
            'waktu_perubahan'   => $now,
        ]);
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
}
