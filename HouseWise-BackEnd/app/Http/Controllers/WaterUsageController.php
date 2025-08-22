<?php

namespace App\Http\Controllers;

use App\Models\WaterUsage;
use App\Models\User;
// use Auth;
use Illuminate\Http\Request;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class WaterUsageController extends Controller
{
    
    public function getUserBillHistory(Request $request)
{
    $userId = Auth::id(); // Authenticated user

    $history = DB::table('water_usages as w1')
        ->select(
            'w1.id',
            'w1.user_id',
            'w1.flow_rate',
            'monthly.volume_sum as volume',
            'w1.payable_amount',
            'w1.paid_amount',
            'w1.paid_date',
            'w1.is_paid',
            'w1.usage_date'
        )
        ->join(DB::raw('(
            SELECT 
                MAX(usage_date) as latest_date,
                YEAR(usage_date) as y,
                MONTH(usage_date) as m,
                SUM(volume) as volume_sum
            FROM water_usages
            WHERE user_id = ' . $userId . '
            GROUP BY YEAR(usage_date), MONTH(usage_date)
        ) as monthly'), function($join) {
            $join->on(DB::raw('YEAR(w1.usage_date)'), '=', 'monthly.y')
                 ->on(DB::raw('MONTH(w1.usage_date)'), '=', 'monthly.m')
                 ->on('w1.usage_date', '=', 'monthly.latest_date');
        })
        ->where('w1.user_id', $userId)
        ->where('w1.is_paid', 1)   // Only paid bills
        ->orderBy('w1.usage_date', 'desc')
        ->get();

    // Apply tariff calculation if needed (though payable_amount for paid bills is usually 0 or fixed)
    // But since all are paid, per your earlier logic payable_amount = 0 for is_paid=1
    // So override payable_amount to 0 just to be consistent:
    $history = $history->map(function($record) {
        $record->payable_amount = 0;
        return $record;
    });

    return response()->json($history);
}

    
    
    public function recordUsage(Request $request)
    {
        $request->validate([
            'user_id' => 'required|exists:users,id',
            'flow_rate' => 'nullable|numeric',
            'volume' => 'required|numeric',
        ]);

        $usage = WaterUsage::create([
            'user_id' => $request->user_id,
            'flow_rate' => $request->flow_rate,
            'volume' => $request->volume,
            'usage_date' => now(),
        ]);

        return response()->json(['message' => 'Usage recorded successfully!', 'usage' => $usage], 201);
    }

    /**
     * Set the bill amount for a user.
     */
    public function setBill(Request $request, $userId)
{
    $request->validate([
        'payable_amount' => 'required|numeric|gt:0',
    ]);

    $currentMonthStart = Carbon::now()->startOfMonth();
    $currentMonthEnd = Carbon::now()->endOfMonth();

    // Check if a valid bill already exists (payable_amount >= 1)
    $existingValidBill = WaterUsage::where('user_id', $userId)
        ->whereBetween('usage_date', [$currentMonthStart, $currentMonthEnd])
        ->where('payable_amount', '>=', 1)
        ->first();

    if ($existingValidBill) {
        return response()->json([
            'message' => 'A valid bill already exists for this month!',
            'existing_bill' => $existingValidBill
        ], 400);
    }

    

    // Get all usage records that are either:
    // 1. payable_amount is null OR
    // 2. payable_amount < 1
    // AND have measurable water usage (volume > 0)
    $usageRecords = WaterUsage::where('user_id', $userId)
        ->whereBetween('usage_date', [$currentMonthStart, $currentMonthEnd])
        ->where(function($query) {
            $query->whereNull('payable_amount')
                  ->orWhere('payable_amount', '<', 1);
        })
        ->whereNotNull('volume')
        ->where('volume', '>', 0)
        ->get();

    if ($usageRecords->isEmpty()) {
        return response()->json([
            'message' => 'No measurable water usage found for billing this month!',
            'details' => 'Either no records exist or all volumes are 0/null'
        ], 400);
    }

    $totalVolume = $usageRecords->sum('volume');

    // Create consolidated bill record
    $bill = WaterUsage::create([
        'user_id' => $userId,
        'usage_date' => $currentMonthEnd,
        'volume' => $totalVolume,
        'payable_amount' => $request->payable_amount,
        'paid_amount' => null,
        'is_paid' => false,
        'flow_rate' => null
    ]);

    // Mark original records as billed (optional)
    WaterUsage::whereIn('id', $usageRecords->pluck('id'))
        ->update(['payable_amount' => 0]); // Set to 0 to indicate they've been billed

    return response()->json([
        'message' => 'Monthly bill created successfully!',
        'total_volume' => $totalVolume,
        'bill' => $bill,
        'source_records' => $usageRecords->count()
    ]);
}
    /**
     * Mark the bill as paid.
     */
    // public function markAsPaid(Request $request, $userId)
    // {
    //     $request->validate([
    //         'paid_amount' => 'required|numeric|min:0',
    //     ]);
    
    //     $currentMonth = Carbon::now()->format('Y-m');
    
    //     // Get latest usage record for current month
    //     $latestUsage = WaterUsage::where('user_id', $userId)
    //         ->where('usage_date', 'like', "$currentMonth%")
    //         ->latest('usage_date')
    //         ->first();
    
    //     if (!$latestUsage) {
    //         return response()->json([
    //             'message' => 'No usage record found for this user in the current month.'
    //         ], 404);
    //     }
    
    //     // Compare paid amount to latest payable amount
    //     if (round((float) $request->paid_amount, 2) != round((float) $latestUsage->payable_amount, 2)) {
    //         return response()->json([
    //             'message' => 'Paid amount must be equal to the latest payable amount.',
    //             'debug' => [
    //                 'paid_amount' => $request->paid_amount,
    //                 'latest_payable_amount' => $latestUsage->payable_amount
    //             ]
    //         ], 422);
    //     }
    
    //     WaterUsage::where('user_id', $userId)
    //         ->where('usage_date', 'like', "$currentMonth%")
    //         ->update([
    //             'is_paid' => true,
    //             // 'paid_amount' => $request->paid_amount,
    //             'paid_date' => now(),
    //             'payable_amount' => 0,
    //         ]);
    
    //     return response()->json(['message' => 'Payment recorded successfully!', 'paid_amount' => $request->paid_amount]);
    // }
    /**
     * Fetch the water usage and billing summary for the authenticated user.
     */
    public function getSummary()
    {
        $userId = Auth::id();
        $currentMonth = Carbon::now()->format('Y-m');
    
        // Get all water usage records for the current month
        $userUsage = WaterUsage::where('user_id', $userId)
            ->where('usage_date', 'like', "$currentMonth%")
            ->get();
    
        if ($userUsage->isEmpty()) {
            return response()->json([
                'overall_usage' => 0,
                'monthly_usage' => 0,
                'payable_amount' => 0,
                'is_paid' => 0,
                'current_flow_rate' => 0,
            ]);
        }
    
        $monthlyUsage = $userUsage->sum('volume');
        $currentFlowRate = $userUsage->sortByDesc('created_at')->first()->flow_rate ?? 0;
    
        // Billing logic
        if ($monthlyUsage <= 10000) {
            $payableAmount = $monthlyUsage * 5;
        } elseif ($monthlyUsage <= 20000) {
            $payableAmount = $monthlyUsage * 10;
        } else {
            $payableAmount = $monthlyUsage * 15;
        }
    
        // Check if any record has is_paid = 1
        $isPaid = $userUsage->contains('is_paid', 1) ? 1 : 0;
    
        if ($isPaid === 1) {
            $payableAmount = 0;
        }
    
        return response()->json([
            'overall_usage' => $monthlyUsage,
            'monthly_usage' => $monthlyUsage,
            'payable_amount' => $payableAmount,
            'is_paid' => $isPaid, // This will return 1 or 0
            'current_flow_rate' => $currentFlowRate,
        ]);
    }
    


    /**
     * Fetch water usage and billing summary for all users.
     */
    public function getSummaryForAllUsers()
{
    $currentMonth = Carbon::now()->format('Y-m');

    $allUsage = WaterUsage::where('usage_date', 'like', "$currentMonth%")
        ->with('user')
        ->get();

    $groupedUsage = $allUsage->groupBy('user_id');

    $summary = $groupedUsage->map(function ($userUsage, $userId) {
        $user = $userUsage->first()->user;
        $userName = $user->name ?? 'Unknown';
        $flatNo = $user->flat_no ?? 'Unknown';

        $latestUsage = $userUsage->sortByDesc('usage_date')->first();

        return [
            'user_id' => $userId,
            'user_name' => $userName,
            'flat_no' => $flatNo,
            'overall_usage' => $userUsage->sum('volume'),
            'monthly_usage' => $userUsage->sum('volume'),
            'payable_amount' => $latestUsage->payable_amount,
            'is_paid' => $latestUsage->is_paid,
            'paid_amount' => $latestUsage->paid_amount,
            'paid_date' => $latestUsage->paid_date,
            'transaction_id' => $latestUsage->transaction_id,
            'current_flow_rate' => $latestUsage->flow_rate ?? 0,
        ];
    });

    return response()->json($summary->values());
}

    


