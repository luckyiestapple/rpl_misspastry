<?php

namespace App\Controllers\Api;

use App\Libraries\CatalogService;
use App\Libraries\ProduksiService;

class PesananController extends BaseApiController
{
    private const STATUS_VALID = [
        'PESANAN_DITERIMA',
        'MENUNGGU_PRODUKSI',
        'DALAM_PRODUKSI',
        'PESANAN_SIAP',
        'KURIR_DIPESAN',
        'DALAM_PENGIRIMAN',
        'SELESAI',
    ];

    private function ambilCustomer()
    {
        return db_connect()->table('customer')
            ->where('id_pengguna', $this->pengguna()['id_pengguna'])
            ->get()
            ->getRowArray();
    }

    private function normalisasiKodeAntrian(string $kode): string
    {
        $clean = strtoupper(trim($kode));
        if ($clean === '') {
            return '';
        }
        if (ctype_digit($clean)) {
            return ProduksiService::formatKodeAntrian((int) $clean);
        }
        if (str_starts_with($clean, 'ORD-')) {
            $num = substr($clean, 4);
            if (ctype_digit($num)) {
                return ProduksiService::formatKodeAntrian((int) $num);
            }
        }
        return $clean;
    }

    private function isiKodeAntrianJikaPerlu($db, array &$order): void
    {
        if (empty($order['kode_antrian']) && ! empty($order['id_pesanan'])) {
            $kode = ProduksiService::formatKodeAntrian((int) $order['id_pesanan']);
            $db->table('pesanan')->where('id_pesanan', $order['id_pesanan'])->update(['kode_antrian' => $kode]);
            $order['kode_antrian'] = $kode;
        }
        $order['nama_driver'] = $order['nama_kurir'] ?? null;
    }

    private function ensureBuktiPembayaranColumn($db): void
    {
        if (! $db->fieldExists('bukti_pembayaran', 'pembayaran')) {
            $db->query('ALTER TABLE `pembayaran` ADD COLUMN `bukti_pembayaran` VARCHAR(255) NULL AFTER `metode_pembayaran`');
        }
    }

    /** GET /api/pesanan/bukti-pembayaran/{namaFile} — menyajikan screenshot bukti pembayaran dengan header CORS */
    public function buktiPembayaran($namaFile = null)
    {
        $aman = basename((string) $namaFile);
        if ($aman === '' || ! preg_match('/^[a-zA-Z0-9._-]+$/', $aman)) {
            return $this->response->setStatusCode(404);
        }

        $path = FCPATH . 'uploads' . DIRECTORY_SEPARATOR . 'bukti_pembayaran' . DIRECTORY_SEPARATOR . $aman;
        if (! is_file($path)) {
            return $this->response->setStatusCode(404);
        }

        $mime = mime_content_type($path) ?: 'image/png';
        return $this->response
            ->setHeader('Content-Type', $mime)
            ->setHeader('Cache-Control', 'public, max-age=86400')
            ->setBody((string) file_get_contents($path));
    }

    /**
     * GET /api/pesanan
     * Customer melihat pesanannya sendiri; Owner & Anak Owner melihat semua pesanan (termasuk pesanan manual).
     */
    public function index()
    {
        $user = $this->pengguna();
        $db   = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        $this->ensureBuktiPembayaranColumn($db);

        $builder = $db->table('pesanan p')
            ->select("p.*, COALESCE(u.nama, p.nama_pelanggan_manual, 'Pelanggan') AS nama_customer, COALESCE(c.no_telepon, p.no_telepon_manual, '-') AS no_telepon, c.alamat_kontak, pb.status_pembayaran, pb.metode_pembayaran, pb.bukti_pembayaran, pb.tanggal_pembayaran")
            ->join('customer c', 'c.id_customer = p.id_customer', 'left')
            ->join('pengguna u', 'u.id_pengguna = c.id_pengguna', 'left')
            ->join('pembayaran pb', 'pb.id_pesanan = p.id_pesanan', 'left')
            ->orderBy('p.tanggal_pemesanan', 'DESC');

        if ($user['role'] === 'CUSTOMER') {
            $customer = $this->ambilCustomer();
            if (! $customer) {
                return $this->gagal('Profil customer tidak ditemukan.', 404);
            }
            $builder->where('p.id_customer', $customer['id_customer']);
        }

        $orders = $builder->get()->getResultArray();
        if (empty($orders)) {
            return $this->ok([]);
        }

        $orderIds = array_column($orders, 'id_pesanan');
        $allItems = $db->table('detail_pesanan dp')
            ->select('dp.*, pr.nama_kue, pr.kategori')
            ->join('produk pr', 'pr.id_produk = dp.id_produk')
            ->whereIn('dp.id_pesanan', $orderIds)
            ->get()
            ->getResultArray();

        $itemsByOrder = [];
        foreach ($allItems as $item) {
            $itemsByOrder[$item['id_pesanan']][] = $item;
        }

        foreach ($orders as &$order) {
            $this->isiKodeAntrianJikaPerlu($db, $order);
            $order['items'] = $itemsByOrder[$order['id_pesanan']] ?? [];
        }

        return $this->ok($orders);
    }

