<?php

namespace App\Controllers\Api;

class PesananController extends BaseApiController
{
    private function ambilCustomer()
    {
        $db = db_connect();
        return $db->table('customer')
            ->where('id_pengguna', $this->pengguna()['id_pengguna'])
            ->get()
            ->getRowArray();
    }

    /**
     * GET /api/pesanan
     * Customer melihat pesanannya sendiri; Owner & Anak Owner melihat semua pesanan.
     */
    public function index()
    {
        $user = $this->pengguna();
        $db   = db_connect();

        $builder = $db->table('pesanan p')
            ->select('p.*, u.nama AS nama_customer, c.no_telepon, c.alamat_kontak, pb.status_pembayaran, pb.metode_pembayaran')
            ->join('customer c', 'c.id_customer = p.id_customer')
            ->join('pengguna u', 'u.id_pengguna = c.id_pengguna')
            ->join('pembayaran pb', 'pb.id_pesanan = p.id_pesanan', 'left')
            ->orderBy('p.tanggal_pemesanan', 'DESC');

        if ($user['role'] === 'CUSTOMER') {
            $customer = $this->ambilCustomer();
            if (! $customer) {
                return $this->gagal('Profil customer tidak ditemukan.', 404);
            }
            $builder->where('p.id_customer', $customer['id_customer']);
        }

        return $this->ok($builder->get()->getResultArray());
    }

    /**
     * GET /api/pesanan/{id}
     * Detail pesanan beserta daftar kue, info pembayaran, dan riwayat status.
     */
    public function show($id = null)
    {
        $user = $this->pengguna();
        $db   = db_connect();

        $pesanan = $db->table('pesanan p')
            ->select('p.*, u.nama AS nama_customer, c.no_telepon, c.alamat_kontak')
            ->join('customer c', 'c.id_customer = p.id_customer')
            ->join('pengguna u', 'u.id_pengguna = c.id_pengguna')
            ->where('p.id_pesanan', $id)
            ->get()
            ->getRowArray();

        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        if ($user['role'] === 'CUSTOMER') {
            $customer = $this->ambilCustomer();
            if (! $customer || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
                return $this->gagal('Anda tidak memiliki akses ke pesanan ini.', 403);
            }
        }

        $items = $db->table('detail_pesanan dp')
            ->select('dp.*, pr.nama_kue, pr.kategori, pr.foto_url')
            ->join('produk pr', 'pr.id_produk = dp.id_produk')
            ->where('dp.id_pesanan', $id)
            ->get()
            ->getResultArray();

        $pembayaran = $db->table('pembayaran')
            ->where('id_pesanan', $id)
            ->get()
            ->getRowArray();

        $logStatus = $db->table('log_status_pesanan l')
            ->select('l.*, u.nama AS diubah_oleh_nama')
            ->join('pengguna u', 'u.id_pengguna = l.diubah_oleh')
            ->where('l.id_pesanan', $id)
            ->orderBy('l.waktu_perubahan', 'ASC')
            ->get()
            ->getResultArray();

        $pesanan['items']      = $items;
        $pesanan['pembayaran'] = $pembayaran;
        $pesanan['log_status'] = $logStatus;

        return $this->ok($pesanan);
    }

    /**
     * POST /api/pesanan/checkout
     * Customer melakukan checkout dari isi keranjang aktif menjadi pesanan baru.
     */
    public function checkout()
    {
        $user = $this->pengguna();
        if ($user['role'] !== 'CUSTOMER') {
            return $this->gagal('Hanya Customer yang dapat membuat pesanan.', 403);
        }

        $data = $this->input();
        $rules = [
            'tanggal_kebutuhan' => 'required|valid_date[Y-m-d]',
            'catatan_pesanan'   => 'permit_empty',
            'metode_pembayaran' => 'permit_empty|max_length[50]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data checkout tidak valid.', 422, $this->validator->getErrors());
        }

        $customer = $this->ambilCustomer();
        if (! $customer) {
            return $this->gagal('Profil customer tidak ditemukan.', 404);
        }

        $db = db_connect();
        $keranjang = $db->table('keranjang')
            ->where('id_customer', $customer['id_customer'])
            ->get()
            ->getRowArray();

        if (! $keranjang) {
            return $this->gagal('Keranjang belanja masih kosong.', 400);
        }

        $items = $db->table('detail_keranjang dk')
            ->select('dk.*, p.harga, p.nama_kue, p.status_ketersediaan')
            ->join('produk p', 'p.id_produk = dk.id_produk')
            ->where('dk.id_keranjang', $keranjang['id_keranjang'])
            ->get()
            ->getResultArray();

        if (empty($items)) {
            return $this->gagal('Keranjang belanja masih kosong.', 400);
        }

        $totalTransaksi = 0;
        foreach ($items as $item) {
            if ($item['status_ketersediaan'] !== 'TERSEDIA') {
                return $this->gagal("Produk '{$item['nama_kue']}' sedang tidak tersedia.", 400);
            }
            $totalTransaksi += (float) $item['harga'] * (int) $item['jumlah'];
        }

        $sekarang = date('Y-m-d H:i:s');
        $db->transStart();

        $db->table('pesanan')->insert([
            'id_customer'       => $customer['id_customer'],
            'tanggal_pemesanan' => $sekarang,
            'tanggal_kebutuhan' => $data['tanggal_kebutuhan'],
            'catatan_pesanan'   => $data['catatan_pesanan'] ?? null,
            'total_transaksi'   => $totalTransaksi,
            'status_pesanan'    => 'MENUNGGU_KONFIRMASI',
        ]);
        $idPesanan = (int) $db->insertID();

