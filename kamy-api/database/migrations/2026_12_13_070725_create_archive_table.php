<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('archive', function (Blueprint $table): void {
            $table->id();
            $table->string('word');
            $table->text('example');
            $table->string('source_date', 10);
            $table->string('failed_on', 10);
            $table->string('archived_on', 10);
            $table->timestamps();

            $table->index('archived_on');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('archive');
    }
};
