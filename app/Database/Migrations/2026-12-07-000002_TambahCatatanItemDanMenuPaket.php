<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class TambahCatatanItemDanMenuPaket extends Migration
{
    public function up()
    {
        if (! $this->db->fieldExists('catatan_item', 'detail_keranjang')) {
            $this->forge->addColumn('detail_keranjang', [
                'catatan_item' => [
                    'type'  => 'TEXT',
                    'null'  => true,
                    'after' => 'subtotal',
                ],
            ]);
        }

        if (! $this->db->fieldExists('catatan_item', 'detail_pesanan')) {
            $this->forge->addColumn('detail_pesanan', [
                'catatan_item' => [
                    'type'  => 'TEXT',
                    'null'  => true,
                    'after' => 'subtotal',
                ],
            ]);
        }
    }

    public function down()
    {
        if ($this->db->fieldExists('catatan_item', 'detail_keranjang')) {
            $this->forge->dropColumn('detail_keranjang', 'catatan_item');
        }
        if ($this->db->fieldExists('catatan_item', 'detail_pesanan')) {
            $this->forge->dropColumn('detail_pesanan', 'catatan_item');
        }
    }
}
