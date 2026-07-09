<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Mahasiswa;
use Illuminate\Support\Facades\Hash;

class MahasiswaController extends Controller
{
    public function loginMobile(Request $request)
    {
        // 1. Validasi input dari Flutter
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required',
        ]);

        // 2. Cari data mahasiswa berdasarkan email
        $mahasiswa = Mahasiswa::where('email', $request->email)->first();

        // 3. Cek apakah mahasiswa ditemukan DAN passwordnya cocok
        if ($mahasiswa && Hash::check($request->password, $mahasiswa->password)) {
            return response()->json([
                'success' => true,
                'message' => 'Login Berhasil!',
                'data'    => $mahasiswa
            ], 200);
        }

        // 4. Jika tidak cocok, kirim respon error
        return response()->json([
            'success' => false,
            'message' => 'Email atau Password salah!'
        ], 401);
    }
}