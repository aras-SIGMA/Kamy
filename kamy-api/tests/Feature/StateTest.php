<?php

namespace Tests\Feature;

use App\Models\ArchivedDebt;
use App\Models\Day;
use App\Models\Debt;
use App\Models\Word;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StateTest extends TestCase
{
    use RefreshDatabase;

    public function test_day_stores_selected_words_and_story(): void
    {
        $words = Word::factory()->count(5)->create(['added_on' => '2026-12-13']);
        $day = Day::factory()->create([
            'date' => '2026-12-13',
            'story' => 'Satu cerita dari lima kata.',
            'word_ids' => $words->pluck('id')->all(),
        ]);

        $this->assertDatabaseCount('words', 5);
        $this->assertCount(5, $day->selectedWords());
        $this->assertSame('2026-12-13', $day->date);
    }

    public function test_duplicate_day_date_is_rejected(): void
    {
        Day::factory()->create(['date' => '2026-12-13']);

        try {
            Day::factory()->create(['date' => '2026-12-13']);
            $this->fail('Duplikat tanggal seharusnya ditolak.');
        } catch (QueryException) {
            $this->assertDatabaseCount('days', 1);
        }
    }

    public function test_debt_and_archive_are_stored_separately(): void
    {
        Debt::factory()->create(['word' => 'serendipity', 'failed_on' => '2026-12-13']);
        ArchivedDebt::factory()->create(['word' => 'ephemeral', 'archived_on' => '2026-12-16']);

        $this->assertDatabaseHas('debts', ['word' => 'serendipity']);
        $this->assertDatabaseHas('archive', ['word' => 'ephemeral']);
        $this->assertDatabaseCount('debts', 1);
        $this->assertDatabaseCount('archive', 1);
    }
}
