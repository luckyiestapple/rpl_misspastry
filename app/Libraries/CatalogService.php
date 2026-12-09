<?php

namespace App\Libraries;

use CodeIgniter\Database\BaseConnection;

/**
 * Helper untuk memastikan kolom catatan_item tersedia dan katalog paket resmi Miss Pastry terpasang.
 */
class CatalogService
{
    public static function ensureCatatanItemColumns(BaseConnection $db): void
    {
        if (! $db->fieldExists('catatan_item', 'detail_keranjang')) {
            $db->query('ALTER TABLE detail_keranjang ADD COLUMN catatan_item TEXT NULL AFTER subtotal');
        }
        if (! $db->fieldExists('catatan_item', 'detail_pesanan')) {
            $db->query('ALTER TABLE detail_pesanan ADD COLUMN catatan_item TEXT NULL AFTER subtotal');
        }
    }

    public static function defaultCatalogProducts(string $now): array
    {
        return [
            [
                'nama_kue'            => 'Nampan Sedang (36 Kue)',
                'kategori'            => 'Nampan',
                'harga'               => 135000,
                'foto_url'            => 'assets/images/nampan_sedang.jpg',
                'deskripsi'           => 'Nampan sedang beralas daun pisang isi ±36 kue. Pilih maksimal 4 macam kue favorit.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
            [
                'nama_kue'            => 'Nampan Besar (56 Kue)',
                'kategori'            => 'Nampan',
                'harga'               => 210000,
                'foto_url'            => 'assets/images/nampan_besar.jpg',
                'deskripsi'           => 'Nampan besar beralas daun pisang isi ±56 kue. Pilih maksimal 4 macam kue pilihan.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
            [
                'nama_kue'            => 'Snackbox Isi 2 Kue',
                'kategori'            => 'Snackbox',
                'harga'               => 12000,
                'foto_url'            => 'assets/images/snackbox_2_3.jpg',
                'deskripsi'           => 'Paket snackbox praktis berisi 2 macam kue pilihan Anda.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
            [
                'nama_kue'            => 'Snackbox Isi 3 Kue',
                'kategori'            => 'Snackbox',
                'harga'               => 16000,
                'foto_url'            => 'assets/images/snackbox_samosa.jpg',
                'deskripsi'           => 'Paket snackbox lengkap berisi 3 macam kue pilihan Anda.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
            [
                'nama_kue'            => 'Snackbox Isi 4 Kue',
                'kategori'            => 'Snackbox',
                'harga'               => 20000,
                'foto_url'            => 'assets/images/snackbox_4.jpg',
                'deskripsi'           => 'Paket snackbox mika sekat 4 berisi maksimal 4 macam kue pilihan.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
            [
                'nama_kue'            => 'Pudding Oreo',
                'kategori'            => 'Pudding',
                'harga'               => 85000,
                'foto_url'            => 'assets/images/pudding_oreo.jpg',
                'deskripsi'           => 'Puding susu lembut bertabur remahan Oreo dengan lapisan cokelat dan hiasan ceri.',
                'status_ketersediaan' => 'TERSEDIA',
                'created_at'          => $now,
                'updated_at'          => $now,
            ],
        ];
    }

    /**
     * Memastikan menu paket resmi Miss Pastry tersedia di database tanpa merusak data pesanan lama.
     */
    public static function ensureDefaultCatalog(BaseConnection $db): void
    {
        $now = date('Y-m-d H:i:s');

        // Hapus / nonaktifkan katalog Cake Tray agar hanya tersisa Nampan & Snackbox
        $cakeTrayRows = $db->table('produk')
            ->groupStart()
                ->where('kategori', 'Cake Tray')
                ->orLike('nama_kue', 'Cake Tray')
            ->groupEnd()
            ->get()
            ->getResultArray();

        foreach ($cakeTrayRows as $row) {
            $idProduk = (int) $row['id_produk'];
            $dipakaiPesanan   = $db->table('detail_pesanan')->where('id_produk', $idProduk)->countAllResults();
            $dipakaiKeranjang = $db->table('detail_keranjang')->where('id_produk', $idProduk)->countAllResults();
            $dipakaiResep     = $db->table('resep')->where('id_produk', $idProduk)->countAllResults();
            if ($dipakaiPesanan === 0 && $dipakaiKeranjang === 0 && $dipakaiResep === 0) {
                $db->table('produk')->where('id_produk', $idProduk)->delete();
            } else {
                $db->table('produk')->where('id_produk', $idProduk)->update([
                    'status_ketersediaan' => 'TIDAK_TERSEDIA',
                    'updated_at'          => $now,
                ]);
            }
        }

        $adaPaketBaru = $db->table('produk')
            ->whereIn('kategori', ['Nampan', 'Snackbox'])
            ->countAllResults();

        if ($adaPaketBaru > 0) {
            return;
        }

        // Nonaktifkan placeholder dummy lama agar katalog customer langsung rapi
        $db->table('produk')
            ->whereIn('nama_kue', ['Brownies Coklat', 'Bolu Pandan', 'Cheesecake Mini'])
            ->update([
                'status_ketersediaan' => 'TIDAK_TERSEDIA',
                'updated_at'          => $now,
            ]);

        $db->table('produk')->insertBatch(self::defaultCatalogProducts($now));
    }
}
