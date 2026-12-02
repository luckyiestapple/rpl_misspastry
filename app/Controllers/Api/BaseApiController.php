<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Libraries\AuthContext;
use CodeIgniter\HTTP\ResponseInterface;

abstract class BaseApiController extends BaseController
{
    protected function pengguna(): ?array
    {
        return AuthContext::pengguna();
    }

    /** Body JSON sebagai array; jika bukan JSON, jatuh ke data form. */
    protected function input(): array
    {
        try {
            $json = $this->request->getJSON(true);
        } catch (\Throwable $e) {
            $json = null; // body bukan JSON valid
        }
        return is_array($json) ? $json : (array) $this->request->getPost();
    }

    protected function ok($data = null, string $pesan = 'Berhasil', int $kode = 200): ResponseInterface
    {
        return $this->response->setStatusCode($kode)->setJSON([
            'status' => true, 'message' => $pesan, 'data' => $data,
        ]);
    }

    protected function gagal(string $pesan, int $kode = 400, $errors = null): ResponseInterface
    {
        $body = ['status' => false, 'message' => $pesan];
        if ($errors !== null) {
            $body['errors'] = $errors;
        }
        return $this->response->setStatusCode($kode)->setJSON($body);
    }
}