        foreach ($items as $item) {
            $hargaSatuan = (float) $item['harga'];
            $jumlah      = (int) $item['jumlah'];
            $db->table('detail_pesanan')->insert([
                'id_pesanan'              => $idPesanan,
                'id_produk'               => $item['id_produk'],
                'jumlah'                  => $jumlah,
                'harga_satuan_saat_pesan' => $hargaSatuan,
                'subtotal'                => $hargaSatuan * $jumlah,
            ]);
        }

        // Buat tagihan pembayaran awal (BELUM_LUNAS)
        $db->table('pembayaran')->insert([
            'id_pesanan'        => $idPesanan,
            'tanggal_pembayaran'=> null,
            'nominal'           => $totalTransaksi,
            'metode_pembayaran' => $data['metode_pembayaran'] ?? 'TRANSFER',
            'status_pembayaran' => 'BELUM_LUNAS',
        ]);

        // Catat log status awal
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $idPesanan,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => null,
            'status_baru'       => 'MENUNGGU_KONFIRMASI',
            'waktu_perubahan'   => $sekarang,
        ]);

        // Kosongkan keranjang setelah checkout
        $db->table('detail_keranjang')->where('id_keranjang', $keranjang['id_keranjang'])->delete();

        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->gagal('Gagal memproses pesanan.', 500);
        }

        return $this->ok(['id_pesanan' => $idPesanan, 'total_transaksi' => $totalTransaksi], 'Pesanan berhasil dibuat', 201);
    }

    /**
     * PUT /api/pesanan/{id}/status
     * Owner & Anak Owner mengubah status pesanan sekaligus mencatat log perubahan.
     */
    public function ubahStatus($id = null)
    {
        $user = $this->pengguna();
        if ($user['role'] === 'CUSTOMER') {
            return $this->gagal('Customer tidak dapat mengubah status pesanan.', 403);
        }

        $data = $this->input();
        $rules = [
            'status_pesanan' => 'required|in_list[MENUNGGU_KONFIRMASI,DIBAYAR,SIAP_DIPRODUKSI,DALAM_PRODUKSI,SELESAI]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Status pesanan tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $statusLama = $pesanan['status_pesanan'];
        $statusBaru = $data['status_pesanan'];

        $db->transStart();

        $db->table('pesanan')
            ->where('id_pesanan', $id)
            ->update(['status_pesanan' => $statusBaru]);

        // Jika status pesanan diubah menjadi DIBAYAR, otomatis tandai pembayaran LUNAS
        if ($statusBaru === 'DIBAYAR') {
            $db->table('pembayaran')
                ->where('id_pesanan', $id)
                ->update([
                    'status_pembayaran'  => 'LUNAS',
                    'tanggal_pembayaran' => date('Y-m-d H:i:s'),
                ]);
        }

        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $id,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => $statusLama,
            'status_baru'       => $statusBaru,
            'waktu_perubahan'   => date('Y-m-d H:i:s'),
        ]);

        $db->transComplete();

        return $this->ok(null, 'Status pesanan berhasil diperbarui');
    }

    /**
     * POST /api/pesanan/{id}/bayar
     * Customer atau Owner mengonfirmasi/mencatat pembayaran pesanan.
     */
    public function bayar($id = null)
    {
        $user = $this->pengguna();
        $data = $this->input();
        $rules = [
            'metode_pembayaran' => 'required|max_length[50]',
            'nominal'           => 'permit_empty|decimal|greater_than[0]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data pembayaran tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        if ($user['role'] === 'CUSTOMER') {
            $customer = $this->ambilCustomer();
            if (! $customer || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
                return $this->gagal('Anda tidak memiliki akses ke pesanan ini.', 403);
            }
        }

        $pembayaran = $db->table('pembayaran')->where('id_pesanan', $id)->get()->getRowArray();
        $sekarang   = date('Y-m-d H:i:s');
        $nominal    = $data['nominal'] ?? $pesanan['total_transaksi'];

        $db->transStart();

        if ($pembayaran) {
            $db->table('pembayaran')
                ->where('id_pesanan', $id)
                ->update([
                    'tanggal_pembayaran' => $sekarang,
                    'nominal'            => $nominal,
                    'metode_pembayaran'  => $data['metode_pembayaran'],
                    'status_pembayaran'  => 'LUNAS',
                ]);
        } else {
            $db->table('pembayaran')->insert([
                'id_pesanan'         => $id,
                'tanggal_pembayaran' => $sekarang,
                'nominal'            => $nominal,
                'metode_pembayaran'  => $data['metode_pembayaran'],
                'status_pembayaran'  => 'LUNAS',
            ]);
        }

        if ($pesanan['status_pesanan'] === 'MENUNGGU_KONFIRMASI') {
            $db->table('pesanan')->where('id_pesanan', $id)->update(['status_pesanan' => 'DIBAYAR']);
            $db->table('log_status_pesanan')->insert([
                'id_pesanan'        => $id,
                'diubah_oleh'       => $user['id_pengguna'],
                'status_sebelumnya' => 'MENUNGGU_KONFIRMASI',
                'status_baru'       => 'DIBAYAR',
                'waktu_perubahan'   => $sekarang,
            ]);
        }

        $db->transComplete();

        return $this->ok(null, 'Pembayaran berhasil dicatat');
    }
}