<?php

namespace App\Models;

use Database\Factories\ArchivedDebtFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ArchivedDebt extends Model
{
    /** @use HasFactory<ArchivedDebtFactory> */
    use HasFactory;

    protected $table = 'archive';

    protected $fillable = ['word', 'example', 'source_date', 'failed_on', 'archived_on'];
}
