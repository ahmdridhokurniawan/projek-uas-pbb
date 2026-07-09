<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pendaftaran extends Model
{
    protected $table = 'pendaftaran'; 

    protected $fillable = [
        'nama', 
        'email', 
        'usia', 
        'tanggal_lahir', 
        'alamat', 
        'jenis_kelamin', 
        'status', 
        'hobi'
    ];
}