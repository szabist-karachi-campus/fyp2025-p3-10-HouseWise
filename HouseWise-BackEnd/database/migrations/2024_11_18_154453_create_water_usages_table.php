<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateWaterUsagesTable extends Migration
{
    public function up()
    {
        Schema::create('water_usages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->decimal('flow_rate', 10, 2)->nullable();
            $table->decimal('volume', 10, 2)->nullable();
            $table->decimal('payable_amount', 10, 2)->default(0);
            $table->decimal('paid_amount', 10, 2)->nullable(); // Add paid amount column
            $table->timestamp('paid_date')->nullable(); // Payment date column
            $table->boolean('is_paid')->default(false); // Payment status
            $table->date('usage_date');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('water_usages');
    }
}
