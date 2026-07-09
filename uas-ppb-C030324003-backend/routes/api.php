<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use App\Models\Mahasiswa;
use Illuminate\Support\Facades\Hash;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/


Route::post('/login-mobile', function (Request $request) {
    $mahasiswa = Mahasiswa::where('email', $request->email)->first();
    
    if (!$mahasiswa) {
        return response()->json(['status' => 'error', 'message' => 'Email salah!'], 401);
    }
    
    if (!Hash::check($request->password, $mahasiswa->password)) {
        return response()->json(['status' => 'error', 'message' => 'Password salah!'], 401);
    }

    return response()->json(['status' => 'success', 'data' => $mahasiswa], 200);
});

Route::post('/login', function (Request $request) {
    $mahasiswa = Mahasiswa::where('email', $request->email)->first();
    
    if (!$mahasiswa) {
        return response()->json(['status' => 'error', 'message' => 'Email salah!'], 401);
    }
    
    if (!Hash::check($request->password, $mahasiswa->password)) {
        return response()->json(['status' => 'error', 'message' => 'Password salah!'], 401);
    }

    return response()->json(['status' => 'success', 'data' => $mahasiswa], 200);
});

Route::post('/register-mobile', function (Request $request) {
    try {
        // Validasi input minimal yang dikirim oleh aplikasi Flutter
        if (!$request->nama || !$request->email || !$request->password) {
            return response()->json(['status' => 'error', 'message' => 'Nama, Email, dan Password wajib diisi!'], 400);
        }

        // Cek apakah email sudah digunakan
        $cekEmail = Mahasiswa::where('email', $request->email)->first();
        if ($cekEmail) {
            return response()->json(['status' => 'error', 'message' => 'Email sudah terdaftar!'], 400);
        }

        // Simpan data mahasiswa baru menggunakan model Eloquent
        $mahasiswa = Mahasiswa::create([
            'nama' => $request->nama,
            'email' => $request->email,
            'password' => Hash::make($request->password), // Enkripsi password demi keamanan
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Registrasi Berhasil!',
            'data' => $mahasiswa
        ], 201);

    } catch (\Exception $e) {
        return response()->json([
            'status' => 'error',
            'message' => 'Terjadi kesalahan sistem: ' . $e->getMessage()
        ], 500);
    }
});



// --- TAMPILKAN SEMUA DATA ---
Route::get('/pendaftaran', function () {
    $data = DB::table('pendaftaran')->get();
    return response()->json($data);
});

// --- SIMPAN DATA BARU ---
Route::post('/pendaftaran', function (Request $request) {
    try {
        // Melakukan insert data pada tabel 'pendaftaran' (tanpa akhiran s)
        DB::table('pendaftaran')->insert([
            'nama'          => $request->input('nama'), 
            'email'         => $request->input('email'), 
            'usia'          => $request->input('usia'),
            'tanggal_lahir' => $request->input('tanggal_lahir'), 
            'alamat'        => $request->input('alamat'),
            'jenis_kelamin' => $request->input('jenis_kelamin'), 
            'status'        => $request->input('status'), 
            'hobi'          => $request->input('hobi'), // Data string hobi yang dipisah koma dari Flutter
            'created_at'    => now(),
            'updated_at'    => now()
        ]);
        return response()->json(['message' => 'Data berhasil disimpan ke database'], 201);
    } catch (\Exception $e) {
        return response()->json(['message' => 'Gagal simpan ke database: ' . $e->getMessage()], 500);
    }
});

// --- UPDATE/EDIT DATA ---
Route::put('/pendaftaran/{id}', function (Request $request, $id) {
    try {
        // Melakukan update pada tabel 'pendaftaran' 
        DB::table('pendaftaran')->where('id', $id)->update([
            'nama'          => $request->input('nama'), 
            'email'         => $request->input('email'), 
            'usia'          => $request->input('usia'),
            'tanggal_lahir' => $request->input('tanggal_lahir'), 
            'alamat'        => $request->input('alamat'),
            'jenis_kelamin' => $request->input('jenis_kelamin'), 
            'status'        => $request->input('status'), 
            'hobi'          => $request->input('hobi'),
            'updated_at'    => now()
        ]);
        return response()->json(['message' => 'Data berhasil diupdate'], 200);
    } catch (\Exception $e) {
        return response()->json(['message' => 'Gagal update database: ' . $e->getMessage()], 500);
    }
});

// --- HAPUS DATA ---
Route::delete('/pendaftaran/{id}', function ($id) {
    try {
        // Menghapus data dari tabel 'pendaftaran' 
        DB::table('pendaftaran')->where('id', $id)->delete();
        return response()->json(['message' => 'Data berhasil dihapus dari database'], 200);
    } catch (\Exception $e) {
        return response()->json(['message' => 'Gagal menghapus data: ' . $e->getMessage()], 500);
    }
});