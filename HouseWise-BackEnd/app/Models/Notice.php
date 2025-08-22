<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Notice extends Model
{
    use HasFactory;

    protected $fillable = ['title', 'content', 'created_by', 'is_active','user_id'];

    public function admin()
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
