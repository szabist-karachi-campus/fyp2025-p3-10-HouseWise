<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\MaintenanceRequestController;
use App\Http\Controllers\WaterUsageController;
use App\Http\Controllers\NoticeBoardController;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
// Public Routes - Accessible without authentication
Route::post('/register', [AuthController::class, 'register']);  // User registration
Route::post('/login', [AuthController::class, 'login']);        // User login

Route::get('/unapproved', [AuthController::class, 'getUnapprovedUsers']);
Route::get('/maintenance/active-approved', [MaintenanceRequestController::class, 'getActiveApprovedRequests']);
Route::post('/users/approve/{id}', [AuthController::class, 'approveUser']);
Route::post('/water-usage', [WaterUsageController::class, 'recordUsage']);
Route::get('/water-usage-all', [WaterUsageController::class, 'getSummaryForAllUsers']);
Route::get('/getWaterUsageForAllUsers', [WaterUsageController::class, 'getWaterUsageForAllUsers']);
Route::post('/water-usage/{userId}/set-bill', [WaterUsageController::class, 'setBill']);
// Mark bill as paid
Route::post('/water-usage/{userId}/pay', [WaterUsageController::class, 'markAsPaid']);
Route::get('/defaulters', [WaterUsageController::class, 'getDefaulters']);

Route::post('/water-usage/{user}/send-reminder', [NoticeBoardController::class, 'sendReminder']);
// Protected Routes - Require Sanctum Authentication (Token-based)
Route::middleware('auth:sanctum')->group(function () {
// Set bill amount manually
Route::get('/water-usage/history', [WaterUsageController::class, 'getUserBillHistory']);
Route::get('/getYearlyUsageSummary', [WaterUsageController::class, 'getYearlyUsageSummary']);
Route::delete('/users/{id}', [AuthController::class, 'deleteUser']);
Route::post('/reqcreate', [MaintenanceRequestController::class, 'reqcreate']);
Route::post('/add-transaction', [WaterUsageController::class, 'addTransactionId']);

Route::get('
', [MaintenanceRequestController::class, 'index']);

// Mark a maintenance request as closed (admin or request creator)
Route::post('/maintenance-requests/{id}/close', [MaintenanceRequestController::class, 'close']);
Route::post('/maintenance-requests/{id}/aprove', [MaintenanceRequestController::class, 'approve']);
// Get water usage summary
Route::get('/water-usage', [WaterUsageController::class, 'getSummary']);





    Route::get('/notice-board', [NoticeBoardController::class, 'index']);    // View all notices (admin only)
    Route::post('/notice-board', [NoticeBoardController::class, 'store']);   // Create a new notice (admin only)
    Route::put('/notice-board/{id}', [NoticeBoardController::class, 'update']);  // Update notice (admin only)
    Route::delete('/notice-board/{id}', [NoticeBoardController::class, 'destroy']);  // Delete notice (admin only)
    Route::get('/unapproved', [AuthController::class, 'getUnapprovedUsers']);// Unapproved users    
    // Route::post('/users/approve/{id}', [AuthController::class, 'approveUser']);//user id approval
     Route::post('/maintenance-request', [MaintenanceRequestController::class, 'reqcreate']);//user id approval
     Route::get('/maintenance-request', [MaintenanceRequestController::class, 'index']);//user id approval
     Route::patch('/maintenance-request', [MaintenanceRequestController::class, 'close']);//user id approval



    // Logout route - Log the user out
    Route::post('logout', [AuthController::class, 'logout']);




}
);
    Route::get('/storage/{path}', function ($path) {
    // Construct the full path to the image in the storage folder
    $fullPath = storage_path('app/public/' . $path);

    // Check if the file exists
    if (!File::exists($fullPath)) {
        abort(404, 'File not found.');
    }

    // Get the file content and MIME type
    $file = File::get($fullPath);
    $type = File::mimeType($fullPath);

    // Return the file with the appropriate headers, including CORS headers
    return Response::make($file, 200)
        ->header("Content-Type", $type)
        ->header("Access-Control-Allow-Origin", "*")
        ->header("Access-Control-Allow-Methods", "GET")
        ->header("Access-Control-Allow-Headers", "X-Requested-With, Content-Type, X-Token-Auth, Authorization");
})->where('path', '.*');  // Allow any file path
