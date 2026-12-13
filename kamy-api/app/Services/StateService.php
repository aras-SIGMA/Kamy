<?php

namespace App\Services;

use App\Models\ArchivedDebt;
use App\Models\Day;
use App\Models\Debt;
use App\Models\Meta;
use App\Models\Word;

class StateService
{
    public function __construct(
        private DebtService $debtService,
        private QuizService $quizService,
        private StreakService $streakService,
    ) {}

    /**
     * @return array<string, mixed>
     */
    public function current(string $today): array
    {
        $this->streakService->settleMissedDays($today);
        $this->debtService->archiveExpired($today);

        $meta = Meta::find(1);
        $currentDay = Day::where('date', $today)->first();

        return [
            'date' => $today,
            'streak' => (int) ($meta?->streak ?? 0),
            'protect' => $this->streakService->protectSnapshot($today),
            'words' => Word::orderByDesc('added_on')->orderByDesc('id')->get()->map(
                fn (Word $word): array => $this->serializeWord($word),
            )->all(),
            'day' => $currentDay === null ? null : $this->dayPayload($currentDay),
            'quiz' => $this->serializeQuiz($this->quizFor($today, $currentDay)),
            'debts' => Debt::orderBy('failed_on')->orderBy('id')->get()->map(
                fn (Debt $debt): array => [
                    'word' => $debt->word,
                    'example' => $debt->example,
                    'source_date' => $debt->source_date,
                    'failed_on' => $debt->failed_on,
                ],
            )->all(),
            'archive' => ArchivedDebt::orderByDesc('archived_on')->orderByDesc('id')->get()->map(
                fn (ArchivedDebt $debt): array => [
                    'word' => $debt->word,
                    'example' => $debt->example,
                    'source_date' => $debt->source_date,
                    'failed_on' => $debt->failed_on,
                    'archived_on' => $debt->archived_on,
                ],
            )->all(),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function dayPayload(Day $day): array
    {
        return [
            'date' => $day->date,
            'story' => $day->story,
            'word_ids' => $day->word_ids ?? [],
            'words' => $day->selectedWords()->map(
                fn (Word $word): array => $this->serializeWord($word),
            )->all(),
        ];
    }

    /**
     * @return array{word: Word, prompt: string, source_date: string}|null
     */
    public function quizFor(string $today, ?Day $day = null): ?array
    {
        $day ??= Day::where('date', $today)->first();

        if ($day === null) {
            return null;
        }

        $word = $this->quizService->pick($day->selectedWords(), $today);

        if ($word === null) {
            return null;
        }

        return [
            'word' => $word,
            'prompt' => $this->quizService->buildPrompt($word, $day->story ?? ''),
            'source_date' => $day->date,
        ];
    }

    /**
     * @param  array{word: Word, prompt: string, source_date: string}|null  $quiz
     * @return array<string, mixed>|null
     */
    private function serializeQuiz(?array $quiz): ?array
    {
        if ($quiz === null) {
            return null;
        }

        return [
            'prompt' => $quiz['prompt'],
            'source_date' => $quiz['source_date'],
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function serializeWord(Word $word): array
    {
        return [
            'id' => $word->id,
            'added_on' => $word->added_on,
            'language' => $word->language,
            'word' => $word->word,
            'meaning' => $word->meaning,
            'example' => $word->example,
        ];
    }
}
