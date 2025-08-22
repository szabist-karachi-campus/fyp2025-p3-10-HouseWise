<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class MaintenanceRequest extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'details',
        'is_closed',
        'remarks',
        'photo_path', // Add this
        'req_status'
    ];
    
    protected $casts = [
        'is_closed' => 'boolean',
    ];


    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
