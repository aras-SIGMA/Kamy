<?php

namespace App\Services;

use App\Models\Word;

class VocabularyService
{
    public function __construct(private StreakService $streakService) {}

    /**
     * @param  array{language: string, word: string, meaning: string, example: string}  $data
     */
    public function add(string $date, array $data): Word
    {
        $word = Word::create([
            'added_on' => $date,
            'language' => $data['language'],
            'word' => $data['word'],
            'meaning' => $data['meaning'],
            'example' => $data['example'],
        ]);

        $this->streakService->recordWordAdded($date);

        return $word;
    }
}
