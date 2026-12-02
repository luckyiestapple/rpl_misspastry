<?php

namespace App\Models;

use CodeIgniter\Model;

class PesananModel extends Model
{
    protected $table            = 'pesanan';
    protected $primaryKey       = 'id_pesanan';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_customer',
        'tanggal_pemesanan',
        'tanggal_kebutuhan',
        'catatan_pesanan',
        'total_transaksi',
        'status_pesanan',
    ];
    protected $useTimestamps = false;
}
