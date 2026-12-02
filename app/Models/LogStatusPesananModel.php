<?php

namespace App\Models;

use CodeIgniter\Model;

class LogStatusPesananModel extends Model
{
    protected $table            = 'log_status_pesanan';
    protected $primaryKey       = 'id_log';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_pesanan',
        'diubah_oleh',
        'status_sebelumnya',
        'status_baru',
        'waktu_perubahan',
    ];
    protected $useTimestamps = false;
}
