<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\LocalDateRules;
use App\Http\Requests\StateRequest;
use App\Services\StateService;
use Illuminate\Http\JsonResponse;

class StateController extends Controller
{
    public function show(StateRequest $request, StateService $stateService): JsonResponse
    {
        return response()->json($stateService->current(LocalDateRules::resolve($request->validated())));
    }
}
