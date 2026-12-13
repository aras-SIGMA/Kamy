<?php

namespace Tests\Feature;

use App\Models\Day;
use App\Models\Debt;
use App\Models\Word;
use App\Services\QuizService;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class QuizEndpointTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_correct_answer_removes_debt_and_returns_fresh_state(): void
    {
        $this->travelTo('2026-12-13');
        $this->todayWithWords();
        $quizWord = $this->quizWord();
        Debt::factory()->create([
            'word' => $quizWord,
            'example' => 'I tried '.$quizWord.'.',
            'source_date' => '2026-12-13',
            'failed_on' => '2026-12-13',
        ]);

        $response = $this->postJson('/api/quiz/answer', ['answer' => $quizWord]);

        $response->assertOk()
            ->assertJson(['date' => '2026-12-13'])
            ->assertJsonCount(0, 'debts');
        $this->assertDatabaseCount('debts', 0);
        $this->assertDatabaseCount('archive', 0);
    }

    public function test_correct_answer_ignores_case_and_whitespace(): void
    {
        $this->travelTo('2026-12-13');
        $this->todayWithWords();
        $quizWord = $this->quizWord();

        $response = $this->postJson('/api/quiz/answer', ['answer' => '  '.strtoupper($quizWord).'  ']);

        $response->assertOk()->assertJsonCount(0, 'debts');
        $this->assertDatabaseCount('debts', 0);
    }

    public function test_wrong_answer_creates_debt_from_original_example(): void
    {
        $this->travelTo('2026-12-13');
        $this->todayWithWords();
        $quizWord = $this->quizWord();

        $response = $this->postJson('/api/quiz/answer', ['answer' => 'jawaban salah']);

        $response->assertOk()->assertJsonCount(1, 'debts');
        $this->assertDatabaseHas('debts', [
            'word' => $quizWord,
            'example' => Word::where('word', $quizWord)->value('example'),
            'source_date' => '2026-12-13',
            'failed_on' => '2026-12-13',
        ]);
    }

    public function test_eleventh_wrong_answer_archives_oldest_debt(): void
    {
        $this->travelTo('2026-12-13');
        $this->todayWithWords();

        foreach (range(1, 10) as $index) {
            Debt::factory()->create([
                'word' => 'lama'.$index,
                'example' => 'Contoh '.$index.'.',
                'source_date' => '2026-12-11',
                'failed_on' => '2026-12-13',
            ]);
        }

        $response = $this->postJson('/api/quiz/answer', ['answer' => 'jawaban salah']);

        $response->assertOk()->assertJsonCount(10, 'debts');
        $this->assertDatabaseCount('debts', 10);
        $this->assertDatabaseCount('archive', 1);
        $this->assertDatabaseHas('archive', ['word' => 'lama1']);
    }

    public function test_answer_uses_validated_local_date_header(): void
    {
        $this->travelTo('2026-12-13');
        $words = Word::factory()->count(3)->create(['added_on' => '2026-12-14']);
        Day::factory()->create([
            'date' => '2026-12-14',
            'story' => 'Cerita lintas tanggal.',
            'word_ids' => $words->pluck('id')->all(),
        ]);

        $response = $this->withHeader('X-Local-Date', '2026-12-14')
            ->postJson('/api/quiz/answer', ['answer' => 'jawaban salah']);

        $response->assertOk()
            ->assertJsonPath('date', '2026-12-14')
            ->assertJsonCount(1, 'debts');
        $this->assertDatabaseHas('debts', ['failed_on' => '2026-12-14']);
    }

    public function test_empty_answer_is_rejected(): void
    {
        $this->travelTo('2026-12-13');
        $this->todayWithWords();

        $response = $this->postJson('/api/quiz/answer', ['answer' => '']);

        $response->assertUnprocessable()->assertJsonValidationErrors('answer');
        $this->assertDatabaseCount('debts', 0);
    }

    public function test_answer_without_available_quiz_is_rejected(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->postJson('/api/quiz/answer', ['answer' => 'alpha']);

        $response->assertUnprocessable()
            ->assertJson(['message' => 'Belum ada tes untuk hari ini.']);
        $this->assertDatabaseCount('debts', 0);
    }

    private function todayWithWords(): Day
    {
        $words = collect([
            ['alpha', 'Alpha example.'],
            ['beta', 'Beta example.'],
            ['gamma', 'Gamma example.'],
            ['delta', 'Delta example.'],
            ['epsilon', 'Epsilon example.'],
        ])->map(fn (array $item, int $index): Word => Word::factory()->create([
            'added_on' => '2026-12-13',
            'word' => $item[0],
            'example' => $item[1],
        ]));

        return Day::factory()->create([
            'date' => '2026-12-13',
            'story' => 'Alpha beta gamma.',
            'word_ids' => $words->pluck('id')->all(),
        ]);
    }

    private function quizWord(): string
    {
        $day = Day::where('date', '2026-12-13')->firstOrFail();

        return app(QuizService::class)->pick($day->selectedWords(), '2026-12-13')->word;
    }
}
