<?php

namespace App\Models;

use CodeIgniter\Model;

class ProduksiModel extends Model
{
    protected $table            = 'produksi';
    protected $primaryKey       = 'id_produksi';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_pesanan',
        'dikelola_oleh',
        'tanggal_produksi_h1',
        'hasil_hitung_kue_manual',
        'catatan_kebutuhan_manual',
        'status_produksi',
        'is_kerja_harian_aktif',
    ];
    protected $useTimestamps = false;
}