public function getWaterUsageForAllUsers(Request $request)
{
    $currentYear = Carbon::now()->year;
    $currentMonth = Carbon::now()->month;

    // Get all water usage records for current month grouped by user_id
    $waterUsages = WaterUsage::whereYear('usage_date', $currentYear)
        ->whereMonth('usage_date', $currentMonth)
        ->get()
        ->groupBy('user_id');

    // Prepare result
    $result = [];

    foreach ($waterUsages as $userId => $records) {
        // Check if any record for this user in this month has is_paid = 1
        $isPaid = $records->contains('is_paid', 1) ? 1 : 0;

        // Get the first transaction_id that exists in this month for this user, or null
        $transactionId = $records->firstWhere('transaction_id', '!=', null);
        $transactionId = $transactionId ? $transactionId->transaction_id : null;

        // Sum payable_amount for this user in current month (optional, just example)
        $payableAmount = $records->sum('payable_amount');

        $result[] = [
            'user_id' => $userId,
            'is_paid' => $isPaid,
            'transaction_id' => $transactionId,
            'payable_amount' => $payableAmount,
            // add other data as needed
        ];
    }

    return response()->json([
        'status' => 'success',
        'data' => $result,
    ]);
}





public function getDefaulters()
{
    // Step 1: Get all unpaid records with no transaction_id
    $usages = WaterUsage::with('user:id,name,flat_no')
        ->whereNull('transaction_id')
        ->where('is_paid', false)
        ->select('id', 'user_id', 'payable_amount', 'paid_amount', 'paid_date', 'is_paid', 'usage_date', 'transaction_id')
        ->orderBy('usage_date', 'desc')
        ->get();

    // Step 2: Group by year-month and pick only the first record of each group
    $defaulters = $usages->groupBy(function ($item) {
            return Carbon::parse($item->usage_date)->format('Y-m');
        })
        ->map(function ($group) {
            return $group->first(); // Pick only one record per month
        })
        ->values(); // Reindex the result

    return response()->json([
        'message' => 'Defaulters fetched successfully.',
        'data' => $defaulters,
    ]);
}


