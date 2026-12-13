<?php

namespace App\Services;

use App\Models\Word;
use Illuminate\Support\Collection;

class QuizService
{
    public function pick(Collection $words, string $date): ?Word
    {
        if ($words->isEmpty()) {
            return null;
        }

        $ordered = $words->values();
        $index = crc32($date) % $ordered->count();

        return $ordered->get($index);
    }

    public function buildPrompt(Word $word, string $story): string
    {
        $source = $this->containsWord($story, $word->word) ? $story : $word->example;

        return $this->blankFirstWord($source, $word->word);
    }

    public function isCorrect(string $answer, Word $word): bool
    {
        return mb_strtolower(trim($answer)) === mb_strtolower($word->word);
    }

    private function containsWord(string $text, string $word): bool
    {
        return $word !== '' && preg_match($this->wordPattern($word), $text) === 1;
    }

    private function blankFirstWord(string $text, string $word): string
    {
        if ($word === '') {
            return $text;
        }

        return (string) preg_replace($this->wordPattern($word), '____', $text, 1);
    }

    private function wordPattern(string $word): string
    {
        return '~(*UCP)(?<!\p{L})'.preg_quote($word, '~').'(?!\p{L})~iu';
    }
}
