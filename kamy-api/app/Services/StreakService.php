<?php

namespace App\Services;

use App\Models\Meta;
use App\Models\Word;
use Illuminate\Support\Carbon;

class StreakService
{
    public const REQUIRED_WORDS = 5;

    public const MONTHLY_PROTECT = 5;

    public function recordWordAdded(string $date): int
    {
        $meta = $this->ensureMeta($date);
        $this->settleMissedDays($date, $meta);

        $count = Word::where('added_on', $date)->count();

        if (
            $count === self::REQUIRED_WORDS
            && ($meta->last_completed_date === null || $date > $meta->last_completed_date)
        ) {
            $meta->streak += 1;
            $meta->last_completed_date = $date;
            $meta->save();
        }

        return $meta->streak;
    }

    public function settleMissedDays(string $today, ?Meta $meta = null): void
    {
        $meta ??= $this->ensureMeta($today);
        $end = Carbon::parse($today)->subDay();

        if ($meta->last_settled_date === null) {
            $meta->last_settled_date = $today;
            $meta->save();

            return;
        }

        $start = Carbon::parse($meta->last_settled_date)->addDay();

        if ($start->gt($end)) {
            return;
        }

        $counts = Word::query()
            ->selectRaw('added_on, count(*) as total')
            ->whereBetween('added_on', [$start->toDateString(), $end->toDateString()])
            ->groupBy('added_on')
            ->pluck('total', 'added_on');

        $cursor = $start->copy();

        while ($cursor->lte($end)) {
            $date = $cursor->toDateString();

            if ((int) ($counts[$date] ?? 0) < self::REQUIRED_WORDS) {
                $this->consumeProtect($meta, $date);
            }

            $cursor->addDay();
        }

        $meta->last_settled_date = $end->toDateString();
        $meta->save();
    }

    /**
     * @return array{month: string, used: int, remaining: int, limit: int}
     */
    public function protectSnapshot(string $today): array
    {
        $meta = Meta::find(1);
        $month = substr($today, 0, 7);
        $used = $meta !== null && $meta->protect_month === $month
            ? (int) $meta->protect_used
            : 0;

        return [
            'month' => $month,
            'used' => $used,
            'remaining' => max(0, self::MONTHLY_PROTECT - $used),
            'limit' => self::MONTHLY_PROTECT,
        ];
    }

    private function consumeProtect(Meta $meta, string $date): void
    {
        $month = substr($date, 0, 7);

        if ($meta->protect_month !== $month) {
            $meta->protect_month = $month;
            $meta->protect_used = 0;
        }

        if ($meta->protect_used < self::MONTHLY_PROTECT) {
            $meta->protect_used += 1;

            return;
        }

        $meta->streak = 0;
        $meta->last_completed_date = null;
    }

    private function ensureMeta(string $today): Meta
    {
        $meta = Meta::find(1);

        if ($meta === null) {
            $meta = new Meta;
            $meta->id = 1;
            $meta->streak = 0;
            $meta->protect_used = 0;
            $meta->last_settled_date = $today;
            $meta->save();
        }

        return $meta;
    }
}