public function addTransactionId(Request $request)
{
    $request->validate([
        'transaction_id' => 'required|string|max:255',
    ]);

    // Get authenticated user
    $user = Auth::user();
    if (!$user) {
        return response()->json([
            'message' => 'Unauthorized.'
        ], 401);
    }

    $userId = $user->id;

    $currentMonthStart = Carbon::now()->startOfMonth();
    $currentMonthEnd = Carbon::now()->endOfMonth();

    // Check if a transaction_id already exists for this user in the current month
    $existingTransaction = WaterUsage::where('user_id', $userId)
        ->whereBetween('usage_date', [$currentMonthStart, $currentMonthEnd])
        ->whereNotNull('transaction_id')
        ->exists();

    if ($existingTransaction) {
        return response()->json([
            'message' => 'A transaction ID already exists for this user in the current month.',
        ], 400);
    }

    // Find the latest bill without transaction_id in the current month
    $bill = WaterUsage::where('user_id', $userId)
        ->whereBetween('usage_date', [$currentMonthStart, $currentMonthEnd])
        ->whereNull('transaction_id')
        ->latest()
        ->first();

    if (!$bill) {
        return response()->json([
            'message' => 'No unpaid bill found for this user in the current month.',
        ], 404);
    }

    // Update the bill with transaction_id
    $bill->update([
        'transaction_id' => $request->transaction_id,
        'paid_date' => now(),
    ]);

    return response()->json([
        'message' => 'Transaction ID added successfully.',
        'bill' => $bill
    ]);
}

