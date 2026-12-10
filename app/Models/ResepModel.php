<?php

namespace App\Models;

use CodeIgniter\Model;

class ResepModel extends Model
{
    protected $table            = 'resep';
    protected $primaryKey       = 'id_resep';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_produk',
        'nama_resep',
        'hasil_jadi',
        'satuan_hasil',
        'langkah_pembuatan',
    ];
    protected $useTimestamps = false;
}
