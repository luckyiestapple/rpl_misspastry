<?php

namespace App\Controllers\Api;

use App\Libraries\AuthContext;
use App\Models\ApiTokenModel;
use App\Models\CustomerModel;
use App\Models\PenggunaModel;

class AuthController extends BaseApiController
{
    /** SD-02 Registrasi: validasi data, cek username/email, simpan akun role CUSTOMER. */
    public function register()
    {
        $data = $this->input();
        $rules = [
            'nama'           => 'required|max_length[100]',
            'username_email' => 'required|max_length[100]|is_unique[pengguna.username_email]',
            'password'       => 'required|min_length[8]|max_length[72]',
            'no_telepon'     => 'required|max_length[20]',
            'alamat_kontak'  => 'permit_empty|max_length[500]',
        ];
        $pesan = ['username_email' => ['is_unique' => 'Username/email sudah digunakan.']];

        if (! $this->validateData($data, $rules, $pesan)) {
            return $this->gagal('Data registrasi tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $db->transStart();
        $idPengguna = (new PenggunaModel())->insert([
            'nama'           => $data['nama'],
            'username_email' => $data['username_email'],
            'password_hash'  => password_hash($data['password'], PASSWORD_DEFAULT),
            'role'           => 'CUSTOMER',   // registrasi publik selalu CUSTOMER
            'is_active'      => 1,
        ]);
        (new CustomerModel())->insert([
            'id_pengguna'   => $idPengguna,
            'no_telepon'    => $data['no_telepon'],
            'alamat_kontak' => $data['alamat_kontak'] ?? null,
        ]);
        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->gagal('Registrasi gagal disimpan.', 500);
        }
        return $this->ok(['id_pengguna' => $idPengguna], 'Registrasi berhasil. Silakan login.', 201);
    }

    /** SD-01 Login: validasi akun, ambil role, buat sesi (token). */
    public function login()
    {
        $data = $this->input();
        if (! $this->validateData($data, [
            'username_email' => 'required',
            'password'       => 'required',
        ])) {
            return $this->gagal('Username/email dan password wajib diisi.', 422, $this->validator->getErrors());
        }

        $pengguna = (new PenggunaModel())->where('username_email', $data['username_email'])->first();

        // Pesan sengaja sama untuk akun tidak ada / password salah.
        if (! $pengguna || ! password_verify($data['password'], $pengguna['password_hash'])) {
            return $this->gagal('Username/email atau password salah.', 401);
        }
        if ((int) $pengguna['is_active'] !== 1) {
            return $this->gagal('Akun tidak aktif.', 403);
        }

        $tokenPolos = bin2hex(random_bytes(32));
        $jam        = (int) (env('app.tokenTtlHours') ?: 12);
        (new ApiTokenModel())->insert([
            'id_pengguna' => $pengguna['id_pengguna'],
            'token_hash'  => hash('sha256', $tokenPolos),
            'expires_at'  => date('Y-m-d H:i:s', time() + $jam * 3600),
            'created_at'  => date('Y-m-d H:i:s'),
        ]);

        return $this->ok([
            'token'    => $tokenPolos,
            'pengguna' => $this->ringkas($pengguna),
        ], 'Login berhasil');
    }

    /** SD-12 Logout: akhiri sesi dengan menghapus token yang dipakai. */
    public function logout()
    {
        $idToken = AuthContext::idToken();
        if ($idToken) {
            (new ApiTokenModel())->delete($idToken);
        }
        return $this->ok(null, 'Logout berhasil. Sesi berakhir.');
    }

    public function me()
    {
        return $this->ok($this->ringkas($this->pengguna()));
    }

    private function ringkas(array $p): array
    {
        return [
            'id_pengguna'         => (int) $p['id_pengguna'],
            'nama'                => $p['nama'],
            'username_email'      => $p['username_email'],
            'role'                => $p['role'],
            'izin_akses_keuangan' => (bool) $p['izin_akses_keuangan'],
            'izin_lihat_resep'    => (bool) $p['izin_lihat_resep'],
        ];
    }
}
