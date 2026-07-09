<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pendaftaran;
use Illuminate\Http\Request;

class PendaftaranController extends Controller
{
    // 1. GET DATA (Untuk nampilkan di halaman Log Flutter)
    public function index()
    {
        $data = Pendaftaran::all();
        return response()->json($data, 200);
    }

    // 2. TAMBAH DATA (Proses Simpan dari Flutter)
    public function store(Request $request)
    {
        // Menyimpan data murni x-www-form-urlencoded / JSON
        $simpan = Pendaftaran::create([
            'nama'          => $request->nama,
            'email'         => $request->email,
            'usia'          => $request->usia,
            'tanggal_lahir' => $request->tanggal_lahir,
            'alamat'        => $request->alamat,
            'jenis_kelamin' => $request->jenis_kelamin,
            'status'        => $request->status,
            'hobi'          => $request->hobi,
        ]);

        return response()->json(['message' => 'Sukses disimpan', 'data' => $simpan], 201);
    }

    // 3. EDIT DATA
    public function update(Request $request, $id)
    {
        $data = Pendaftaran::find($id);
        if (!$data) {
            return response()->json(['message' => 'Data tidak ditemukan'], 404);
        }

        $data->update([
            'nama'          => $request->nama,
            'email'         => $request->email,
            'usia'          => $request->usia,
            'tanggal_lahir' => $request->tanggal_lahir,
            'alamat'        => $request->alamat,
            'jenis_kelamin' => $request->jenis_kelamin,
            'status'        => $request->status,
            'hobi'          => $request->hobi,
        ]);

        return response()->json(['message' => 'Sukses diupdate'], 200);
    }

    // 4. HAPUS DATA
    public function destroy($id)
    {
        $data = Pendaftaran::find($id);
        if ($data) {
            $data->delete();
            return response()->json(['message' => 'Sukses dihapus'], 200);
        }
        return response()->json(['message' => 'Gagal menghapus'], 404);
    }
}