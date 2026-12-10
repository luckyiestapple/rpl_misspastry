<?php

namespace App\Controllers\Api;

class StokBahanController extends BaseApiController
{
    private function bolehLihat(): bool
    {
        return in_array($this->pengguna()['role'], ['OWNER', 'ANAK_OWNER'], true);
    }

    private function bolehKelola(): bool
    {
        $user = $this->pengguna();
        if ($user['role'] === 'OWNER') {
            return true;
        }
        return $user['role'] === 'ANAK_OWNER' && (int) ($user['izin_kelola_stok'] ?? 0) === 1;
    }

    private function ensureOpnameResetColumn($db): void
    {
        if (! $db->fieldExists('is_opname_reset', 'riwayat_stok')) {
            $db->query('ALTER TABLE `riwayat_stok` ADD COLUMN `is_opname_reset` TINYINT(1) NOT NULL DEFAULT 0 AFTER `waktu_mutasi`');
        }
    }

    /**
     * Reset otomatis riwayat penyesuaian stock opname dari minggu-minggu sebelumnya
     * (setiap ganti minggu / Senin 00:00 WIB) tanpa menghapus riwayat permanen di DB.
     */
    private function autoResetOpnameMingguan($db): void
    {
        date_default_timezone_set('Asia/Jakarta');
        $this->ensureOpnameResetColumn($db);
        $awalMingguIni = date('Y-m-d 00:00:00', strtotime('monday this week'));

        $db->table('riwayat_stok')
            ->where('jenis_mutasi', 'Penyesuaian')
            ->where('stok_nyata IS NOT NULL', null, false)
            ->where('is_opname_reset', 0)
            ->where('waktu_mutasi <', $awalMingguIni)
            ->update(['is_opname_reset' => 1]);
    }

    /** GET /api/stok-bahan */
    public function index()
    {
        if (! $this->bolehLihat()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        if ($db->tableExists('master_bahan_baku')) {
            $masterList = $db->table('master_bahan_baku')->get()->getResultArray();
            if (! empty($masterList)) {
                $existingNames = array_map(
                    static fn ($r) => strtolower(trim((string) $r['nama_bahan'])),
                    $db->table('stok_bahan')->select('nama_bahan')->get()->getResultArray()
                );
                $existingSet = array_flip($existingNames);
                $hasBahanBakuId = $db->fieldExists('bahan_baku_id', 'stok_bahan');

                foreach ($masterList as $m) {
                    $key = strtolower(trim((string) ($m['nama_bahan'] ?? '')));
                    if ($key === '' || isset($existingSet[$key])) {
                        continue;
                    }
                    $row = [
                        'nama_bahan'  => $m['nama_bahan'],
                        'jumlah_stok' => 0,
                        'satuan'      => $m['satuan_default'] ?? 'gram',
                    ];
                    if ($hasBahanBakuId) {
                        $row['bahan_baku_id'] = $m['id'];
                    }
                    $db->table('stok_bahan')->insert($row);
                    $existingSet[$key] = true;
                }
            }
        }

        $data = $db->table('stok_bahan')
            ->orderBy('nama_bahan', 'ASC')
            ->get()
            ->getResultArray();

        return $this->ok($data);
    }

    /** GET /api/stok-bahan/riwayat */
    public function riwayat()
    {
        if (! $this->bolehLihat()) {
            return $this->gagal('Akses ditolak.', 403);
        }

        $db = db_connect();
        $this->autoResetOpnameMingguan($db);

        $tanggal = $this->request->getGet('tanggal');
        $bulan   = $this->request->getGet('bulan');

        $rsBuilder = $db->table('riwayat_stok rs')
            ->select('rs.*, sb.nama_bahan, sb.satuan, u.nama AS dicatat_oleh_nama')
            ->join('stok_bahan sb', 'sb.id_bahan = rs.id_bahan')
            ->join('pengguna u', 'u.id_pengguna = rs.dicatat_oleh')
            ->orderBy('rs.waktu_mutasi', 'DESC')
            ->orderBy('rs.id_riwayat_stok', 'DESC');

        if (! empty($tanggal) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $tanggal)) {
            $rsBuilder->where('rs.waktu_mutasi >=', "{$tanggal} 00:00:00")
                ->where('rs.waktu_mutasi <=', "{$tanggal} 23:59:59");
        } elseif (! empty($bulan) && preg_match('/^\d{4}-\d{2}$/', $bulan)) {
            $awalBulan  = "{$bulan}-01";
            $akhirBulan = date('Y-m-t', strtotime($awalBulan));
            $rsBuilder->where('rs.waktu_mutasi >=', "{$awalBulan} 00:00:00")
                ->where('rs.waktu_mutasi <=', "{$akhirBulan} 23:59:59");
        }

        $data = $rsBuilder->get()->getResultArray();

        if ($db->tableExists('log_gagal_produksi')) {
            $gagalBuilder = $db->table('log_gagal_produksi lg')
                ->select("lg.id_log AS id_riwayat_stok, NULL AS id_bahan, lg.id_produksi, lg.id_produk, lg.nama_kue AS nama_bahan, lg.jumlah_gagal AS jumlah_perubahan, lg.satuan, 'Gagal Produksi' AS jenis_mutasi, lg.keterangan, u.nama AS dicatat_oleh_nama, lg.waktu_catat AS waktu_mutasi, 0 AS is_opname_reset")
                ->join('pengguna u', 'u.id_pengguna = lg.dicatat_oleh', 'left')
                ->orderBy('lg.waktu_catat', 'DESC');

            if (! empty($tanggal) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $tanggal)) {
                $gagalBuilder->where('lg.waktu_catat >=', "{$tanggal} 00:00:00")
                    ->where('lg.waktu_catat <=', "{$tanggal} 23:59:59");
            } elseif (! empty($bulan) && preg_match('/^\d{4}-\d{2}$/', $bulan)) {
                $awalBulan  = "{$bulan}-01";
                $akhirBulan = date('Y-m-t', strtotime($awalBulan));
                $gagalBuilder->where('lg.waktu_catat >=', "{$awalBulan} 00:00:00")
                    ->where('lg.waktu_catat <=', "{$akhirBulan} 23:59:59");
            }

            $gagal = $gagalBuilder->get()->getResultArray();
            $data = array_merge($data, $gagal);
            usort($data, static fn ($a, $b) => strcmp((string) ($b['waktu_mutasi'] ?? ''), (string) ($a['waktu_mutasi'] ?? '')));
        }