public function markAsPaid(Request $request, $userId)
{
    $currentMonth = Carbon::now()->format('Y-m');

    // Find the usage record in the current month with a transaction_id that is not null and not yet paid
    $usageWithTxn = WaterUsage::where('user_id', $userId)
        ->where('usage_date', 'like', "$currentMonth%")
        ->whereNotNull('transaction_id')
        ->where('is_paid', false)
        ->latest('usage_date')
        ->first();

    if (!$usageWithTxn) {
        return response()->json([
            'message' => 'No transaction found or already marked as paid for this user in the current month.'
        ], 404);
    }

    // Calculate total usage for the current month
    $monthlyUsage = WaterUsage::where('user_id', $userId)
        ->where('usage_date', 'like', "$currentMonth%")
        ->sum('volume');

    // Apply billing logic
    if ($monthlyUsage <= 10000) {
        $payableAmount = $monthlyUsage * 5;
    } elseif ($monthlyUsage <= 20000) {
        $payableAmount = $monthlyUsage * 10;
    } else {
        $payableAmount = $monthlyUsage * 15;
    }

    // Update the record as paid
    $usageWithTxn->update([
        'is_paid' => true,
        'paid_amount' => $payableAmount,
    ]);

    $usageWithTxn->refresh(); // Ensure latest values are returned

    return response()->json([
        'message' => 'Payment marked as successful.',
        'bill' => $usageWithTxn
    ]);
}


public function getYearlyUsageSummary(Request $request)
{
    $user = auth()->user(); // Fetch user from Bearer token

    if (!$user) {
        return response()->json(['message' => 'Unauthorized'], 401);
    }

    $userId = $user->id;
    $currentYear = Carbon::now()->format('Y');

    $monthlyData = WaterUsage::selectRaw('
            DATE_FORMAT(usage_date, "%M") as month,
            MONTH(usage_date) as month_number,
            SUM(volume) as total_volume
        ')
        ->where('user_id', $userId)
        ->whereYear('usage_date', $currentYear)
        ->groupByRaw('DATE_FORMAT(usage_date, "%M"), MONTH(usage_date)')
        ->orderBy('month_number')
        ->get()
        ->map(function ($item) {
            return [
                'month' => $item->month,
                'total_volume' => (float) $item->total_volume,
            ];
        });

    $yearlyTotal = $monthlyData->sum('total_volume');

    return response()->json([
        'user_id' => $userId,
        'year' => $currentYear,
        'total_volume_yearly' => $yearlyTotal,
        'monthly_usage' => $monthlyData
    ]);
}



}

