<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class WaterUsage extends Model
{
    use HasFactory;

    protected $table = 'water_usages';  // Make sure this matches your table name
    protected $fillable = [
        'user_id',
        'flow_rate',
        'volume',
        'payable_amount',
        'is_paid',
        'usage_date',
        'transaction_id',
        'paid_date',
        'paid_amount'
    ];

    // Relationship with User
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
