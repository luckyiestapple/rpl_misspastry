<?php

namespace App\Models;

use CodeIgniter\Model;

class ApiTokenModel extends Model
{
    protected $table            = 'api_token';
    protected $primaryKey       = 'id_token';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = [
        'id_pengguna',
        'token_hash',
        'expires_at',
        'created_at',
    ];
    protected $useTimestamps = false;
}
