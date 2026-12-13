<?php

namespace Database\Factories;

use App\Models\Debt;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Debt>
 */
class DebtFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'word' => fake()->word(),
            'example' => fake()->sentence(),
            'source_date' => fake()->date('Y-m-d'),
            'failed_on' => fake()->date('Y-m-d'),
        ];
    }
}
