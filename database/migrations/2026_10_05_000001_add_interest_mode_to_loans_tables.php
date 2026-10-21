<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('loan_applications', function (Blueprint $table) {
            $table->string('interest_mode', 20)->default('percentage')->after('requested_term');
            $table->decimal('interest_rate', 8, 2)->nullable()->after('interest_mode');
            $table->decimal('fixed_interest_amount', 14, 2)->nullable()->after('interest_rate');
        });

        Schema::table('loans', function (Blueprint $table) {
            $table->string('interest_mode', 20)->default('percentage')->after('interest_type');
            $table->decimal('fixed_interest_amount', 14, 2)->nullable()->after('interest_mode');
        });

        Schema::table('loan_products', function (Blueprint $table) {
            $table->string('interest_mode', 20)->default('percentage')->after('interest_type');
            $table->decimal('fixed_interest_amount', 14, 2)->nullable()->after('interest_mode');
        });
    }

    public function down(): void
    {
        Schema::table('loan_applications', function (Blueprint $table) {
            $table->dropColumn(['interest_mode', 'interest_rate', 'fixed_interest_amount']);
        });

        Schema::table('loans', function (Blueprint $table) {
            $table->dropColumn(['interest_mode', 'fixed_interest_amount']);
        });

        Schema::table('loan_products', function (Blueprint $table) {
            $table->dropColumn(['interest_mode', 'fixed_interest_amount']);
        });
    }
};
