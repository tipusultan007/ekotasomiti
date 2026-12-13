<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Introduces the member "account" (passbook / khata).
 *
 * - An account belongs to one member and one area, and carries a number that is
 *   unique inside that area (another area can reuse the same number).
 * - Savings accounts, loans and loan applications point to an account; several
 *   products can share one account number.
 * - members.member_no and savings_accounts.account_no are kept for one release as
 *   legacy_* columns so the old numbers can be checked; loans.loan_no stays as the
 *   loan's internal unique reference (used by cash-book entries).
 *
 * Existing data: one account per member per area, numbered per area in order of
 * the earliest opening date.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('member_id')->constrained()->cascadeOnDelete();
            $table->foreignId('area_id')->nullable()->constrained()->nullOnDelete();
            $table->unsignedInteger('account_no');
            $table->enum('status', ['active', 'closed'])->default('active');
            $table->date('opened_at');
            $table->date('closed_at')->nullable();
            $table->string('notes')->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();

            $table->unique(['area_id', 'account_no']);
            $table->index(['member_id', 'status']);
        });

        foreach (['savings_accounts', 'loans', 'loan_applications'] as $tableName) {
            Schema::table($tableName, function (Blueprint $table) {
                $table->foreignId('account_id')->nullable()->after('id')->constrained('accounts')->nullOnDelete();
            });
        }

        $this->backfill();

        Schema::table('members', function (Blueprint $table) {
            $table->renameColumn('member_no', 'legacy_member_no');
        });
        Schema::table('members', function (Blueprint $table) {
            $table->string('legacy_member_no')->nullable()->change();
        });

        Schema::table('savings_accounts', function (Blueprint $table) {
            $table->dropIndex('idx_savings_acc_area_stat_accno');
        });
        Schema::table('savings_accounts', function (Blueprint $table) {
            $table->renameColumn('account_no', 'legacy_account_no');
        });
        Schema::table('savings_accounts', function (Blueprint $table) {
            $table->string('legacy_account_no')->nullable()->change();
            $table->index(['area_id', 'status', 'account_id'], 'idx_savings_acc_area_status_account');
        });
    }

    public function down(): void
    {
        Schema::table('savings_accounts', function (Blueprint $table) {
            $table->dropIndex('idx_savings_acc_area_status_account');
            $table->renameColumn('legacy_account_no', 'account_no');
        });
        Schema::table('savings_accounts', function (Blueprint $table) {
            $table->index(['area_id', 'status', 'account_no'], 'idx_savings_acc_area_stat_accno');
        });
        Schema::table('members', function (Blueprint $table) {
            $table->renameColumn('legacy_member_no', 'member_no');
        });

        foreach (['savings_accounts', 'loans', 'loan_applications'] as $tableName) {
            Schema::table($tableName, function (Blueprint $table) {
                $table->dropConstrainedForeignId('account_id');
            });
        }

        Schema::dropIfExists('accounts');
        DB::table('account_sequences')->where('key', 'like', 'account_area_%')->delete();
    }

    private function backfill(): void
    {
        // Every (member, area) pair that owns a product, with its earliest opening date.
        $pairs = DB::query()->fromSub(
            DB::table('savings_accounts')->select('member_id', 'area_id', DB::raw('opening_date as opened'))
                ->unionAll(DB::table('loans')->select('member_id', 'area_id', DB::raw('COALESCE(disbursement_date, DATE(created_at)) as opened')))
                ->unionAll(DB::table('loan_applications')->whereNotIn('status', ['disbursed', 'rejected', 'cancelled'])
                    ->select('member_id', 'area_id', DB::raw('application_date as opened'))),
            'p'
        )->select('member_id', 'area_id', DB::raw('MIN(opened) as opened'))
            ->groupBy('member_id', 'area_id')
            ->orderBy('opened')->orderBy('member_id')
            ->get();

        $next = [];
        $now = now();

        foreach ($pairs as $pair) {
            $areaKey = $pair->area_id ?? 0;
            $next[$areaKey] = ($next[$areaKey] ?? 0) + 1;

            $accountId = DB::table('accounts')->insertGetId([
                'member_id' => $pair->member_id,
                'area_id' => $pair->area_id,
                'account_no' => $next[$areaKey],
                'status' => 'active',
                'opened_at' => $pair->opened ?? $now->toDateString(),
                'created_at' => $now,
                'updated_at' => $now,
            ]);

            foreach (['savings_accounts', 'loans', 'loan_applications'] as $tableName) {
                DB::table($tableName)
                    ->where('member_id', $pair->member_id)
                    ->where(fn ($q) => $pair->area_id === null ? $q->whereNull('area_id') : $q->where('area_id', $pair->area_id))
                    ->update(['account_id' => $accountId]);
            }
        }

        foreach ($next as $areaKey => $last) {
            DB::table('account_sequences')->updateOrInsert(
                ['key' => 'account_area_' . $areaKey],
                ['prefix' => '', 'last_number' => $last, 'length' => 5, 'created_at' => $now, 'updated_at' => $now]
            );
        }

        // An account whose products are all closed is closed too.
        DB::table('accounts')->whereNotExists(fn ($q) => $q->from('savings_accounts')
            ->whereColumn('savings_accounts.account_id', 'accounts.id')->where('status', 'active'))
            ->whereNotExists(fn ($q) => $q->from('loans')
                ->whereColumn('loans.account_id', 'accounts.id')->whereIn('status', ['active', 'disbursed', 'overdue']))
            ->whereNotExists(fn ($q) => $q->from('loan_applications')
                ->whereColumn('loan_applications.account_id', 'accounts.id')->whereNotIn('status', ['disbursed', 'rejected', 'cancelled']))
            ->update(['status' => 'closed', 'closed_at' => $now->toDateString()]);
    }
};
