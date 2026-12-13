<?php

namespace App\Models;

use Database\Factories\DayFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;

class Day extends Model
{
    /** @use HasFactory<DayFactory> */
    use HasFactory;

    protected $fillable = ['date', 'story', 'word_ids'];

    protected $casts = [
        'word_ids' => 'array',
    ];

    /**
     * @return Collection<int, Word>
     */
    public function selectedWords(): Collection
    {
        $ids = $this->word_ids ?? [];

        if ($ids === []) {
            return new Collection;
        }

        $words = Word::whereIn('id', $ids)->get()->keyBy('id');

        return collect($ids)
            ->map(fn (int $id): ?Word => $words->get($id))
            ->filter()
            ->values();
    }
}
