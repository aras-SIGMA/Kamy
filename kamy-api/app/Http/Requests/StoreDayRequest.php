<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreDayRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        $this->merge(['date' => $this->route('date')]);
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
            'date' => array_merge(['required'], LocalDateRules::bounds()),
            'word' => ['sometimes', 'array', 'required_without:story', 'prohibits:story,word_ids'],
            'word.language' => ['required_with:word', 'string', 'max:80'],
            'word.word' => ['required_with:word', 'string', 'max:120'],
            'word.meaning' => ['required_with:word', 'string', 'max:1000'],
            'word.example' => ['required_with:word', 'string', 'max:2000'],
            'story' => ['sometimes', 'string', 'max:4000', 'required_without:word', 'prohibits:word'],
            'word_ids' => ['required_with:story', 'array', 'min:1', 'max:10'],
            'word_ids.*' => ['required_with:word_ids', 'integer', 'exists:words,id'],
        ];
    }
}
