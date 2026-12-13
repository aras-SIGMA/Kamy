<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\LocalDateRules;
use App\Http\Requests\StoreQuizAnswerRequest;
use App\Services\DebtService;
use App\Services\QuizService;
use App\Services\StateService;
use Illuminate\Http\JsonResponse;

class QuizController extends Controller
{
    public function answer(
        StoreQuizAnswerRequest $request,
        DebtService $debtService,
        QuizService $quizService,
        StateService $stateService,
    ): JsonResponse {
        $today = LocalDateRules::resolve($request->validated());
        $quiz = $stateService->quizFor($today);

        if ($quiz === null) {
            return response()->json(['message' => 'Belum ada tes untuk hari ini.'], 422);
        }

        $word = $quiz['word'];

        if ($quizService->isCorrect($request->validated()['answer'], $word)) {
            $debtService->clearWord($word->word);
        } else {
            $debtService->add($word->word, $word->example, $quiz['source_date'], $today);
        }

        return response()->json($stateService->current($today));
    }
}
