<?php

namespace Database\Factories;

use App\Models\Word;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Word>
 */
class WordFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'added_on' => fake()->date('Y-m-d'),
            'language' => 'Indonesia',
            'word' => fake()->word(),
            'meaning' => fake()->sentence(),
            'example' => fake()->sentence(),
        ];
    }
}
