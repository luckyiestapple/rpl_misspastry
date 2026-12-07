<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class TambahKodeAntrianPesanan extends Migration
{
    public function up()
    {
        if (! $this->db->fieldExists('kode_antrian', 'pesanan')) {
            $this->forge->addColumn('pesanan', [
                'kode_antrian' => [
                    'type'       => 'VARCHAR',
                    'constraint' => 20,
                    'null'       => true,
                    'after'      => 'id_pesanan',
                ],
            ]);
            $this->db->query('ALTER TABLE pesanan ADD UNIQUE KEY uniq_pesanan_kode_antrian (kode_antrian)');
        }
    }

    public function down()
    {
        if ($this->db->fieldExists('kode_antrian', 'pesanan')) {
            $this->db->query('ALTER TABLE pesanan DROP INDEX uniq_pesanan_kode_antrian');
            $this->forge->dropColumn('pesanan', 'kode_antrian');
        }
    }
}
