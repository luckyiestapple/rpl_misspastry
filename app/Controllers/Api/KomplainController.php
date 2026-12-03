<?php

namespace App\Controllers\Api;

class KomplainController extends BaseApiController
{
    private function ambilCustomer()
    {
        return db_connect()->table('customer')
            ->where('id_pengguna', $this->pengguna()['id_pengguna'])
            ->get()
            ->getRowArray();
    }

    /** GET /api/komplain */
    public function index()
    {
        $user = $this->pengguna();
        $db   = db_connect();

        $builder = $db->table('komplain k')
            ->select('k.*, p.tanggal_kebutuhan, p.tanggal_diterima, u.nama AS nama_customer')
            ->join('pesanan p', 'p.id_pesanan = k.id_pesanan')
            ->join('customer c', 'c.id_customer = k.id_customer')
            ->join('pengguna u', 'u.id_pengguna = c.id_pengguna')
            ->orderBy('k.tanggal_komplain', 'DESC');

        if ($user['role'] === 'CUSTOMER') {
            $customer = $this->ambilCustomer();
            if (! $customer) {
                return $this->gagal('Profil customer tidak ditemukan.', 404);
            }
            $builder->where('k.id_customer', $customer['id_customer']);
        }

        return $this->ok($builder->get()->getResultArray());
    }

    /**
     * POST /api/komplain (Customer, FR-60, FR-61, Subbab 6.8)
     * Hanya diizinkan setelah pesanan Selesai (konfirmasi penerimaan) dan maksimal 1x24 jam setelah tanggal_diterima.
     */
    public function create()
    {
        $user = $this->pengguna();
        if ($user['role'] !== 'CUSTOMER') {
            return $this->gagal('Hanya Customer yang dapat mengajukan komplain.', 403);
        }

        $data  = $this->input();
        $rules = [
            'id_pesanan'         => 'required|is_natural_no_zero',
            'alasan_komplain'    => 'required|max_length[100]',
            'deskripsi_komplain' => 'required|min_length[5]',
            'bukti_foto_url'     => 'permit_empty|max_length[255]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data komplain tidak valid.', 422, $this->validator->getErrors());
        }

        $customer = $this->ambilCustomer();
        if (! $customer) {
            return $this->gagal('Profil customer tidak ditemukan.', 404);
        }

        $db      = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $data['id_pesanan'])->get()->getRowArray();
        if (! $pesanan || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        if ($pesanan['status_pesanan'] !== 'SELESAI' || empty($pesanan['tanggal_diterima'])) {
            return $this->gagal('Komplain hanya dapat diajukan setelah Anda mengonfirmasi penerimaan pesanan.', 422);
        }

        $batasAkhir = strtotime($pesanan['tanggal_diterima']) + 86400; // 1x24 jam
        if (time() > $batasAkhir) {
            return $this->gagal('Batas waktu pengajuan komplain (1x24 jam sejak konfirmasi penerimaan) telah berakhir. Komplain tidak dapat diajukan.', 422);
        }

        $db->table('komplain')->insert([
            'id_pesanan'         => $pesanan['id_pesanan'],
            'id_customer'        => $customer['id_customer'],
            'alasan_komplain'    => $data['alasan_komplain'],
            'deskripsi_komplain' => $data['deskripsi_komplain'],
            'bukti_foto_url'     => $data['bukti_foto_url'] ?? null,
            'status_komplain'    => 'Menunggu',
            'tanggal_komplain'   => date('Y-m-d H:i:s'),
        ]);

        $id   = (int) $db->insertID();
        $baru = $db->table('komplain')->where('id_komplain', $id)->get()->getRowArray();

        return $this->ok($baru, 'Komplain berhasil diajukan', 201);
    }

    /** PUT /api/komplain/{id} (Owner & Anak Owner, FR-69) */
    public function update($id = null)
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Hanya Owner atau Anak Owner yang dapat menindaklanjuti komplain.', 403);
        }

        $db = db_connect();
        if (! $db->table('komplain')->where('id_komplain', $id)->get()->getRowArray()) {
            return $this->gagal('Komplain tidak ditemukan.', 404);
        }

        $data  = $this->input();
        $rules = [
            'status_komplain' => 'required|in_list[Menunggu,Diproses,Selesai,Ditolak]',
            'tanggapan_admin' => 'permit_empty',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data tindak lanjut komplain tidak valid.', 422, $this->validator->getErrors());
        }

        $db->table('komplain')->where('id_komplain', $id)->update([
            'status_komplain' => $data['status_komplain'],
            'tanggapan_admin' => $data['tanggapan_admin'] ?? null,
        ]);

        return $this->ok(null, 'Status penanganan komplain diperbarui');
    }
}