        return $this->ok($data);
    }

    /** POST /api/stok-bahan (Khusus OWNER) */
    public function create()
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat menambah bahan baku.', 403);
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
        $db->transStart();
        $db->table('stok_bahan')->insert([
            'nama_bahan'  => $data['nama_bahan'],
            'jumlah_stok' => $data['jumlah_stok'],
            'satuan'      => $data['satuan'],
        ]);
        $id = (int) $db->insertID();

        $db->table('riwayat_stok')->insert([
            'id_bahan'         => $id,
            'dicatat_oleh'     => $this->pengguna()['id_pengguna'],
            'jenis_mutasi'     => 'Masuk',
            'jumlah_perubahan' => (float) $data['jumlah_stok'],
            'stok_sebelum'     => 0,
            'stok_sesudah'     => (float) $data['jumlah_stok'],
            'keterangan'       => $data['keterangan'] ?? 'Stok awal bahan baku baru',
            'waktu_mutasi'     => date('Y-m-d H:i:s'),
        ]);
        $db->transComplete();

        $baru = $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray();
        return $this->ok($baru, 'Stok bahan berhasil ditambahkan', 201);
    }

    /** PUT /api/stok-bahan/{id} (Khusus OWNER) */
    public function update($id = null)
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat memperbarui stok bahan.', 403);
        }

        $db = db_connect();
        $lama = $db->table('stok_bahan')->where('id_bahan', $id)->get()->getRowArray();
        if (! $lama) {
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

    /** DELETE /api/stok-bahan/{id} (Khusus OWNER) */
    public function delete($id = null)
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat menghapus bahan baku.', 403);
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

    /**
     * POST /api/stok-bahan/pembelian (Khusus OWNER, FR-65, FR-67)
     */
    public function pembelian()
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat mencatat pembelian bahan.', 403);
        }

        $data = $this->input();
        $rules = [
            'id_bahan'    => 'required|is_natural_no_zero',
            'jumlah'      => 'required|decimal|greater_than[0]',
            'total_biaya' => 'permit_empty|decimal|greater_than_equal_to[0]',
            'supplier'    => 'permit_empty|max_length[100]',
            'keterangan'  => 'permit_empty|max_length[255]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data pembelian tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $bahan = $db->table('stok_bahan')->where('id_bahan', $data['id_bahan'])->get()->getRowArray();
        if (! $bahan) {
            return $this->gagal('Bahan baku tidak ditemukan.', 404);
        }

        $stokSebelum = (float) $bahan['jumlah_stok'];
        $jumlah      = (float) $data['jumlah'];
        $stokSesudah = $stokSebelum + $jumlah;
        $totalBiaya  = (float) ($data['total_biaya'] ?? 0);
        $supplier    = trim((string) ($data['supplier'] ?? ''));
        $ketTambahan = trim((string) ($data['keterangan'] ?? ''));

        $db->transStart();
        $db->table('stok_bahan')->where('id_bahan', $bahan['id_bahan'])->update([
            'jumlah_stok' => $stokSesudah,
        ]);

        $idPengeluaran = null;
        if ($totalBiaya > 0) {
            $ketPengeluaran = "Pembelian {$bahan['nama_bahan']} ({$jumlah} {$bahan['satuan']})"
                . ($supplier !== '' ? " - {$supplier}" : '');
            $db->table('pengeluaran')->insert([
                'dicatat_oleh'        => $this->pengguna()['id_pengguna'],
                'tanggal_pengeluaran' => date('Y-m-d'),
                'kategori'            => 'Pembelian Bahan Baku',
                'keterangan'          => $ketPengeluaran,
                'nominal'             => $totalBiaya,
            ]);
            $idPengeluaran = (int) $db->insertID();
        }

        $ketRiwayat = 'Pembelian bahan'
            . ($supplier !== '' ? " dari {$supplier}" : '')
            . ($ketTambahan !== '' ? ": {$ketTambahan}" : '');

        $db->table('riwayat_stok')->insert([
            'id_bahan'         => $bahan['id_bahan'],
            'id_pengeluaran'   => $idPengeluaran,
            'dicatat_oleh'     => $this->pengguna()['id_pengguna'],
            'jenis_mutasi'     => 'Masuk',
            'jumlah_perubahan' => $jumlah,
            'stok_sebelum'     => $stokSebelum,
            'stok_sesudah'     => $stokSesudah,
            'keterangan'       => $ketRiwayat,
            'waktu_mutasi'     => date('Y-m-d H:i:s'),
        ]);
        $db->transComplete();

        return $this->ok([
            'id_bahan'     => (int) $bahan['id_bahan'],
            'stok_sebelum' => $stokSebelum,
            'stok_sesudah' => $stokSesudah,
        ], 'Pembelian bahan berhasil dicatat', 201);
    }

    /**
     * POST /api/stok-bahan/penyesuaian (Owner & Anak Owner berizin, FR-66, FR-67)
     * Keterangan wajib diisi pada setiap penyesuaian bahan rusak/terbuang.
     */
    public function penyesuaian()
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Akses ditolak. Anda tidak memiliki izin melakukan penyesuaian stok.', 403);
        }

        date_default_timezone_set('Asia/Jakarta');

        $data = $this->input();
        $rules = [
            'id_bahan'   => 'required|is_natural_no_zero',
            'tipe'       => 'permit_empty|in_list[SISA_PRODUKSI,KELEBIHAN_PEMAKAIAN]',
            'jumlah'     => 'required|decimal|greater_than[0]',
            'keterangan' => 'required|min_length[3]|max_length[500]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data penyesuaian tidak valid. Keterangan wajib diisi.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $bahan = $db->table('stok_bahan')->where('id_bahan', $data['id_bahan'])->get()->getRowArray();
        if (! $bahan) {
            return $this->gagal('Bahan baku tidak ditemukan.', 404);
        }

        $stokSebelum = (float) $bahan['jumlah_stok'];
        $jumlah      = (float) $data['jumlah'];
        $tipe        = $data['tipe'] ?? 'KELEBIHAN_PEMAKAIAN';
        $isTambah    = $tipe === 'SISA_PRODUKSI';

        if (! $isTambah && $jumlah > $stokSebelum) {
            return $this->gagal("Jumlah terbuang ({$jumlah} {$bahan['satuan']}) melebihi stok tersedia ({$stokSebelum} {$bahan['satuan']}).", 422);
        }

        $stokSesudah = $isTambah ? ($stokSebelum + $jumlah) : max(0, $stokSebelum - $jumlah);

        $db->transStart();
        $db->table('stok_bahan')->where('id_bahan', $bahan['id_bahan'])->update([
            'jumlah_stok' => $stokSesudah,
        ]);

        $db->table('riwayat_stok')->insert([
            'id_bahan'         => $bahan['id_bahan'],
            'dicatat_oleh'     => $this->pengguna()['id_pengguna'],
            'jenis_mutasi'     => 'Penyesuaian',
            'jumlah_perubahan' => $jumlah,
            'stok_sebelum'     => $stokSebelum,
            'stok_sesudah'     => $stokSesudah,
            'keterangan'       => trim((string) $data['keterangan']),
            'waktu_mutasi'     => date('Y-m-d H:i:s'),
        ]);
        $db->transComplete();

        return $this->ok([
            'id_bahan'     => (int) $bahan['id_bahan'],
            'stok_sebelum' => $stokSebelum,
            'stok_sesudah' => $stokSesudah,
        ], 'Penyesuaian stok berhasil disimpan', 201);
    }

    /**
     * POST /api/stok-bahan/opname (Khusus OWNER, FR-67, FR-70)
     * Menerima { items: [ { id_bahan, stok_nyata, keterangan } ] }
     */
    public function opname()
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat melakukan stock opname.', 403);
        }

        $data  = $this->input();
        $items = $data['items'] ?? null;
        if (! is_array($items) || empty($items)) {
            return $this->gagal('Daftar item stock opname wajib diisi.', 422);
        }

        $db     = db_connect();
        $this->autoResetOpnameMingguan($db);
        date_default_timezone_set('Asia/Jakarta');
        $hasil  = [];
        $now    = date('Y-m-d H:i:s');
        $userId = $this->pengguna()['id_pengguna'];

        $db->transStart();
        foreach ($items as $item) {
            $idBahan   = (int) ($item['id_bahan'] ?? 0);
            $stokNyata = isset($item['stok_nyata']) ? (float) $item['stok_nyata'] : -1;
            $ket       = trim((string) ($item['keterangan'] ?? ''));

            if ($idBahan <= 0 || $stokNyata < 0) {
                continue;
            }

            $bahan = $db->table('stok_bahan')->where('id_bahan', $idBahan)->get()->getRowArray();
            if (! $bahan) {
                continue;
            }

            $stokSistem = (float) $bahan['jumlah_stok'];
            $selisih    = $stokNyata - $stokSistem;

            if (abs($selisih) > 0.0001 && $ket === '') {
                $db->transRollback();
                return $this->gagal("Keterangan wajib diisi untuk {$bahan['nama_bahan']} karena terdapat selisih stok.", 422);
            }

            $db->table('stok_bahan')->where('id_bahan', $idBahan)->update([
                'jumlah_stok' => $stokNyata,
            ]);

            $db->table('riwayat_stok')->insert([
                'id_bahan'         => $idBahan,
                'dicatat_oleh'     => $userId,
                'jenis_mutasi'     => 'Penyesuaian',
                'jumlah_perubahan' => abs($selisih),
                'stok_sebelum'     => $stokSistem,
                'stok_sesudah'     => $stokNyata,
                'stok_nyata'       => $stokNyata,
                'selisih'          => $selisih,
                'keterangan'       => $ket !== '' ? $ket : 'Stock opname (sesuai sistem)',
                'waktu_mutasi'     => $now,
            ]);

            $hasil[] = [
                'id_bahan'    => $idBahan,
                'nama_bahan'  => $bahan['nama_bahan'],
                'stok_sistem' => $stokSistem,
                'stok_nyata'  => $stokNyata,
                'selisih'     => $selisih,
            ];
        }
        $db->transComplete();

        if (empty($hasil)) {
            return $this->gagal('Tidak ada item opname yang valid untuk diproses.', 422);
        }

        return $this->ok($hasil, 'Stock opname berhasil disimpan', 201);
    }

    /**
     * POST /api/stok-bahan/opname/reset-mingguan (Khusus OWNER)
     * Mereset tampilan riwayat penyesuaian stock opname minggu berjalan.
     */
    public function resetMingguanOpname()
    {
        if (! $this->bolehKelola()) {
            return $this->gagal('Hanya Owner yang dapat mereset riwayat stock opname.', 403);
        }

        $db = db_connect();
        $this->ensureOpnameResetColumn($db);

        $db->table('riwayat_stok')
            ->where('jenis_mutasi', 'Penyesuaian')
            ->where('stok_nyata IS NOT NULL', null, false)
            ->where('is_opname_reset', 0)
            ->update(['is_opname_reset' => 1]);

        return $this->ok(null, 'Riwayat penyesuaian stock opname minggu ini berhasil direset.');
    }
}
