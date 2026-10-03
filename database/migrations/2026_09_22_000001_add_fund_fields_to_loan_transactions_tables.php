<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('loan_transactions', function (Blueprint $table) {
            $table->decimal('gross_amount', 14, 2)->nullable()->after('amount');
            $table->decimal('fund_amount', 12, 2)->default(0)->after('gross_amount');
            $table->foreignId('fund_transaction_id')->nullable()->after('fund_amount')->constrained('fund_transactions')->nullOnDelete();
        });

        Schema::table('fund_transactions', function (Blueprint $table) {
            $table->foreignId('loan_id')->nullable()->after('savings_transaction_id')->constrained('loans')->nullOnDelete();
            $table->foreignId('loan_transaction_id')->nullable()->after('loan_id')->constrained('loan_transactions')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('fund_transactions', function (Blueprint $table) {
            $table->dropConstrainedForeignId('loan_transaction_id');
            $table->dropConstrainedForeignId('loan_id');
        });

        Schema::table('loan_transactions', function (Blueprint $table) {
            $table->dropConstrainedForeignId('fund_transaction_id');
            $table->dropColumn(['gross_amount', 'fund_amount']);
        });
    }
};
