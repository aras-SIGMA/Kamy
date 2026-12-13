<?php

namespace Tests\Feature;

use App\Models\Debt;
use App\Services\DebtService;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class DebtServiceTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_debt_is_active_on_day_three_and_archived_on_day_four(): void
    {
        Debt::factory()->create([
            'word' => 'serendipity',
            'example' => 'I found serendipity.',
            'source_date' => '2026-12-09',
            'failed_on' => '2026-12-10',
        ]);
        $service = new DebtService;

        $service->archiveExpired('2026-12-12');
        $this->assertDatabaseCount('debts', 1);

        $service->archiveExpired('2026-12-13');

        $this->assertDatabaseCount('debts', 0);
        $this->assertDatabaseHas('archive', [
            'word' => 'serendipity',
            'archived_on' => '2026-12-13',
        ]);
    }

    public function test_failing_the_same_word_again_refreshes_one_debt(): void
    {
        $service = new DebtService;
        $first = $service->add('serendipity', 'I found serendipity.', '2026-12-11', '2026-12-12');

        $second = $service->add('serendipity', 'I tried serendipity.', '2026-12-13', '2026-12-13');

        $this->assertSame($first->id, $second->id);
        $this->assertDatabaseCount('debts', 1);
        $this->assertDatabaseHas('debts', [
            'word' => 'serendipity',
            'example' => 'I found serendipity.',
            'source_date' => '2026-12-11',
            'failed_on' => '2026-12-13',
        ]);
    }

    public function test_eleventh_debt_archives_oldest_and_keeps_ten_active(): void
    {
        foreach (range(1, 10) as $day) {
            $date = '2026-12-'.str_pad((string) $day, 2, '0', STR_PAD_LEFT);

            Debt::factory()->create([
                'word' => 'w'.$day,
                'example' => 'Sentence '.$day.'.',
                'source_date' => $date,
                'failed_on' => $date,
            ]);
        }
        $service = new DebtService;

        $service->add('w11', 'Sentence 11.', '2026-12-11', '2026-12-11');

        $this->assertDatabaseCount('debts', 10);
        $this->assertDatabaseCount('archive', 1);
        $this->assertDatabaseHas('archive', ['word' => 'w1']);
    }

    public function test_add_reduces_overfull_debt_list_to_ten(): void
    {
        foreach (range(1, 12) as $day) {
            $date = '2026-12-'.str_pad((string) $day, 2, '0', STR_PAD_LEFT);

            Debt::factory()->create([
                'word' => 'w'.$day,
                'example' => 'Sentence '.$day.'.',
                'source_date' => $date,
                'failed_on' => $date,
            ]);
        }
        $service = new DebtService;

        $service->add('w13', 'Sentence 13.', '2026-12-13', '2026-12-13');

        $this->assertDatabaseCount('debts', 10);
        $this->assertDatabaseCount('archive', 3);
        $this->assertDatabaseHas('archive', ['word' => 'w1']);
        $this->assertDatabaseHas('debts', ['word' => 'w13']);
    }

    public function test_archiving_twice_does_not_duplicate_archive_rows(): void
    {
        Debt::factory()->create([
            'word' => 'serendipity',
            'failed_on' => '2026-12-10',
        ]);
        $service = new DebtService;

        $service->archiveExpired('2026-12-13');
        $service->archiveExpired('2026-12-13');

        $this->assertDatabaseCount('debts', 0);
        $this->assertDatabaseCount('archive', 1);
    }

    public function test_clearing_debt_removes_only_matching_word(): void
    {
        Debt::factory()->create([
            'word' => 'serendipity',
            'source_date' => '2026-12-08',
            'failed_on' => '2026-12-12',
        ]);
        Debt::factory()->create([
            'word' => 'ephemeral',
            'source_date' => '2026-12-09',
            'failed_on' => '2026-12-12',
        ]);
        $service = new DebtService;

        $service->clearWord('serendipity');

        $this->assertDatabaseCount('debts', 1);
        $this->assertDatabaseHas('debts', ['word' => 'ephemeral']);
        $this->assertDatabaseMissing('debts', ['word' => 'serendipity']);
        $this->assertDatabaseCount('archive', 0);
    }
}
