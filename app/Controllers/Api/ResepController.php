<?php

namespace App\Controllers\Api;

class ResepController extends BaseApiController
{
    private function bolehLihatResep(): bool
    {
        $user = $this->pengguna();
        if ($user['role'] === 'OWNER') {
            return true;
        }
        return $user['role'] === 'ANAK_OWNER' && (int) ($user['izin_lihat_resep'] ?? 0) === 1;
    }

    /** GET /api/resep */
    public function index()
    {
        if (! $this->bolehLihatResep()) {
            return $this->gagal('Anda tidak memiliki izin melihat resep.', 403);
        }

        $db   = db_connect();
        $data = $db->table('resep r')
            ->select('r.id_resep, r.id_produk, r.nama_resep, r.hasil_jadi, r.satuan_hasil, r.langkah_pembuatan, p.nama_kue, p.kategori, p.harga, p.status_ketersediaan')
            ->join('produk p', 'p.id_produk = r.id_produk', 'left')
            ->orderBy('r.nama_resep', 'ASC')
            ->get()
            ->getResultArray();

        if (empty($data)) {
            return $this->ok([]);
        }

        $resepIds = array_column($data, 'id_resep');
        $allBahan = $db->table('detail_resep dr')
            ->select('dr.id_detail_resep, dr.id_resep, dr.id_bahan, dr.takaran, dr.satuan_takaran, sb.nama_bahan, sb.jumlah_stok, sb.satuan AS satuan_stok')
            ->join('stok_bahan sb', 'sb.id_bahan = dr.id_bahan')
            ->whereIn('dr.id_resep', $resepIds)
            ->orderBy('dr.id_detail_resep', 'ASC')
            ->get()
            ->getResultArray();

        $bahanByResep = [];
        foreach ($allBahan as $b) {
            $bahanByResep[$b['id_resep']][] = $b;
        }

        foreach ($data as &$resep) {
            $resep['bahan'] = $bahanByResep[$resep['id_resep']] ?? [];
        }

        return $this->ok($data);
    }

    /** GET /api/resep/{id} */
    public function show($id = null)
    {
        if (! $this->bolehLihatResep()) {
            return $this->gagal('Anda tidak memiliki izin melihat resep.', 403);
        }

        $db    = db_connect();
        $resep = $db->table('resep r')
            ->select('r.id_resep, r.id_produk, r.nama_resep, r.hasil_jadi, r.satuan_hasil, r.langkah_pembuatan, p.nama_kue, p.kategori, p.harga, p.status_ketersediaan')
            ->join('produk p', 'p.id_produk = r.id_produk', 'left')
            ->where('r.id_resep', $id)
            ->get()
            ->getRowArray();

        if (! $resep) {
            return $this->gagal('Resep tidak ditemukan.', 404);
        }

        $resep['bahan'] = $db->table('detail_resep dr')
            ->select('dr.id_detail_resep, dr.id_resep, dr.id_bahan, dr.takaran, dr.satuan_takaran, sb.nama_bahan, sb.jumlah_stok, sb.satuan AS satuan_stok')
            ->join('stok_bahan sb', 'sb.id_bahan = dr.id_bahan')
            ->where('dr.id_resep', $id)
            ->orderBy('dr.id_detail_resep', 'ASC')
            ->get()
            ->getResultArray();

        return $this->ok($resep);
    }

