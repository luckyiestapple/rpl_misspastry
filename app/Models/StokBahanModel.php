<?php

namespace App\Models;

use CodeIgniter\Model;

class StokBahanModel extends Model
{
    protected $table            = 'stok_bahan';
    protected $primaryKey       = 'id_bahan';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'nama_bahan',
        'jumlah_stok',
        'satuan',
    ];
    protected $useTimestamps = false;
}
