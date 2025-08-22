<?php

namespace App\Http\Controllers;

use App\Models\MaintenanceRequest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class MaintenanceRequestController extends Controller
{
    /**
     * Create a maintenance request.
     *
     * @param \Illuminate\Http\Request $request
     * @return \Illuminate\Http\Response
     */
    public function reqcreate(Request $request)
    {
        $user = Auth::user();
    
        if (!$user) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }
    
        $request->validate([
            'details' => 'required|string|max:255',
            'is_closed' => 'required|boolean',
            'remarks' => 'nullable|string|max:255',
            'photo' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg|max:2048',
        ]);
    
        $photoPath = null;
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('maintenance_photos', 'public');
        }
    
        $maintenanceRequest = MaintenanceRequest::create([
            'user_id' => $user->id,  // User ID from token, NOT from request
            'details' => $request->details,
            'is_closed' => $request->is_closed,
            'remarks' => $request->remarks,
            'photo_path' => $photoPath,
        ]);
    
        return response()->json([
            'message' => 'Maintenance request created successfully!',
            'data' => $maintenanceRequest
        ], 201);
    }
    
    

    public function close(Request $request, $id)
{
    // Get the authenticated user
    $user = Auth::user();

    // Find the maintenance request by ID
    $maintenanceRequest = MaintenanceRequest::find($id);

    // If the maintenance request does not exist, return an error response
    if (!$maintenanceRequest) {
        return response()->json(['message' => 'Maintenance request not found.'], 404);
    }

    // Ensure that the user is the one who created the request or an admin
    if ($maintenanceRequest->user_id !== $user->id && $user->is_super_admin !== 1 && $user->is_super_admin !== 2) {
        return response()->json(['message' => 'You are not authorized to close this maintenance request.'], 403);
    }

    // Get remarks from request input
    $remarks = $request->input('remarks', null);

    // Close the maintenance request and save remarks
    $maintenanceRequest->is_closed = true;
    $maintenanceRequest->remarks = $remarks;
    $maintenanceRequest->save();

    // Return success response
    return response()->json([
        'message' => 'Maintenance request closed successfully.',
        'data' => $maintenanceRequest
    ], 200);
}
public function index(Request $request)
{
    $user = Auth::user();

    if ($user->is_super_admin == 2) {
        // Super admin: fetch only requests with req_status = 'A'
     $maintenanceRequests = MaintenanceRequest::where('is_closed', false)
    ->where('req_status', 'A')
    ->whereHas('user', function ($query) {
        $query->where('req_status', 'A');
    })
    ->with('user')
    ->get();

    } else {
        // Normal user: fetch all their own maintenance requests
        $maintenanceRequests = MaintenanceRequest::where('user_id', $user->id)
            ->with('user:id,name,phone_no,flat_no')
            ->get();
    }

    return response()->json([
        'status' => true,
        'message' => 'Maintenance requests fetched successfully',
        'data' => $maintenanceRequests
    ], 200);
}

    // public function index(Request $request)
    // {
    //     // Get the authenticated user
    //     $user = Auth::user();

    //     // Fetch all maintenance requests created by the authenticated user or return all requests if the user is a super admin
    //     if ($user->is_super_admin == 1||$user->is_super_admin == 2) {
    //         // If the user is a super admin, return all maintenance requests with user details
    //         $maintenanceRequests = MaintenanceRequest::with('user:id,name,phone_no,flat_no')->get();
    //     } else {
    //         // Otherwise, return only the requests created by the authenticated user, with user details
    //         $maintenanceRequests = MaintenanceRequest::where('user_id', $user->id)
    //             ->with('user:id,name,phone_no,flat_no')->get();
    //     }

    //     // Return the list of maintenance requests
    //     return response()->json([
    //         'data' => $maintenanceRequests
    //     ], 200);
    // }
    

    public function getActiveApprovedRequests()
{
    $requests = MaintenanceRequest::whereNotIn('req_status', ['A', 'R'])
        ->where('is_closed', false)
        ->whereHas('user', function ($query) {
            // $query->where('req_status', 'A');
        })
        ->with('user')
        ->get();

    return response()->json([
        'status' => true,
        'message' => 'Active and approved maintenance requests fetched successfully',
        'data' => $requests
    ]);
}

public function approve(Request $request, $id)
{
    // Get the authenticated user
    $user = Auth::user();

    // Find the maintenance request by ID
    $maintenanceRequest = MaintenanceRequest::find($id);

    // If the maintenance request does not exist, return an error response
    if (!$maintenanceRequest) {
        return response()->json(['message' => 'Maintenance request not found.'], 404);
    }

    // Ensure that the user is the one who created the request or an admin
    if ($maintenanceRequest->user_id !== $user->id && $user->is_super_admin !== 1 && $user->is_super_admin !== 2) {
        return response()->json(['message' => 'You are not authorized to approve or reject this maintenance request.'], 403);
    }

    // Get remarks and desired status from request input
    $remarks = $request->input('remarks', null);
    $status = strtoupper($request->input('status', 'A')); // default to 'A' (approved)

    if (!in_array($status, ['A', 'R'])) {
        return response()->json(['message' => 'Invalid status provided. Use A (approved) or R (rejected).'], 400);
    }

    // Update fields based on action
    $maintenanceRequest->remarks = $remarks;
    $maintenanceRequest->req_status = $status;
    $maintenanceRequest->save();

    $actionText = $status === 'A' ? 'approved' : 'rejected';

  return response()->json([
    'message' => "Maintenance request {$actionText} successfully.",
    'data' => [
        'id' => $maintenanceRequest->id,
        'user_id' => $maintenanceRequest->user_id,
        'req_status' => $maintenanceRequest->req_status,
        'remarks' => $maintenanceRequest->remarks,
        'photo_path' => $maintenanceRequest->photo_path,
        'photo_url' => asset('storage/' . $maintenanceRequest->photo_path),
        // include other fields as needed
    ]
], 200);

}


}
