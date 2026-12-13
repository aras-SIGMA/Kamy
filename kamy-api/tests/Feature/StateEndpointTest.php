<?php

namespace Tests\Feature;

use App\Models\Day;
use App\Models\Debt;
use App\Models\Meta;
use App\Models\Word;
use App\Services\QuizService;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class StateEndpointTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_empty_state_has_default_values(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->getJson('/api/state');

        $response->assertOk()
            ->assertJson([
                'date' => '2026-12-13',
                'streak' => 0,
                'day' => null,
                'quiz' => null,
                'protect' => [
                    'month' => '2026-12',
                    'used' => 0,
                    'remaining' => 5,
                    'limit' => 5,
                ],
            ])
            ->assertJsonCount(0, 'words')
            ->assertJsonCount(0, 'debts')
            ->assertJsonCount(0, 'archive');
    }

    public function test_state_contains_day_quiz_and_archives_expired_debts(): void
    {
        $this->travelTo('2026-12-13');
        Meta::create([
            'streak' => 4,
            'last_completed_date' => '2026-12-12',
            'last_settled_date' => '2026-12-12',
        ]);

        $words = collect([
            ['alpha', 'Alpha example.'],
            ['beta', 'Beta example.'],
            ['gamma', 'Gamma example.'],
        ])->map(fn (array $item): Word => Word::factory()->create([
            'added_on' => '2026-12-13',
            'word' => $item[0],
            'example' => $item[1],
        ]));
        Day::factory()->create([
            'date' => '2026-12-13',
            'story' => 'Cerita hari ini.',
            'word_ids' => $words->pluck('id')->all(),
        ]);
        Debt::factory()->create([
            'word' => 'lama',
            'source_date' => '2026-12-08',
            'failed_on' => '2026-12-09',
        ]);
        Debt::factory()->create([
            'word' => 'baru',
            'source_date' => '2026-12-11',
            'failed_on' => '2026-12-12',
        ]);

        $response = $this->getJson('/api/state');

        $response->assertOk()
            ->assertJson([
                'date' => '2026-12-13',
                'streak' => 4,
                'day' => [
                    'date' => '2026-12-13',
                    'story' => 'Cerita hari ini.',
                ],
                'quiz' => ['source_date' => '2026-12-13'],
            ])
            ->assertJsonCount(1, 'debts')
            ->assertJsonCount(1, 'archive');
        $day = Day::where('date', '2026-12-13')->firstOrFail();
        $quizWord = app(QuizService::class)->pick($day->selectedWords(), '2026-12-13');
        $this->assertContains($quizWord?->word, ['alpha', 'beta', 'gamma']);
        $this->assertIsString($response->json('quiz.prompt'));
        $this->assertArrayNotHasKey('word', $response->json('quiz'));
        $this->assertDatabaseCount('archive', 1);
        $this->assertDatabaseHas('archive', ['word' => 'lama', 'archived_on' => '2026-12-13']);
        $this->assertDatabaseHas('debts', ['word' => 'baru']);
    }

    public function test_state_uses_validated_local_date_header(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->withHeader('X-Local-Date', '2026-12-14')->getJson('/api/state');

        $response->assertOk()->assertJsonPath('date', '2026-12-14');
    }

    public function test_far_future_local_date_header_is_rejected(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->withHeader('X-Local-Date', '2026-12-20')->getJson('/api/state');

        $response->assertUnprocessable()->assertJsonValidationErrors('local_date');
    }

    public function test_state_quiz_is_null_without_yesterday_words(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->getJson('/api/state');

        $response->assertOk()->assertJson(['quiz' => null]);
    }
}
