<?php

namespace Database\Factories;

use App\Models\ArchivedDebt;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<ArchivedDebt>
 */
class ArchivedDebtFactory extends Factory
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
            'archived_on' => fake()->date('Y-m-d'),
        ];
    }
}
