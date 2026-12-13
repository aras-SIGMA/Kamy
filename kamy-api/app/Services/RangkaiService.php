<?php

namespace App\Services;

use App\Models\Day;

class RangkaiService
{
    public function save(string $date, array $wordIds, string $story): Day
    {
        return Day::updateOrCreate(
            ['date' => $date],
            [
                'story' => $story,
                'word_ids' => array_values($wordIds),
            ],
        );
    }
}
