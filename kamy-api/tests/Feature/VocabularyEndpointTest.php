<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class VocabularyEndpointTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_adding_one_word_stores_all_required_fields(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->putJson('/api/days/2026-12-13', $this->payload([
            'language' => '日本語',
            'word' => '偶然',
            'meaning' => 'kebetulan',
            'example' => '偶然に会った。',
        ]));

        $response->assertOk()
            ->assertJsonPath('date', '2026-12-13')
            ->assertJsonPath('streak', 0)
            ->assertJsonCount(1, 'words')
            ->assertJsonPath('words.0.language', '日本語')
            ->assertJsonPath('words.0.example', '偶然に会った。');
        $this->assertDatabaseCount('words', 1);
        $this->assertDatabaseHas('words', [
            'added_on' => '2026-12-13',
            'word' => '偶然',
            'meaning' => 'kebetulan',
        ]);
    }

    public function test_fifth_word_of_the_day_raises_streak_once(): void
    {
        $this->travelTo('2026-12-13');

        foreach (range(1, 4) as $index) {
            $this->putJson('/api/days/2026-12-13', $this->payload(['word' => 'w'.$index]));
        }

        $this->assertSame(0, $this->getJson('/api/state')->json('streak'));

        $response = $this->putJson('/api/days/2026-12-13', $this->payload(['word' => 'w5']));

        $response->assertOk()->assertJsonPath('streak', 1);
        $this->assertDatabaseHas('meta', [
            'streak' => 1,
            'last_completed_date' => '2026-12-13',
        ]);
    }

    public function test_sixth_word_does_not_raise_streak_again(): void
    {
        $this->travelTo('2026-12-13');

        foreach (range(1, 5) as $index) {
            $this->putJson('/api/days/2026-12-13', $this->payload(['word' => 'w'.$index]));
        }
        $response = $this->putJson('/api/days/2026-12-13', $this->payload(['word' => 'w6']));

        $response->assertOk()
            ->assertJsonPath('streak', 1)
            ->assertJsonCount(6, 'words');
    }

    public function test_response_state_uses_requested_local_date(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->putJson('/api/days/2026-12-14', $this->payload(['word' => 'lintas']));

        $response->assertOk()
            ->assertJsonPath('date', '2026-12-14')
            ->assertJsonPath('words.0.added_on', '2026-12-14');
        $this->assertDatabaseHas('words', ['word' => 'lintas', 'added_on' => '2026-12-14']);
    }

    public function test_far_future_date_is_rejected_without_writing(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->putJson('/api/days/2026-12-20', $this->payload(['word' => 'masa-depan']));

        $response->assertUnprocessable()->assertJsonValidationErrors('date');
        $this->assertDatabaseCount('words', 0);
    }

    public function test_incomplete_word_is_rejected_without_writing(): void
    {
        $this->travelTo('2026-12-13');

        $response = $this->putJson('/api/days/2026-12-13', $this->payload(['meaning' => '']));

        $response->assertUnprocessable()->assertJsonValidationErrors('word.meaning');
        $this->assertDatabaseCount('words', 0);
    }

    /**
     * @param  array<string, string>  $overrides
     * @return array<string, array<string, string>>
     */
    private function payload(array $overrides = []): array
    {
        return [
            'word' => array_merge([
                'language' => 'Inggris',
                'word' => 'serendipity',
                'meaning' => 'kebetulan bahagia',
                'example' => 'I found serendipity.',
            ], $overrides),
        ];
    }
}
