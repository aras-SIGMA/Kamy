<?php

namespace Tests\Feature;

use App\Models\Day;
use App\Models\Word;
use App\Services\QuizService;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class RangkaiEndpointTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_saving_selected_words_and_story_updates_state(): void
    {
        $this->travelTo('2026-12-13');
        $words = Word::factory()->count(3)->create(['added_on' => '2026-12-13']);
        $ids = $words->pluck('id')->all();

        $response = $this->putJson('/api/days/2026-12-13', [
            'word_ids' => $ids,
            'story' => 'Cerita yang sudah disusun.',
        ]);

        $response->assertOk()
            ->assertJsonPath('day.date', '2026-12-13')
            ->assertJsonPath('day.story', 'Cerita yang sudah disusun.')
            ->assertJsonCount(3, 'day.words');
        $this->assertDatabaseHas('days', [
            'date' => '2026-12-13',
            'story' => 'Cerita yang sudah disusun.',
        ]);
    }

    public function test_updating_same_date_keeps_one_day_record(): void
    {
        $this->travelTo('2026-12-13');
        $words = Word::factory()->count(2)->create(['added_on' => '2026-12-13']);

        $this->putJson('/api/days/2026-12-13', [
            'word_ids' => [$words[0]->id],
            'story' => 'Versi pertama.',
        ]);
        $response = $this->putJson('/api/days/2026-12-13', [
            'word_ids' => [$words[1]->id],
            'story' => 'Versi kedua.',
        ]);

        $response->assertOk()->assertJsonPath('day.story', 'Versi kedua.');
        $this->assertDatabaseCount('days', 1);
        $this->assertSame([$words[1]->id], Day::first()->word_ids);
    }

    public function test_unknown_word_id_is_rejected(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->putJson('/api/days/2026-12-13', [
            'word_ids' => [999],
            'story' => 'Cerita.',
        ]);

        $response->assertUnprocessable()->assertJsonValidationErrors('word_ids.0');
        $this->assertDatabaseCount('days', 0);
    }

    public function test_empty_story_is_rejected(): void
    {
        $this->travelTo('2026-12-13');
        $word = Word::factory()->create(['added_on' => '2026-12-13']);

        $response = $this->putJson('/api/days/2026-12-13', [
            'word_ids' => [$word->id],
            'story' => '',
        ]);

        $response->assertUnprocessable()->assertJsonValidationErrors('story');
        $this->assertDatabaseCount('days', 0);
    }

    public function test_mixed_word_and_story_payload_is_rejected_without_writing(): void
    {
        $this->travelTo('2026-12-13');
        $word = Word::factory()->create(['added_on' => '2026-12-13']);

        $response = $this->putJson('/api/days/2026-12-13', [
            'word' => [
                'language' => 'Inggris',
                'word' => 'alpha',
                'meaning' => 'awal',
                'example' => 'Alpha.',
            ],
            'word_ids' => [$word->id],
            'story' => 'Cerita campuran.',
        ]);

        $response->assertUnprocessable();
        $this->assertDatabaseCount('words', 1);
        $this->assertDatabaseCount('days', 0);
    }

    public function test_quiz_uses_words_selected_in_todays_story(): void
    {
        $this->travelTo('2026-12-13');
        $words = collect(['Alpha', 'Beta', 'Gamma'])->map(
            fn (string $name): Word => Word::factory()->create([
                'added_on' => '2026-12-13',
                'word' => $name,
                'example' => $name.' example.',
            ]),
        );
        $this->putJson('/api/days/2026-12-13', [
            'word_ids' => $words->pluck('id')->all(),
            'story' => 'Alpha beta gamma.',
        ]);

        $response = $this->getJson('/api/state');

        $response->assertOk()->assertJsonPath('quiz.source_date', '2026-12-13');
        $day = Day::where('date', '2026-12-13')->firstOrFail();
        $quizWord = app(QuizService::class)->pick($day->selectedWords(), '2026-12-13');
        $this->assertContains($quizWord?->word, $words->pluck('word')->all());
        $this->assertStringContainsString('____', $response->json('quiz.prompt'));
        $this->assertArrayNotHasKey('word', $response->json('quiz'));
    }

    public function test_quiz_prompt_falls_back_to_original_example(): void
    {
        $this->travelTo('2026-12-13');
        $word = Word::factory()->create([
            'added_on' => '2026-12-13',
            'word' => 'serendipity',
            'example' => 'I found serendipity.',
        ]);
        $this->putJson('/api/days/2026-12-13', [
            'word_ids' => [$word->id],
            'story' => 'Nothing here.',
        ]);

        $this->assertSame(
            'I found ____.',
            $this->getJson('/api/state')->json('quiz.prompt'),
        );
    }
}