    /**
     * GET /api/pesanan/{id}
     * Detail pesanan beserta daftar kue, info pembayaran, dan riwayat status (FR-20, FR-68).
     */
    public function show($id = null)
    {
        $user = $this->pengguna();
        $db   = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        $this->ensureBuktiPembayaranColumn($db);

        $pesanan = $db->table('pesanan p')
            ->select("p.*, COALESCE(u.nama, p.nama_pelanggan_manual, 'Pelanggan') AS nama_customer, COALESCE(c.no_telepon, p.no_telepon_manual, '-') AS no_telepon, c.alamat_kontak")
            ->join('customer c', 'c.id_customer = p.id_customer', 'left')
            ->join('pengguna u', 'u.id_pengguna = c.id_pengguna', 'left')
            ->where('p.id_pesanan', $id)
            ->get()
            ->getRowArray();

        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $this->isiKodeAntrianJikaPerlu($db, $pesanan);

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
     * POST /api/pesanan/checkout (Customer)
     */
    public function checkout()
    {
        $user = $this->pengguna();
        if ($user['role'] !== 'CUSTOMER') {
            return $this->gagal('Hanya Customer yang dapat melakukan checkout.', 403);
        }

        $data = $this->input();
        $rules = [
            'tanggal_kebutuhan' => 'required|valid_date[Y-m-d]',
            'catatan_pesanan'   => 'permit_empty',
            'metode_pembayaran' => 'permit_empty|max_length[50]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data checkout tidak valid. Tanggal kebutuhan wajib diisi.', 422, $this->validator->getErrors());
        }

        $customer = $this->ambilCustomer();
        if (! $customer) {
            return $this->gagal('Profil customer tidak ditemukan.', 404);
        }

        $db = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        CatalogService::ensureCatatanItemColumns($db);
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
        $ringkasanPilihan = [];
        foreach ($items as $item) {
            if ($item['status_ketersediaan'] !== 'TERSEDIA') {
                return $this->gagal("Produk '{$item['nama_kue']}' sedang tidak tersedia.", 400);
            }
            $totalTransaksi += (float) $item['harga'] * (int) $item['jumlah'];
            $catItem = trim((string) ($item['catatan_item'] ?? ''));
            if ($catItem !== '') {
                $ringkasanPilihan[] = "{$item['nama_kue']} ({$item['jumlah']}x): {$catItem}";
            }
        }

        $catatanPesanan = trim((string) ($data['catatan_pesanan'] ?? ''));
        if (! empty($ringkasanPilihan)) {
            $pilihanStr = implode(' | ', $ringkasanPilihan);
            $catatanPesanan = $catatanPesanan !== '' ? "{$catatanPesanan} • {$pilihanStr}" : $pilihanStr;
        }

        $sekarang = date('Y-m-d H:i:s');
        $db->transStart();

        $db->table('pesanan')->insert([
            'id_customer'       => $customer['id_customer'],
            'sumber_pesanan'    => 'Aplikasi',
            'tanggal_pemesanan' => $sekarang,
            'tanggal_kebutuhan' => $data['tanggal_kebutuhan'],
            'catatan_pesanan'   => $catatanPesanan !== '' ? $catatanPesanan : null,
            'total_transaksi'   => $totalTransaksi,
            'status_pesanan'    => 'PESANAN_DITERIMA',
        ]);
        $idPesanan   = (int) $db->insertID();
        $kodeAntrian = ProduksiService::formatKodeAntrian($idPesanan);
        $db->table('pesanan')->where('id_pesanan', $idPesanan)->update(['kode_antrian' => $kodeAntrian]);

        foreach ($items as $item) {
            $hargaSatuan = (float) $item['harga'];
            $jumlah      = (int) $item['jumlah'];
            $db->table('detail_pesanan')->insert([
                'id_pesanan'              => $idPesanan,
                'id_produk'               => $item['id_produk'],
                'jumlah'                  => $jumlah,
                'harga_satuan_saat_pesan' => $hargaSatuan,
                'subtotal'                => $hargaSatuan * $jumlah,
                'catatan_item'            => $item['catatan_item'] ?? null,
            ]);
        }

        $db->table('pembayaran')->insert([
            'id_pesanan'         => $idPesanan,
            'tanggal_pembayaran' => null,
            'nominal'            => $totalTransaksi,
            'metode_pembayaran'  => $data['metode_pembayaran'] ?? 'QRIS',
            'status_pembayaran'  => 'BELUM_LUNAS',
        ]);

        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $idPesanan,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => null,
            'status_baru'       => 'PESANAN_DITERIMA',
            'waktu_perubahan'   => $sekarang,
        ]);

        $db->table('detail_keranjang')->where('id_keranjang', $keranjang['id_keranjang'])->delete();
        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->gagal('Gagal memproses pesanan.', 500);
        }

        return $this->ok([
            'id_pesanan'      => $idPesanan,
            'kode_antrian'    => $kodeAntrian,
            'total_transaksi' => $totalTransaksi,
        ], 'Pesanan berhasil dibuat', 201);
    }

    /**
     * POST /api/pesanan/manual (Owner & Anak Owner, FR-54)
     * Input pesanan pelanggan langsung / WhatsApp masuk ke antrean pesanan yang sama.
     */
    public function buatManual()
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Hanya Owner atau Anak Owner yang dapat menginput pesanan.', 403);
        }

        $data = $this->input();
        $rules = [
            'nama_pelanggan'    => 'required|max_length[100]',
            'no_telepon'        => 'permit_empty|max_length[20]',
            'tanggal_kebutuhan' => 'required|valid_date[Y-m-d]',
            'catatan_pesanan'   => 'permit_empty',
            'metode_pembayaran' => 'permit_empty|max_length[50]',
            'status_pembayaran' => 'permit_empty|in_list[BELUM_LUNAS,LUNAS]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data pesanan tidak valid.', 422, $this->validator->getErrors());
        }

        if (empty($data['items']) || ! is_array($data['items'])) {
            return $this->gagal('Minimal harus memilih 1 produk.', 422);
        }

        $db             = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        $totalTransaksi = 0;
        $detailRows     = [];

        foreach ($data['items'] as $item) {
            $idProduk = (int) ($item['id_produk'] ?? 0);
            $jumlah   = (int) ($item['jumlah'] ?? 0);
            if ($idProduk <= 0 || $jumlah <= 0) {
                continue;
            }
            $produk = $db->table('produk')->where('id_produk', $idProduk)->get()->getRowArray();
            if (! $produk) {
                return $this->gagal("Produk ID {$idProduk} tidak ditemukan.", 404);
            }
            $hargaSatuan     = (float) $produk['harga'];
            $subtotal        = $hargaSatuan * $jumlah;
            $totalTransaksi += $subtotal;
            $detailRows[]    = [
                'id_produk'               => $idProduk,
                'jumlah'                  => $jumlah,
                'harga_satuan_saat_pesan' => $hargaSatuan,
                'subtotal'                => $subtotal,
            ];
        }

        if (empty($detailRows)) {
            return $this->gagal('Item produk tidak valid.', 422);
        }

        $sekarang         = date('Y-m-d H:i:s');
        $statusPembayaran = $data['status_pembayaran'] ?? 'LUNAS';
        $statusAwal       = $statusPembayaran === 'LUNAS' ? 'MENUNGGU_PRODUKSI' : 'PESANAN_DITERIMA';

        $db->transStart();
        $db->table('pesanan')->insert([
            'id_customer'           => null,
            'nama_pelanggan_manual' => $data['nama_pelanggan'],
            'no_telepon_manual'     => $data['no_telepon'] ?? null,
            'sumber_pesanan'        => $data['sumber_pesanan'] ?? 'Manual',
            'tanggal_pemesanan'     => $sekarang,
            'tanggal_kebutuhan'     => $data['tanggal_kebutuhan'],
            'catatan_pesanan'       => $data['catatan_pesanan'] ?? null,
            'total_transaksi'       => $totalTransaksi,
            'status_pesanan'        => $statusAwal,
        ]);
        $idPesanan   = (int) $db->insertID();
        $kodeAntrian = ProduksiService::formatKodeAntrian($idPesanan);
        $db->table('pesanan')->where('id_pesanan', $idPesanan)->update(['kode_antrian' => $kodeAntrian]);

        foreach ($detailRows as $row) {
            $row['id_pesanan'] = $idPesanan;
            $db->table('detail_pesanan')->insert($row);
        }

        $db->table('pembayaran')->insert([
            'id_pesanan'         => $idPesanan,
            'tanggal_pembayaran' => $statusPembayaran === 'LUNAS' ? $sekarang : null,
            'nominal'            => $totalTransaksi,
            'metode_pembayaran'  => $data['metode_pembayaran'] ?? 'TUNAI',
            'status_pembayaran'  => $statusPembayaran,
        ]);

        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $idPesanan,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => null,
            'status_baru'       => $statusAwal,
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->gagal('Gagal menyimpan pesanan.', 500);
        }

        return $this->ok([
            'id_pesanan'      => $idPesanan,
            'kode_antrian'    => $kodeAntrian,
            'total_transaksi' => $totalTransaksi,
        ], 'Pesanan berhasil dicatat', 201);
    }

    /**
     * PUT /api/pesanan/{id}/status (Owner & Anak Owner)
     */
    public function ubahStatus($id = null)
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Customer tidak dapat mengubah status pesanan.', 403);
        }

        $data  = $this->input();
        $rules = [
            'status_pesanan' => 'required|in_list[' . implode(',', self::STATUS_VALID) . ']',
            'nama_kurir'     => 'permit_empty|max_length[100]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Status pesanan tidak valid.', 422, $this->validator->getErrors());
        }

        $db      = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $statusLama = $pesanan['status_pesanan'];
        $statusBaru = $data['status_pesanan'];
        $sekarang   = date('Y-m-d H:i:s');

        $updatePesanan = ['status_pesanan' => $statusBaru];
        if ($statusBaru === 'PESANAN_SIAP' && empty($pesanan['kode_antrian'])) {
            $updatePesanan['kode_antrian'] = ProduksiService::formatKodeAntrian((int) $id);
        }
        if (array_key_exists('nama_kurir', $data)) {
            $updatePesanan['nama_kurir'] = trim((string) $data['nama_kurir']) !== '' ? trim((string) $data['nama_kurir']) : null;
        }
        if ($statusBaru === 'SELESAI' && empty($pesanan['tanggal_diterima'])) {
            $updatePesanan['tanggal_diterima'] = $sekarang;
        }

        $db->transStart();
        $db->table('pesanan')->where('id_pesanan', $id)->update($updatePesanan);

        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $id,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => $statusLama,
            'status_baru'       => $statusBaru,
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        return $this->ok(null, 'Status pesanan berhasil diperbarui');
    }

    /**
     * PUT /api/pesanan/{id}/selesai-dibuat (Owner & Anak Owner)
     * Konfirmasi satu tombol oleh Owner bahwa pesanan selesai dibuat -> PESANAN_SIAP + kode_antrian otomatis.
     */
    public function selesaiDibuat($id = null)
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Hanya Owner atau Anak Owner yang dapat mengonfirmasi pesanan selesai dibuat.', 403);
        }

        $db = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);

        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $statusLama = $pesanan['status_pesanan'];
        if (in_array($statusLama, ['DALAM_PENGIRIMAN', 'SELESAI'], true)) {
            return $this->gagal('Pesanan ini sudah diserahkan ke driver atau telah selesai.', 422);
        }

        $kodeAntrian = ! empty($pesanan['kode_antrian'])
            ? (string) $pesanan['kode_antrian']
            : ProduksiService::formatKodeAntrian((int) $id);

        if (in_array($statusLama, ['PESANAN_SIAP', 'KURIR_DIPESAN'], true)) {
            if (empty($pesanan['kode_antrian'])) {
                $db->table('pesanan')->where('id_pesanan', $id)->update(['kode_antrian' => $kodeAntrian]);
            }
            return $this->ok([
                'id_pesanan'     => (int) $id,
                'kode_antrian'   => $kodeAntrian,
                'status_pesanan' => $statusLama,
            ], "Pesanan sudah siap diambil. Kode antrian: {$kodeAntrian}");
        }

        $sekarang = date('Y-m-d H:i:s');
        $db->transStart();

        $produksiAktif = $db->table('produksi')
            ->where('id_pesanan', $id)
            ->where('status_produksi !=', 'SELESAI')
            ->get()
            ->getRowArray();

        if ($produksiAktif) {
            $idProduksi = (int) $produksiAktif['id_produksi'];
            $db->table('produksi')->where('id_produksi', $idProduksi)->update([
                'status_produksi' => 'SELESAI',
            ]);
            $pemakaian = $db->table('pemakaian_bahan_produksi')
                ->where('id_produksi', $idProduksi)
                ->get()
                ->getResultArray();
            if (empty($pemakaian)) {
                $pemakaian = ProduksiService::hitungTakaranAwalDariResep($db, (int) $id);
            }
            $kodeAntrian = ProduksiService::selesaikanProduksiDanSiapkanPesanan(
                $db,
                $idProduksi,
                $pesanan,
                $pemakaian,
                (int) $user['id_pengguna']
            );
        } else {
            $db->table('pesanan')->where('id_pesanan', $id)->update([
                'status_pesanan' => 'PESANAN_SIAP',
                'kode_antrian'   => $kodeAntrian,
            ]);
            $db->table('log_status_pesanan')->insert([
                'id_pesanan'        => $id,
                'diubah_oleh'       => $user['id_pengguna'],
                'status_sebelumnya' => $statusLama,
                'status_baru'       => 'PESANAN_SIAP',
                'waktu_perubahan'   => $sekarang,
            ]);
        }

        $db->transComplete();
        if (! $db->transStatus()) {
            return $this->gagal('Gagal mengonfirmasi pesanan selesai dibuat.', 500);
        }

        return $this->ok([
            'id_pesanan'     => (int) $id,
            'kode_antrian'   => $kodeAntrian,
            'status_pesanan' => 'PESANAN_SIAP',
        ], "Pesanan selesai dibuat! Kode antrian {$kodeAntrian} dikirim ke halaman Customer & Anak Owner.");
    }

    /**
     * PUT /api/pesanan/{id}/info-driver (Customer, Owner, Anak Owner)
     * Menyimpan / memperbarui nama driver atau kurir yang akan mengambil pesanan.
     */
    public function simpanInfoDriver($id = null)
    {
        $user = $this->pengguna();
        $db   = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);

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

        if (in_array($pesanan['status_pesanan'], ['DALAM_PENGIRIMAN', 'SELESAI'], true)) {
            return $this->gagal('Pesanan sudah diserahkan ke driver atau selesai.', 422);
        }

        $data       = $this->input();
        $namaDriver = trim((string) ($data['nama_driver'] ?? $data['nama_kurir'] ?? ''));
        if (mb_strlen($namaDriver) < 2 || mb_strlen($namaDriver) > 100) {
            return $this->gagal('Nama driver / kurir wajib diisi (2-100 karakter).', 422);
        }

        $kodeAntrian = ! empty($pesanan['kode_antrian'])
            ? (string) $pesanan['kode_antrian']
            : ProduksiService::formatKodeAntrian((int) $id);

        $db->table('pesanan')->where('id_pesanan', $id)->update([
            'nama_kurir'   => $namaDriver,
            'kode_antrian' => $kodeAntrian,
        ]);

        return $this->ok([
            'id_pesanan'   => (int) $id,
            'kode_antrian' => $kodeAntrian,
            'nama_driver'  => $namaDriver,
            'nama_kurir'   => $namaDriver,
        ], 'Info driver berhasil disimpan & disinkronkan ke toko.');
    }

    /**
     * POST /api/pesanan/konfirmasi-antrian (Anak Owner & Owner)
     * Verifikasi kode antrian pesanan saat driver datang mengambil pesanan -> status menjadi DALAM_PENGIRIMAN
     * serta mencatat waktu_serah_terima real-time.
     */
    public function konfirmasiAntrian()
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['ANAK_OWNER', 'OWNER'], true)) {
            return $this->gagal('Hanya Anak Owner atau Owner yang dapat mengonfirmasi kode antrian driver.', 403);
        }

        $data  = $this->input();
        $rules = [
            'kode_antrian' => 'permit_empty|max_length[20]',
            'id_pesanan'   => 'permit_empty|is_natural_no_zero',
            'nama_kurir'   => 'permit_empty|max_length[100]',
            'nama_driver'  => 'permit_empty|max_length[100]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Data verifikasi serah terima tidak valid.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        ProduksiService::ensureKodeAntrianColumn($db);
        date_default_timezone_set('Asia/Jakarta');

        $kodeInput = $this->normalisasiKodeAntrian((string) ($data['kode_antrian'] ?? ''));
        $idPesanan = ! empty($data['id_pesanan']) ? (int) $data['id_pesanan'] : 0;

        if ($kodeInput === '' && $idPesanan <= 0) {
            return $this->gagal('Pilih pesanan atau masukkan kode antrian terlebih dahulu.', 422);
        }

        $pesanan = null;
        if ($idPesanan > 0) {
            $pesanan = $db->table('pesanan')->where('id_pesanan', $idPesanan)->get()->getRowArray();
            if ($pesanan && $kodeInput !== '') {
                $kodeOrder = ! empty($pesanan['kode_antrian'])
                    ? strtoupper((string) $pesanan['kode_antrian'])
                    : ProduksiService::formatKodeAntrian((int) $pesanan['id_pesanan']);
                if ($kodeOrder !== $kodeInput) {
                    return $this->gagal('Kode antrian tidak cocok dengan pesanan yang dipilih.', 422);
                }
            }
        } else {
            $pesanan = $db->table('pesanan')->where('kode_antrian', $kodeInput)->get()->getRowArray();
            if (! $pesanan && preg_match('/^ANT-(\d+)$/', $kodeInput, $matches)) {
                $idDariKode = (int) $matches[1];
                $pesanan    = $db->table('pesanan')
                    ->where('id_pesanan', $idDariKode)
                    ->groupStart()
                        ->where('kode_antrian', null)
                        ->orWhere('kode_antrian', '')
                    ->groupEnd()
                    ->get()
                    ->getRowArray();
            }
        }

        if (! $pesanan) {
            return $this->gagal($kodeInput !== '' ? "Kode antrian '{$kodeInput}' tidak ditemukan." : 'Pesanan tidak ditemukan.', 404);
        }

        $kodeFinal = ! empty($pesanan['kode_antrian'])
            ? (string) $pesanan['kode_antrian']
            : ProduksiService::formatKodeAntrian((int) $pesanan['id_pesanan']);

        $statusLama = $pesanan['status_pesanan'];
        if (in_array($statusLama, ['DALAM_PENGIRIMAN', 'SELESAI'], true)) {
            return $this->gagal("Kode antrian {$kodeFinal} sudah dikonfirmasi sebelumnya.", 422);
        }

        if (! in_array($statusLama, ['PESANAN_SIAP', 'KURIR_DIPESAN'], true)) {
            return $this->gagal('Pesanan ini belum selesai dibuat oleh Owner, belum bisa diserahkan ke driver.', 422);
        }

        $namaDriverInput = trim((string) ($data['nama_driver'] ?? $data['nama_kurir'] ?? ''));
        $namaDriverFinal = $namaDriverInput !== ''
            ? $namaDriverInput
            : trim((string) ($pesanan['nama_kurir'] ?? ''));
        $sekarang = date('Y-m-d H:i:s');

        $updateData = [
            'status_pesanan'     => 'DALAM_PENGIRIMAN',
            'kode_antrian'       => $kodeFinal,
            'waktu_serah_terima' => $sekarang,
        ];
        if ($namaDriverFinal !== '') {
            $updateData['nama_kurir'] = $namaDriverFinal;
        }

        $db->transStart();
        $db->table('pesanan')->where('id_pesanan', $pesanan['id_pesanan'])->update($updateData);
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $pesanan['id_pesanan'],
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => $statusLama,
            'status_baru'       => 'DALAM_PENGIRIMAN',
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->gagal('Gagal mengonfirmasi serah terima pesanan.', 500);
        }

        return $this->ok([
            'id_pesanan'         => (int) $pesanan['id_pesanan'],
            'kode_antrian'       => $kodeFinal,
            'nama_driver'        => $namaDriverFinal !== '' ? $namaDriverFinal : null,
            'nama_kurir'         => $namaDriverFinal !== '' ? $namaDriverFinal : null,
            'waktu_serah_terima' => $sekarang,
            'status_pesanan'     => 'DALAM_PENGIRIMAN',
        ], "Pesanan {$kodeFinal} berhasil dikonfirmasi & diserahkan ke driver!");
    }

    /**
     * PUT /api/pesanan/{id}/konfirmasi-lunas (Owner & Anak Owner, FR-44)
     */
    public function konfirmasiLunas($id = null)
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Hanya Owner atau Anak Owner yang dapat mengonfirmasi pembayaran lunas.', 403);
        }

        $db      = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $data     = $this->input();
        $sekarang = date('Y-m-d H:i:s');
        $metode   = $data['metode_pembayaran'] ?? 'QRIS';

        $db->transStart();
        $pembayaran = $db->table('pembayaran')->where('id_pesanan', $id)->get()->getRowArray();
        if ($pembayaran) {
            $db->table('pembayaran')->where('id_pesanan', $id)->update([
                'tanggal_pembayaran' => $sekarang,
                'metode_pembayaran'  => $data['metode_pembayaran'] ?? $pembayaran['metode_pembayaran'] ?? $metode,
                'status_pembayaran'  => 'LUNAS',
            ]);
        } else {
            $db->table('pembayaran')->insert([
                'id_pesanan'         => $id,
                'tanggal_pembayaran' => $sekarang,
                'nominal'            => $pesanan['total_transaksi'],
                'metode_pembayaran'  => $metode,
                'status_pembayaran'  => 'LUNAS',
            ]);
        }

        if ($pesanan['status_pesanan'] === 'PESANAN_DITERIMA') {
            $db->table('pesanan')->where('id_pesanan', $id)->update(['status_pesanan' => 'MENUNGGU_PRODUKSI']);
            $db->table('log_status_pesanan')->insert([
                'id_pesanan'        => $id,
                'diubah_oleh'       => $user['id_pengguna'],
                'status_sebelumnya' => 'PESANAN_DITERIMA',
                'status_baru'       => 'MENUNGGU_PRODUKSI',
                'waktu_perubahan'   => $sekarang,
            ]);
        }
        $db->transComplete();

        return $this->ok(null, 'Pembayaran berhasil dikonfirmasi lunas');
    }

    /**
     * POST /api/pesanan/{id}/bayar
     * Owner/Anak Owner langsung mengonfirmasi lunas; Customer hanya memilih metode pembayaran (menunggu konfirmasi toko, FR-44).
     */
    public function bayar($id = null)
    {
        $user = $this->pengguna();
        if (in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->konfirmasiLunas($id);
        }

        $data = $this->input();
        $rules = [
            'metode_pembayaran' => 'required|max_length[50]',
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->gagal('Metode pembayaran wajib diisi.', 422, $this->validator->getErrors());
        }

        $db = db_connect();
        $this->ensureBuktiPembayaranColumn($db);
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $customer = $this->ambilCustomer();
        if (! $customer || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
            return $this->gagal('Anda tidak memiliki akses ke pesanan ini.', 403);
        }

        $updateData = [
            'metode_pembayaran' => $data['metode_pembayaran'],
        ];

        if (! empty($data['bukti_pembayaran']) && is_string($data['bukti_pembayaran'])) {
            $rawProof = trim($data['bukti_pembayaran']);
            if (preg_match('/^data:image\/(png|jpe?g|webp);base64,(.+)$/is', $rawProof, $m)) {
                $ext = strtolower($m[1]) === 'jpeg' ? 'jpg' : strtolower($m[1]);
                $decoded = base64_decode($m[2], true);
                if ($decoded !== false) {
                    $dir = FCPATH . 'uploads/bukti_pembayaran';
                    if (! is_dir($dir)) {
                        mkdir($dir, 0755, true);
                    }
                    $filename = 'bukti_' . $id . '_' . time() . '.' . $ext;
                    file_put_contents($dir . DIRECTORY_SEPARATOR . $filename, $decoded);
                    $updateData['bukti_pembayaran'] = '/uploads/bukti_pembayaran/' . $filename;
                }
            } else {
                $updateData['bukti_pembayaran'] = substr($rawProof, 0, 255);
            }
        }

        $existingPay = $db->table('pembayaran')->where('id_pesanan', $id)->get()->getRowArray();
        if ($existingPay) {
            $db->table('pembayaran')->where('id_pesanan', $id)->update($updateData);
        } else {
            $db->table('pembayaran')->insert($updateData + [
                'id_pesanan'         => $id,
                'tanggal_pembayaran' => null,
                'nominal'            => $pesanan['total_transaksi'],
                'status_pembayaran'  => 'BELUM_LUNAS',
            ]);
        }

        return $this->ok([
            'metode_pembayaran' => $data['metode_pembayaran'],
            'bukti_pembayaran'  => $updateData['bukti_pembayaran'] ?? null,
        ], 'Pembayaran & bukti transfer dicatat. Menunggu konfirmasi lunas oleh toko.');
    }

    /**
     * POST /api/pesanan/{id}/kurir-dipesan (Customer, FR-57)
     */
    public function kurirDipesan($id = null)
    {
        $user = $this->pengguna();
        if ($user['role'] !== 'CUSTOMER') {
            return $this->gagal('Hanya Customer yang dapat memberitahu kurir sudah dipesan.', 403);
        }

        $db      = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $customer = $this->ambilCustomer();
        if (! $customer || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
            return $this->gagal('Anda tidak memiliki akses ke pesanan ini.', 403);
        }

        if ($pesanan['status_pesanan'] !== 'PESANAN_SIAP') {
            return $this->gagal('Kurir hanya dapat dikonfirmasi ketika status Pesanan Siap.', 422);
        }

        $sekarang = date('Y-m-d H:i:s');
        $db->transStart();
        $db->table('pesanan')->where('id_pesanan', $id)->update(['status_pesanan' => 'KURIR_DIPESAN']);
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $id,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => 'PESANAN_SIAP',
            'status_baru'       => 'KURIR_DIPESAN',
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        return $this->ok(null, 'Status diperbarui menjadi Kurir Dipesan');
    }

    /**
     * PUT /api/pesanan/{id}/kirim (Owner & Anak Owner, FR-58)
     */
    public function kirim($id = null)
    {
        $user = $this->pengguna();
        if (! in_array($user['role'], ['OWNER', 'ANAK_OWNER'], true)) {
            return $this->gagal('Hanya Owner atau Anak Owner yang dapat mengubah status pengiriman.', 403);
        }

        $db      = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $data      = $this->input();
        $namaKurir = trim((string) ($data['nama_kurir'] ?? ''));
        $sekarang  = date('Y-m-d H:i:s');

        $db->transStart();
        $db->table('pesanan')->where('id_pesanan', $id)->update([
            'status_pesanan' => 'DALAM_PENGIRIMAN',
            'nama_kurir'     => $namaKurir !== '' ? $namaKurir : $pesanan['nama_kurir'],
        ]);
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $id,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => $pesanan['status_pesanan'],
            'status_baru'       => 'DALAM_PENGIRIMAN',
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        return $this->ok(null, 'Pesanan dalam pengiriman');
    }

    /**
     * POST /api/pesanan/{id}/konfirmasi-terima (Customer, FR-59)
     */
    public function konfirmasiTerima($id = null)
    {
        $user = $this->pengguna();
        if ($user['role'] !== 'CUSTOMER') {
            return $this->gagal('Hanya Customer yang dapat mengonfirmasi penerimaan pesanan.', 403);
        }

        $db      = db_connect();
        $pesanan = $db->table('pesanan')->where('id_pesanan', $id)->get()->getRowArray();
        if (! $pesanan) {
            return $this->gagal('Pesanan tidak ditemukan.', 404);
        }

        $customer = $this->ambilCustomer();
        if (! $customer || (int) $pesanan['id_customer'] !== (int) $customer['id_customer']) {
            return $this->gagal('Anda tidak memiliki akses ke pesanan ini.', 403);
        }

        if (! in_array($pesanan['status_pesanan'], ['DALAM_PENGIRIMAN', 'PESANAN_SIAP'], true)) {
            return $this->gagal('Pesanan belum siap untuk dikonfirmasi penerimaannya.', 422);
        }

        $sekarang = date('Y-m-d H:i:s');
        $db->transStart();
        $db->table('pesanan')->where('id_pesanan', $id)->update([
            'status_pesanan'   => 'SELESAI',
            'tanggal_diterima' => $sekarang,
        ]);
        $db->table('log_status_pesanan')->insert([
            'id_pesanan'        => $id,
            'diubah_oleh'       => $user['id_pengguna'],
            'status_sebelumnya' => $pesanan['status_pesanan'],
            'status_baru'       => 'SELESAI',
            'waktu_perubahan'   => $sekarang,
        ]);
        $db->transComplete();

        return $this->ok(['tanggal_diterima' => $sekarang], 'Pesanan dikonfirmasi telah diterima');
    }
}
