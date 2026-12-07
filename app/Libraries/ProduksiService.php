<?php

namespace App\Libraries;

use CodeIgniter\Database\BaseConnection;

/**
 * Helper bersama untuk perhitungan takaran resep, pemotongan stok saat produksi selesai,
 * dan pembuatan kode antrian pesanan.
 */
class ProduksiService
{
    public static function formatKodeAntrian(int $idPesanan): string
    {
        return 'ANT-' . str_pad((string) $idPesanan, 3, '0', STR_PAD_LEFT);
    }

    public static function ensureKodeAntrianColumn(BaseConnection $db): void
    {
        if ($db->fieldExists('kode_antrian', 'pesanan')) {
            return;
        }

        $db->query('ALTER TABLE pesanan ADD COLUMN kode_antrian VARCHAR(20) NULL AFTER id_pesanan');
        try {
            $db->query('ALTER TABLE pesanan ADD UNIQUE KEY uniq_pesanan_kode_antrian (kode_antrian)');
        } catch (\Throwable $e) {
            // Abaikan jika index sudah ada
        }
    }

    public static function konversiSatuan(float $qty, string $dari, string $ke): float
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

    public static function hitungTakaranAwalDariResep(BaseConnection $db, int $idPesanan): array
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

    /**
     * Memotong stok bahan baku dari pemakaian produksi, mengubah status pesanan ke PESANAN_SIAP,
     * dan memastikan kode_antrian terisi.
     */
    public static function selesaikanProduksiDanSiapkanPesanan(
        BaseConnection $db,
        int $idProduksi,
        array $pesanan,
        array $pemakaian,
        int $userId
    ): string {
        self::ensureKodeAntrianColumn($db);
        $now = date('Y-m-d H:i:s');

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

            $pakaiDalamSatuanStok = self::konversiSatuan(
                $pakai,
                (string) ($p['satuan'] ?? $bahan['satuan']),
                (string) $bahan['satuan']
            );
            $stokSebelum = (float) $bahan['jumlah_stok'];
            $stokSesudah = max(0.0, $stokSebelum - $pakaiDalamSatuanStok);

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

        $kodeAntrian = ! empty($pesanan['kode_antrian'])
            ? (string) $pesanan['kode_antrian']
            : self::formatKodeAntrian((int) $pesanan['id_pesanan']);

        $db->table('pesanan')->where('id_pesanan', $pesanan['id_pesanan'])->update([
            'status_pesanan' => 'PESANAN_SIAP',
            'kode_antrian'   => $kodeAntrian,
        ]);

        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $pesanan['id_pesanan'],
            'diubah_oleh'       => $userId,
            'status_sebelumnya' => $pesanan['status_pesanan'],
            'status_baru'       => 'PESANAN_SIAP',
            'waktu_perubahan'   => $now,
        ]);

        return $kodeAntrian;
    }
}
