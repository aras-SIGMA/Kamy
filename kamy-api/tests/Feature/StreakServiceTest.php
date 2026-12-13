<?php

namespace Tests\Feature;

use App\Models\Meta;
use App\Models\Word;
use App\Services\StreakService;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class StreakServiceTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_fifth_word_of_the_day_increases_streak(): void
    {
        $service = new StreakService;
        Word::factory()->count(4)->create(['added_on' => '2026-12-13']);

        $this->assertSame(0, $service->recordWordAdded('2026-12-13'));

        Word::factory()->create(['added_on' => '2026-12-13']);

        $this->assertSame(1, $service->recordWordAdded('2026-12-13'));
        $this->assertDatabaseHas('meta', [
            'streak' => 1,
            'last_completed_date' => '2026-12-13',
        ]);
    }

    public function test_sixth_word_does_not_increase_streak_again(): void
    {
        $service = new StreakService;
        Word::factory()->count(5)->create(['added_on' => '2026-12-13']);
        $service->recordWordAdded('2026-12-13');

        Word::factory()->create(['added_on' => '2026-12-13']);

        $this->assertSame(1, $service->recordWordAdded('2026-12-13'));
    }

    public function test_repeated_call_for_completed_day_keeps_streak(): void
    {
        $service = new StreakService;
        Word::factory()->count(5)->create(['added_on' => '2026-12-13']);

        $first = $service->recordWordAdded('2026-12-13');
        $second = $service->recordWordAdded('2026-12-13');

        $this->assertSame([1, 1], [$first, $second]);
        $this->assertDatabaseCount('meta', 1);
    }

    public function test_backdated_day_does_not_move_completion_marker(): void
    {
        Meta::create(['streak' => 5, 'last_completed_date' => '2026-12-13']);
        Word::factory()->count(5)->create(['added_on' => '2026-12-01']);
        $service = new StreakService;

        $streak = $service->recordWordAdded('2026-12-01');

        $this->assertSame(5, $streak);
        $this->assertDatabaseHas('meta', [
            'streak' => 5,
            'last_completed_date' => '2026-12-13',
        ]);
    }

    public function test_incomplete_past_days_consume_protect_without_resetting_streak(): void
    {
        Meta::create([
            'streak' => 3,
            'last_completed_date' => '2026-12-01',
            'last_settled_date' => '2026-12-01',
            'protect_month' => '2026-12',
            'protect_used' => 0,
        ]);
        Word::factory()->count(2)->create(['added_on' => '2026-12-02']);
        $service = new StreakService;

        $service->settleMissedDays('2026-12-04');

        $this->assertDatabaseHas('meta', [
            'streak' => 3,
            'protect_used' => 2,
            'last_settled_date' => '2026-12-03',
        ]);
    }

    public function test_protect_quota_runs_out_and_resets_streak(): void
    {
        Meta::create([
            'streak' => 7,
            'last_completed_date' => '2026-12-01',
            'last_settled_date' => '2026-12-04',
            'protect_month' => '2026-12',
            'protect_used' => 5,
        ]);
        $service = new StreakService;

        $service->settleMissedDays('2026-12-06');

        $this->assertDatabaseHas('meta', [
            'streak' => 0,
            'last_completed_date' => null,
            'protect_used' => 5,
        ]);
    }

    public function test_new_month_refills_protect_quota(): void
    {
        Meta::create([
            'streak' => 4,
            'last_completed_date' => '2026-11-20',
            'last_settled_date' => '2026-11-30',
            'protect_month' => '2026-11',
            'protect_used' => 5,
        ]);
        Word::factory()->create(['added_on' => '2026-12-01']);
        $service = new StreakService;

        $service->settleMissedDays('2026-12-02');

        $this->assertDatabaseHas('meta', [
            'streak' => 4,
            'protect_month' => '2026-12',
            'protect_used' => 1,
        ]);
    }

    public function test_protect_snapshot_reports_remaining_quota(): void
    {
        Meta::create([
            'streak' => 2,
            'protect_month' => '2026-12',
            'protect_used' => 3,
        ]);

        $snapshot = (new StreakService)->protectSnapshot('2026-12-13');

        $this->assertSame([
            'month' => '2026-12',
            'used' => 3,
            'remaining' => 2,
            'limit' => 5,
        ], $snapshot);
    }

    public function test_long_gap_settlement_uses_one_aggregate_query(): void
    {
        Meta::create([
            'streak' => 4,
            'last_completed_date' => '2025-01-01',
            'last_settled_date' => '2025-01-01',
        ]);
        DB::enableQueryLog();

        (new StreakService)->settleMissedDays('2026-12-13');

        $aggregateQueries = collect(DB::getQueryLog())->filter(
            fn (array $query): bool => str_contains(strtolower($query['query']), 'group by'),
        );
        $this->assertCount(1, $aggregateQueries);
        $this->assertDatabaseHas('meta', ['last_settled_date' => '2026-12-12']);
    }

    public function test_settlement_does_not_move_backwards_when_local_date_is_behind(): void
    {
        Meta::create([
            'streak' => 4,
            'last_completed_date' => '2026-12-14',
            'last_settled_date' => '2026-12-14',
        ]);

        (new StreakService)->settleMissedDays('2026-12-13');

        $this->assertDatabaseHas('meta', ['last_settled_date' => '2026-12-14']);
    }
}
