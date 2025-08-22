<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
public function up(): void
{
    Schema::table('maintenance_requests', function (Blueprint $table) {
        $table->binary('photo_blob')->nullable()->after('remarks'); // Add blob column
    });
}

public function down(): void
{
    Schema::table('maintenance_requests', function (Blueprint $table) {
        $table->dropColumn('photo_blob');
    });
}

};
