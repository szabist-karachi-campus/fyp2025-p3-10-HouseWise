<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up()
    {
        Schema::create('notices', function (Blueprint $table) {
            $table->id();
            $table->string('title'); // Notice title
            $table->text('content'); // Notice content
            $table->foreignId('created_by')->constrained('users')->onDelete('cascade'); // Creator (Admin)
            $table->boolean('is_active')->default(true); // Whether the notice is active
            $table->timestamps();
        });
    }
    
    

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('notices');
    }
};
