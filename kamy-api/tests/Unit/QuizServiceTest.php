<?php

namespace Tests\Unit;

use App\Models\Word;
use App\Services\QuizService;
use PHPUnit\Framework\TestCase;

class QuizServiceTest extends TestCase
{
    public function test_picks_same_word_for_same_date(): void
    {
        $words = collect([
            $this->makeWord(1, 'alpha', 'Alpha example.'),
            $this->makeWord(2, 'beta', 'Beta example.'),
            $this->makeWord(3, 'gamma', 'Gamma example.'),
        ]);
        $service = new QuizService;

        $first = $service->pick($words, '2026-12-13');
        $second = $service->pick($words, '2026-12-13');

        $this->assertSame($first->word, $second->word);
        $this->assertContains($first->word, ['alpha', 'beta', 'gamma']);
    }

    public function test_pick_depends_on_date(): void
    {
        $words = collect([
            $this->makeWord(1, 'alpha'),
            $this->makeWord(2, 'beta'),
            $this->makeWord(3, 'gamma'),
            $this->makeWord(4, 'delta'),
            $this->makeWord(5, 'epsilon'),
        ]);
        $service = new QuizService;

        $picks = collect(range(1, 30))->map(
            fn (int $day): string => $service->pick($words, '2026-12-'.str_pad((string) $day, 2, '0', STR_PAD_LEFT))->word,
        );

        $this->assertGreaterThan(1, $picks->unique()->count());
    }

    public function test_pick_follows_collection_order(): void
    {
        $words = collect([
            $this->makeWord(5, 'alpha'),
            $this->makeWord(1, 'beta'),
            $this->makeWord(4, 'gamma'),
            $this->makeWord(2, 'delta'),
            $this->makeWord(3, 'epsilon'),
        ]);
        $date = '2026-12-13';
        $index = crc32($date) % $words->count();

        $picked = (new QuizService)->pick($words, $date);

        $this->assertSame($words->values()[$index]->word, $picked->word);
    }

    public function test_pick_returns_null_when_no_words_exist(): void
    {
        $service = new QuizService;

        $this->assertNull($service->pick(collect(), '2026-12-13'));
    }

    public function test_prompt_blanks_only_first_occurrence_in_story(): void
    {
        $word = $this->makeWord(1, 'art', 'I like art.');
        $service = new QuizService;

        $this->assertSame('____ and art.', $service->buildPrompt($word, 'art and art.'));
    }

    public function test_prompt_falls_back_when_word_is_only_a_substring(): void
    {
        $word = $this->makeWord(1, 'art', 'I like art.');
        $service = new QuizService;

        $this->assertSame('I like ____.', $service->buildPrompt($word, 'Party time.'));
    }

    public function test_prompt_matches_accented_words(): void
    {
        $word = $this->makeWord(1, 'Élan', 'Un élan.');
        $service = new QuizService;

        $this->assertSame('____ moment.', $service->buildPrompt($word, 'élan moment.'));
        $this->assertSame('Un ____.', $service->buildPrompt($word, 'Nothing here.'));
    }

    public function test_prompt_falls_back_to_original_example(): void
    {
        $word = $this->makeWord(1, 'serendipity', 'I found serendipity.');
        $service = new QuizService;

        $this->assertSame('I found ____.', $service->buildPrompt($word, 'Nothing here.'));
    }

    public function test_answer_is_case_insensitive(): void
    {
        $word = $this->makeWord(1, 'serendipity', 'I found serendipity.');
        $service = new QuizService;

        $this->assertTrue($service->isCorrect('Serendipity', $word));
    }

    public function test_answer_ignores_surrounding_whitespace(): void
    {
        $word = $this->makeWord(1, 'serendipity', 'I found serendipity.');
        $service = new QuizService;

        $this->assertTrue($service->isCorrect('  serendipity  ', $word));
    }

    public function test_answer_rejects_extra_punctuation(): void
    {
        $word = $this->makeWord(1, 'serendipity', 'I found serendipity.');
        $service = new QuizService;

        $this->assertFalse($service->isCorrect('serendipity!', $word));
    }

    public function test_answer_is_case_insensitive_for_accented_words(): void
    {
        $word = $this->makeWord(1, 'Élan', 'Un élan.');
        $service = new QuizService;

        $this->assertTrue($service->isCorrect('élan', $word));
    }

    private function makeWord(int $id, string $name, string $example = ''): Word
    {
        $word = new Word(['word' => $name, 'example' => $example]);
        $word->id = $id;

        return $word;
    }
}
