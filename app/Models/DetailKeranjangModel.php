<?php

namespace App\Models;

use CodeIgniter\Model;

class DetailKeranjangModel extends Model
{
    protected $table            = 'detail_keranjang';
    protected $primaryKey       = 'id_detail_keranjang';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_keranjang',
        'id_produk',
        'jumlah',
        'subtotal',
    ];
    protected $useTimestamps = false;
}
