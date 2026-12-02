<?php

namespace App\Libraries;

/**
 * Menyimpan pengguna yang sedang login selama satu request.
 * Diisi oleh AuthFilter, dibaca oleh controller dan RoleFilter.
 */
class AuthContext
{
    private static ?array $pengguna = null;
    private static ?int $idToken = null;

    public static function set(?array $pengguna, ?int $idToken = null): void
    {
        self::$pengguna = $pengguna;
        self::$idToken  = $idToken;
    }

    public static function pengguna(): ?array
    {
        return self::$pengguna;
    }

    public static function idToken(): ?int
    {
        return self::$idToken;
    }
}
