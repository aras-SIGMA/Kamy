<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreDayRequest;
use App\Services\RangkaiService;
use App\Services\StateService;
use App\Services\VocabularyService;
use Illuminate\Http\JsonResponse;

class DayController extends Controller
{
    public function update(
        StoreDayRequest $request,
        VocabularyService $vocabularyService,
        RangkaiService $rangkaiService,
        StateService $stateService,
    ): JsonResponse {
        $data = $request->validated();

        if (isset($data['word'])) {
            $vocabularyService->add($data['date'], $data['word']);
        } else {
            $rangkaiService->save($data['date'], $data['word_ids'], $data['story']);
        }

        return response()->json($stateService->current($data['date']));
    }
}
