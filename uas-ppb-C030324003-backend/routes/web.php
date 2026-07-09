<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\Request;

Route::get('/', function () {
    return view('welcome');
});

// --- JALUR CRUD PENDAFTARAN MURNI VIA WEB (ANTI-BLOCK FLUTTER WEB) ---

// 1. GET ALL DATA
Route::get('/pendaftaran-web', function () {
    $data = DB::table('pendaftarans')->orderBy('id', 'desc')->get();
    return response()->json($data, 200);
});

// 2. CREATE DATA
Route::post('/pendaftaran-web', function (Request $request) {
    try {
        $id = DB::table('pendaftarans')->insertGetId([
            'nama'          => $request->input('nama'), 
            'email'         => $request->input('email'), 
            'usia'          => $request->input('usia'),
            'tanggal_lahir' => $request->input('tanggal_lahir'), 
            'alamat'        => $request->input('alamat'),
            'jenis_kelamin' => $request->input('jenis_kelamin'), 
            'status'        => $request->input('status'), 
            'hobi'          => $request->input('hobi'),
            'created_at'    => now(),
            'updated_at'    => now()
        ]);
        return response()->json(['message' => 'Data berhasil disimpan', 'id' => $id], 201);
    } catch (\Exception $e) {
        return response()->json(['message' => 'Gagal simpan ke database: ' . $e->getMessage()], 500);
    }
});

// 3. UPDATE DATA
Route::put('/pendaftaran-web/{id}', function (Request $request, $id) {
    try {
        DB::table('pendaftarans')->where('id', $id)->update([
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

// 4. DELETE DATA
Route::delete('/pendaftaran-web/{id}', function ($id) {
    DB::table('pendaftarans')->where('id', $id)->delete();
    return response()->json(['message' => 'Data berhasil dihapus'], 200);
});