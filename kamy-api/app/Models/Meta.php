<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Meta extends Model
{
    use HasFactory;

    protected $table = 'meta';

    protected $fillable = [
        'streak',
        'last_completed_date',
        'last_settled_date',
        'protect_month',
        'protect_used',
    ];
}
