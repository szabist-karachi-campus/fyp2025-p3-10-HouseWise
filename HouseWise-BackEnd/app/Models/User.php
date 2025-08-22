<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Database\Eloquent\SoftDeletes;
class User extends Authenticatable
{
    use HasFactory;
    use HasApiTokens;
    // use SoftDeletes;

    protected $fillable = [
        'name',
        'password',
        'email',
        'phone_no',
        'flat_no',
        'is_super_admin',
        'is_approved',
    ];

    // protected $casts = [
    //     'is_super_admin' => 'integer',
    //     'is_approved' => 'boolean',
    // ];
    
}
