<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreQuizAnswerRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        LocalDateRules::mergeHeader($this);
    }

    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'answer' => ['required', 'string', 'max:200'],
            'local_date' => array_merge(['sometimes'], LocalDateRules::bounds()),
        ];
    }
}
