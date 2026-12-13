<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StateRequest extends FormRequest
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
            'local_date' => array_merge(['sometimes'], LocalDateRules::bounds()),
        ];
    }
}
