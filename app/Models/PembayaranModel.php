<?php

namespace App\Models;

use CodeIgniter\Model;

class PembayaranModel extends Model
{
    protected $table            = 'pembayaran';
    protected $primaryKey       = 'id_pembayaran';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_pesanan',
        'tanggal_pembayaran',
        'nominal',
        'metode_pembayaran',
        'status_pembayaran',
    ];
    protected $useTimestamps = false;
}
