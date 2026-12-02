<?php

namespace App\Models;

use CodeIgniter\Model;

class DetailResepModel extends Model
{
    protected $table            = 'detail_resep';
    protected $primaryKey       = 'id_detail_resep';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_resep',
        'id_bahan',
        'takaran',
        'satuan_takaran',
    ];
    protected $useTimestamps = false;
}
