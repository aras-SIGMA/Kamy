<?php

namespace App\Services;

use App\Models\ArchivedDebt;
use App\Models\Debt;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class DebtService
{
    public const MAX_ACTIVE_DEBTS = 10;

    public const EXPIRY_DAYS = 3;

    public function add(string $word, string $example, string $sourceDate, string $failedOn): Debt
    {
        return DB::transaction(function () use ($word, $example, $sourceDate, $failedOn): Debt {
            $existing = Debt::where('word', $word)->first();

            if ($existing !== null) {
                $existing->update(['failed_on' => $failedOn]);

                return $existing;
            }

            while (Debt::count() >= self::MAX_ACTIVE_DEBTS) {
                $oldest = Debt::orderBy('failed_on')->orderBy('id')->firstOrFail();

                $this->archive($oldest, $failedOn);
            }

            return Debt::create([
                'word' => $word,
                'example' => $example,
                'source_date' => $sourceDate,
                'failed_on' => $failedOn,
            ]);
        });
    }

    public function clearWord(string $word): void
    {
        Debt::where('word', $word)->delete();
    }

    public function archiveExpired(string $today): void
    {
        $cutoff = Carbon::parse($today)->subDays(self::EXPIRY_DAYS)->toDateString();

        DB::transaction(function () use ($today, $cutoff): void {
            Debt::where('failed_on', '<=', $cutoff)->get()->each(
                fn (Debt $debt) => $this->archive($debt, $today),
            );
        });
    }

    private function archive(Debt $debt, string $archivedOn): void
    {
        ArchivedDebt::create([
            'word' => $debt->word,
            'example' => $debt->example,
            'source_date' => $debt->source_date,
            'failed_on' => $debt->failed_on,
            'archived_on' => $archivedOn,
        ]);

        $debt->delete();
    }
}
