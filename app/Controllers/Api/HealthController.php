<?php

namespace App\Controllers\Api;

/** Uji komunikasi backend dengan database (tugas minggu ke-3). */
class HealthController extends BaseApiController
{
    public function index()
    {
        try {
            $db    = db_connect();
            $db->query('SELECT 1');
            $tabel = $db->listTables();
            return $this->ok([
                'database'   => $db->getDatabase(),
                'jumlahTabel' => count($tabel),
                'tabel'      => $tabel,
            ], 'Backend terhubung ke database');
        } catch (\Throwable $e) {
            return $this->gagal('Backend gagal terhubung ke database.', 500);
        }
    }
}