    /**
     * POST /api/resep (Khusus OWNER)
     * Contoh JSON:
     * {
     *   "id_produk": 2,
     *   "nama_resep": "Resep Bolu Pandan",
     *   "langkah_pembuatan": "Kocok telur dan gula, masukkan tepung...",
     *   "bahan": [{"id_bahan": 1, "takaran": 0.4, "satuan_takaran": "kg"}]
     * }
     */
    public function create()
    {
        if ($this->pengguna()['role'] !== 'OWNER') {
            return $this->gagal('Hanya Owner yang dapat menambah resep.', 403);
        }

        $data = $this->input();
        $rules = [
            'id_produk'         => 'permit_empty|is_natural_no_zero',
            'nama_resep'        => 'required|max_length[100]',
            'hasil_jadi'        => 'permit_empty|decimal|greater_than[0]',
            'satuan_hasil'      => 'permit_empty|max_length[50]',
            'langkah_pembuatan' => 'permit_empty',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data resep tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        if (! empty($data['id_produk'])) {
            $sudahAda = $db->table('resep')->where('id_produk', $data['id_produk'])->get()->getRowArray();
            if ($sudahAda) {
                return $this->gagal('Produk ini sudah memiliki resep.', 422);
            }
        }

        $db->transStart();
        $db->table('resep')->insert([
            'id_produk'         => $data['id_produk'] ?? null,
            'nama_resep'        => $data['nama_resep'],
            'hasil_jadi'        => $data['hasil_jadi'] ?? 1,
            'satuan_hasil'      => $data['satuan_hasil'] ?? 'Pcs',
            'langkah_pembuatan' => $data['langkah_pembuatan'] ?? null,
        ]);
        $idResep = (int) $db->insertID();

        if (! empty($data['bahan']) && is_array($data['bahan'])) {
            foreach ($data['bahan'] as $b) {
                if (! empty($b['id_bahan']) && isset($b['takaran']) && ! empty($b['satuan_takaran'])) {
                    $db->table('detail_resep')->insert([
                        'id_resep'       => $idResep,
                        'id_bahan'       => $b['id_bahan'],
                        'takaran'        => $b['takaran'],
                        'satuan_takaran' => $b['satuan_takaran'],
                    ]);
                }
            }
        }
        $db->transComplete();

        return $this->ok(['id_resep' => $idResep], 'Resep berhasil disimpan', 201);
    }

    /** PUT /api/resep/{id} (Khusus OWNER) */
    public function update($id = null)
    {
        if ($this->pengguna()['role'] !== 'OWNER') {
            return $this->gagal('Hanya Owner yang dapat mengubah resep.', 403);
        }

        $db = db_connect();
        if (! $db->table('resep')->where('id_resep', $id)->get()->getRowArray()) {
            return $this->gagal('Resep tidak ditemukan.', 404);
        }

        $data = $this->input();
        $rules = [
            'id_produk'         => 'permit_empty|is_natural_no_zero',
            'nama_resep'        => 'required|max_length[100]',
            'hasil_jadi'        => 'permit_empty|decimal|greater_than[0]',
            'satuan_hasil'      => 'permit_empty|max_length[50]',
            'langkah_pembuatan' => 'permit_empty',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data resep tidak valid.', 422, $this->validator->getErrors());
        }

        $db->transStart();
        $db->table('resep')->where('id_resep', $id)->update([
            'id_produk'         => $data['id_produk'] ?? null,
            'nama_resep'        => $data['nama_resep'],
            'hasil_jadi'        => $data['hasil_jadi'] ?? 1,
            'satuan_hasil'      => $data['satuan_hasil'] ?? 'Pcs',
            'langkah_pembuatan' => $data['langkah_pembuatan'] ?? null,
        ]);

        if (isset($data['bahan']) && is_array($data['bahan'])) {
            $db->table('detail_resep')->where('id_resep', $id)->delete();
            foreach ($data['bahan'] as $b) {
                if (! empty($b['id_bahan']) && isset($b['takaran']) && ! empty($b['satuan_takaran'])) {
                    $db->table('detail_resep')->insert([
                        'id_resep'       => $id,
                        'id_bahan'       => $b['id_bahan'],
                        'takaran'        => $b['takaran'],
                        'satuan_takaran' => $b['satuan_takaran'],
                    ]);
                }
            }
        }
        $db->transComplete();

        return $this->ok(null, 'Resep berhasil diperbarui');
    }

    /** DELETE /api/resep/{id} (Khusus OWNER) */
    public function delete($id = null)
    {
        if ($this->pengguna()['role'] !== 'OWNER') {
            return $this->gagal('Hanya Owner yang dapat menghapus resep.', 403);
        }

        $db = db_connect();
        if (! $db->table('resep')->where('id_resep', $id)->get()->getRowArray()) {
            return $this->gagal('Resep tidak ditemukan.', 404);
        }

        $db->table('resep')->where('id_resep', $id)->delete();
        return $this->ok(null, 'Resep berhasil dihapus');
    }
}