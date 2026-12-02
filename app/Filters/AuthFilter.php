<?php

namespace App\Filters;

use App\Libraries\AuthContext;
use App\Models\ApiTokenModel;
use App\Models\PenggunaModel;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Lapis pertama: memastikan ada token Bearer yang valid dan belum kedaluwarsa,
 * serta akun masih aktif (is_active). Keputusan akses diambil di server,
 * bukan hanya di tampilan aplikasi (NFR-02, NFR-03).
 */
class AuthFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        $header = $request->getHeaderLine('Authorization');
        if (! preg_match('/^Bearer\s+(\S+)$/i', $header, $m)) {
            return $this->tolak('Token tidak ditemukan. Silakan login.');
        }

        $hash  = hash('sha256', $m[1]);
        $token = (new ApiTokenModel())
            ->where('token_hash', $hash)
            ->where('expires_at >', date('Y-m-d H:i:s'))
            ->first();
        if (! $token) {
            return $this->tolak('Sesi tidak valid atau sudah berakhir. Silakan login kembali.');
        }

        $pengguna = (new PenggunaModel())->find($token['id_pengguna']);
        if (! $pengguna || (int) $pengguna['is_active'] !== 1) {
            return $this->tolak('Akun tidak aktif.');
        }
        unset($pengguna['password_hash']);

        AuthContext::set($pengguna, (int) $token['id_token']);
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
    }

    private function tolak(string $pesan)
    {
        return service('response')->setStatusCode(401)->setJSON(['status' => false, 'message' => $pesan]);
    }
}
