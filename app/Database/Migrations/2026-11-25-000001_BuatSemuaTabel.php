<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

/**
 * 14 tabel sesuai ERD / kamus data (dokumen arsitektur bagian 3.3)
 * + 1 tabel teknis api_token untuk sesi login (BUKAN bagian ERD; sepakati dengan Yemima).
 *
 * Nilai ENUM status_pesanan, status_produksi, status_pembayaran masih USULAN
 * (keputusan Bab 10 no. 5 SRS belum dikunci).
 */
class BuatSemuaTabel extends Migration
{
    private function pk(string $nama): array
    {
        return [$nama => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true, 'auto_increment' => true]];
    }

    private function fk(string $nama, bool $null = false): array
    {
        return [$nama => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true, 'null' => $null]];
    }

    public function up()
    {
        $f = $this->forge;
        $opt = ['ENGINE' => 'InnoDB'];

        // 1 PENGGUNA
        $f->addField($this->pk('id_pengguna') + [
            'nama'                => ['type' => 'VARCHAR', 'constraint' => 100],
            'username_email'      => ['type' => 'VARCHAR', 'constraint' => 100],
            'password_hash'       => ['type' => 'VARCHAR', 'constraint' => 255],
            'role'                => ['type' => 'ENUM', 'constraint' => ['OWNER', 'ANAK_OWNER', 'CUSTOMER']],
            'izin_akses_keuangan' => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 0],
            'izin_lihat_resep'    => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 0],
            'is_active'           => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 1],
            'created_at'          => ['type' => 'DATETIME', 'null' => true],
            'updated_at'          => ['type' => 'DATETIME', 'null' => true],
        ]);
        $f->addKey('id_pengguna', true);
        $f->addUniqueKey('username_email');
        $f->createTable('pengguna', true, $opt);

        // 2 CUSTOMER
        $f->addField($this->pk('id_customer') + $this->fk('id_pengguna') + [
            'no_telepon'    => ['type' => 'VARCHAR', 'constraint' => 20],
            'alamat_kontak' => ['type' => 'TEXT', 'null' => true],
        ]);
        $f->addKey('id_customer', true);
        $f->addUniqueKey('id_pengguna');
        $f->addForeignKey('id_pengguna', 'pengguna', 'id_pengguna', 'CASCADE', 'RESTRICT');
        $f->createTable('customer', true, $opt);

        // 3 PRODUK
        $f->addField($this->pk('id_produk') + [
            'nama_kue'            => ['type' => 'VARCHAR', 'constraint' => 100],
            'kategori'            => ['type' => 'VARCHAR', 'constraint' => 50],
            'harga'               => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'foto_url'            => ['type' => 'VARCHAR', 'constraint' => 255, 'null' => true],
            'deskripsi'           => ['type' => 'TEXT', 'null' => true],
            'status_ketersediaan' => ['type' => 'ENUM', 'constraint' => ['TERSEDIA', 'TIDAK_TERSEDIA'], 'default' => 'TERSEDIA'],
            'created_at'          => ['type' => 'DATETIME', 'null' => true],
            'updated_at'          => ['type' => 'DATETIME', 'null' => true],
        ]);
        $f->addKey('id_produk', true);
        $f->createTable('produk', true, $opt);

        // 4 KERANJANG (satu customer maksimal satu keranjang aktif)
        $f->addField($this->pk('id_keranjang') + $this->fk('id_customer') + [
            'updated_at' => ['type' => 'DATETIME', 'null' => true],
        ]);
        $f->addKey('id_keranjang', true);
        $f->addUniqueKey('id_customer');
        $f->addForeignKey('id_customer', 'customer', 'id_customer', 'CASCADE', 'CASCADE');
        $f->createTable('keranjang', true, $opt);

        // 5 DETAIL_KERANJANG
        $f->addField($this->pk('id_detail_keranjang') + $this->fk('id_keranjang') + $this->fk('id_produk') + [
            'jumlah'   => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true],
            'subtotal' => ['type' => 'DECIMAL', 'constraint' => '12,2'],
        ]);
        $f->addKey('id_detail_keranjang', true);
        $f->addForeignKey('id_keranjang', 'keranjang', 'id_keranjang', 'CASCADE', 'CASCADE');
        $f->addForeignKey('id_produk', 'produk', 'id_produk', 'CASCADE', 'RESTRICT');
        $f->createTable('detail_keranjang', true, $opt);

        // 6 PESANAN
        $f->addField($this->pk('id_pesanan') + $this->fk('id_customer') + [
            'tanggal_pemesanan' => ['type' => 'DATETIME'],
            'tanggal_kebutuhan' => ['type' => 'DATE'],
            'catatan_pesanan'   => ['type' => 'TEXT', 'null' => true],
            'total_transaksi'   => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'status_pesanan'    => ['type' => 'ENUM', 'constraint' => ['MENUNGGU_KONFIRMASI', 'DIBAYAR', 'SIAP_DIPRODUKSI', 'DALAM_PRODUKSI', 'SELESAI'], 'default' => 'MENUNGGU_KONFIRMASI'],
        ]);
        $f->addKey('id_pesanan', true);
        $f->addKey('tanggal_kebutuhan');
        $f->addForeignKey('id_customer', 'customer', 'id_customer', 'CASCADE', 'RESTRICT');
        $f->createTable('pesanan', true, $opt);

        // 7 DETAIL_PESANAN
        $f->addField($this->pk('id_detail_pesanan') + $this->fk('id_pesanan') + $this->fk('id_produk') + [
            'jumlah'                => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true],
            'harga_satuan_saat_pesan' => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'subtotal'              => ['type' => 'DECIMAL', 'constraint' => '12,2'],
        ]);
        $f->addKey('id_detail_pesanan', true);
        $f->addForeignKey('id_pesanan', 'pesanan', 'id_pesanan', 'CASCADE', 'CASCADE');
        $f->addForeignKey('id_produk', 'produk', 'id_produk', 'CASCADE', 'RESTRICT');
        $f->createTable('detail_pesanan', true, $opt);

        // 8 LOG_STATUS_PESANAN (FR-23)
        $f->addField($this->pk('id_log') + $this->fk('id_pesanan') + $this->fk('diubah_oleh') + [
            'status_sebelumnya' => ['type' => 'VARCHAR', 'constraint' => 30, 'null' => true],
            'status_baru'       => ['type' => 'VARCHAR', 'constraint' => 30],
            'waktu_perubahan'   => ['type' => 'DATETIME'],
        ]);
        $f->addKey('id_log', true);
        $f->addForeignKey('id_pesanan', 'pesanan', 'id_pesanan', 'CASCADE', 'CASCADE');
        $f->addForeignKey('diubah_oleh', 'pengguna', 'id_pengguna', 'CASCADE', 'RESTRICT');
        $f->createTable('log_status_pesanan', true, $opt);

        // 9 PRODUKSI (1 pesanan : 0..* catatan produksi)
        $f->addField($this->pk('id_produksi') + $this->fk('id_pesanan') + $this->fk('dikelola_oleh') + [
            'tanggal_produksi_h1'      => ['type' => 'DATE'],
            'hasil_hitung_kue_manual'  => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true, 'null' => true],
            'catatan_kebutuhan_manual' => ['type' => 'TEXT', 'null' => true],
            'status_produksi'          => ['type' => 'ENUM', 'constraint' => ['BELUM_MULAI', 'DALAM_PRODUKSI', 'SELESAI'], 'default' => 'BELUM_MULAI'],
            'is_kerja_harian_aktif'    => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 1],
        ]);
        $f->addKey('id_produksi', true);
        $f->addForeignKey('id_pesanan', 'pesanan', 'id_pesanan', 'CASCADE', 'RESTRICT');
        $f->addForeignKey('dikelola_oleh', 'pengguna', 'id_pengguna', 'CASCADE', 'RESTRICT');
        $f->createTable('produksi', true, $opt);

        // 10 RESEP
        $f->addField($this->pk('id_resep') + $this->fk('id_produk', true) + [
            'nama_resep'         => ['type' => 'VARCHAR', 'constraint' => 100],
            'langkah_pembuatan'  => ['type' => 'TEXT', 'null' => true],
        ]);
        $f->addKey('id_resep', true);
        $f->addUniqueKey('id_produk');
        $f->addForeignKey('id_produk', 'produk', 'id_produk', 'CASCADE', 'SET NULL');
        $f->createTable('resep', true, $opt);

        // 11 STOK_BAHAN
        $f->addField($this->pk('id_bahan') + [
            'nama_bahan'  => ['type' => 'VARCHAR', 'constraint' => 100],
            'jumlah_stok' => ['type' => 'DECIMAL', 'constraint' => '12,2', 'default' => 0],
            'satuan'      => ['type' => 'VARCHAR', 'constraint' => 20],
        ]);
        $f->addKey('id_bahan', true);
        $f->createTable('stok_bahan', true, $opt);

        // 12 DETAIL_RESEP (referensi takaran, tidak memotong stok otomatis)
        $f->addField($this->pk('id_detail_resep') + $this->fk('id_resep') + $this->fk('id_bahan') + [
            'takaran'        => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'satuan_takaran' => ['type' => 'VARCHAR', 'constraint' => 20],
        ]);
        $f->addKey('id_detail_resep', true);
        $f->addForeignKey('id_resep', 'resep', 'id_resep', 'CASCADE', 'CASCADE');
        $f->addForeignKey('id_bahan', 'stok_bahan', 'id_bahan', 'CASCADE', 'RESTRICT');
        $f->createTable('detail_resep', true, $opt);

        // 13 PEMBAYARAN (satu pesanan satu pembayaran lunas)
        $f->addField($this->pk('id_pembayaran') + $this->fk('id_pesanan') + [
            'tanggal_pembayaran' => ['type' => 'DATETIME', 'null' => true],
            'nominal'            => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'metode_pembayaran'  => ['type' => 'VARCHAR', 'constraint' => 50, 'null' => true],
            'status_pembayaran'  => ['type' => 'ENUM', 'constraint' => ['BELUM_LUNAS', 'LUNAS'], 'default' => 'BELUM_LUNAS'],
        ]);
        $f->addKey('id_pembayaran', true);
        $f->addUniqueKey('id_pesanan');
        $f->addForeignKey('id_pesanan', 'pesanan', 'id_pesanan', 'CASCADE', 'RESTRICT');
        $f->createTable('pembayaran', true, $opt);

        // 14 PENGELUARAN
        $f->addField($this->pk('id_pengeluaran') + $this->fk('dicatat_oleh') + [
            'tanggal_pengeluaran' => ['type' => 'DATE'],
            'kategori'            => ['type' => 'VARCHAR', 'constraint' => 50],
            'keterangan'          => ['type' => 'VARCHAR', 'constraint' => 255, 'null' => true],
            'nominal'             => ['type' => 'DECIMAL', 'constraint' => '12,2'],
        ]);
        $f->addKey('id_pengeluaran', true);
        $f->addForeignKey('dicatat_oleh', 'pengguna', 'id_pengguna', 'CASCADE', 'RESTRICT');
        $f->createTable('pengeluaran', true, $opt);

        // Tabel teknis (di luar ERD): sesi login via token, agar logout benar-benar mengakhiri sesi.
        $f->addField($this->pk('id_token') + $this->fk('id_pengguna') + [
            'token_hash' => ['type' => 'CHAR', 'constraint' => 64],
            'expires_at' => ['type' => 'DATETIME'],
            'created_at' => ['type' => 'DATETIME'],
        ]);
        $f->addKey('id_token', true);
        $f->addUniqueKey('token_hash');
        $f->addForeignKey('id_pengguna', 'pengguna', 'id_pengguna', 'CASCADE', 'CASCADE');
        $f->createTable('api_token', true, $opt);
    }

    public function down()
    {
        $this->db->disableForeignKeyChecks();
        foreach ([
            'api_token', 'pengeluaran', 'pembayaran', 'detail_resep', 'stok_bahan', 'resep', 'produksi',
            'log_status_pesanan', 'detail_pesanan', 'pesanan', 'detail_keranjang', 'keranjang',
            'produk', 'customer', 'pengguna',
        ] as $tabel) {
            $this->forge->dropTable($tabel, true);
        }
        $this->db->enableForeignKeyChecks();
    }
}
