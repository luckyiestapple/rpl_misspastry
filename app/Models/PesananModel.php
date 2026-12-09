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
        'kode_antrian',
        'id_customer',
        'nama_pelanggan_manual',
        'no_telepon_manual',
        'sumber_pesanan',
        'tanggal_pemesanan',
        'tanggal_kebutuhan',
        'nama_kurir',
        'waktu_serah_terima',
        'tanggal_diterima',
        'catatan_pesanan',
        'total_transaksi',
        'status_pesanan',
    ];
    protected $useTimestamps = false;
}
