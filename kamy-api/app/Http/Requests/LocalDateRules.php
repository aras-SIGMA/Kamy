<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Carbon;

final class LocalDateRules
{
    public const HEADER = 'X-Local-Date';

    /**
     * Tanggal perangkat boleh selisih satu hari dari tanggal server karena
     * perbedaan zona waktu, tetapi tidak lebih jauh dari itu.
     *
     * @return array<int, string>
     */
    public static function bounds(): array
    {
        return [
            'date_format:Y-m-d',
            'after_or_equal:'.Carbon::today()->subDay()->toDateString(),
            'before_or_equal:'.Carbon::today()->addDay()->toDateString(),
        ];
    }

    public static function mergeHeader(FormRequest $request): void
    {
        $header = $request->header(self::HEADER);

        if (is_string($header) && $header !== '') {
            $request->merge(['local_date' => $header]);
        }
    }

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function resolve(array $validated): string
    {
        $localDate = $validated['local_date'] ?? null;

        return is_string($localDate) && $localDate !== ''
            ? $localDate
            : Carbon::today()->toDateString();
    }
}
