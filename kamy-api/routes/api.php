<?php

use App\Http\Controllers\Api\DayController;
use App\Http\Controllers\Api\QuizController;
use App\Http\Controllers\Api\StateController;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Route;

Route::get('/health', function (): JsonResponse {
    return response()->json(['status' => 'ok']);
});

Route::get('/state', [StateController::class, 'show']);
Route::put('/days/{date}', [DayController::class, 'update']);
Route::post('/quiz/answer', [QuizController::class, 'answer']);
