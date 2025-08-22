<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
   public function up(): void
{
    Schema::table('maintenance_requests', function (Blueprint $table) {
        $table->string('req_status')->default('pending')->after('is_closed');
    });
}

public function down(): void
{
    Schema::table('maintenance_requests', function (Blueprint $table) {
        $table->dropColumn('req_status');
    });
}

};
