<?php

namespace App\Filters;

use App\Libraries\AuthContext;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Lapis kedua: pembatasan berdasarkan role.
 * Pemakaian di route:  'filter' => 'role:OWNER'  atau  'role:OWNER,ANAK_OWNER'
 */
class RoleFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        $pengguna = AuthContext::pengguna();
        $diizinkan = $arguments ?? [];

        if (! $pengguna || ! in_array($pengguna['role'], $diizinkan, true)) {
            return service('response')->setStatusCode(403)->setJSON([
                'status'  => false,
                'message' => 'Akses ditolak. Peran Anda tidak berhak mengakses fitur ini.',
            ]);
        }
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
    }
}
