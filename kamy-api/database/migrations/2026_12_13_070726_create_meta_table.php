<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('meta', function (Blueprint $table): void {
            $table->id();
            $table->unsignedInteger('streak')->default(0);
            $table->string('last_completed_date', 10)->nullable();
            $table->string('last_settled_date', 10)->nullable();
            $table->string('protect_month', 7)->nullable();
            $table->unsignedTinyInteger('protect_used')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('meta');
    }
};
