<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{public function register(Request $request)
    {
        // Use Validator::make for custom validation logic
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6|confirmed',
            'password_confirmation' => 'required|string|min:6',
            'phone_no' => 'nullable|string|max:15',
            'flat_no' => 'nullable|string|max:50',
            'is_super_admin' => 'nullable|integer|in:1,2', // Ensure it is either 1 or 2 if provided
        ]);
    
        // Check if validation fails
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
    
        // Handle 'is_super_admin' field, default to null if not provided
        $isSuper_Admin = $request->has('is_super_admin') ? $request->is_super_admin : 0;
    
        // Automatically approve user if is_super_admin is 1 or 2
        $isApproved = ($isSuper_Admin == 1 || $isSuper_Admin == 2) ? true : false;
    
        // Create the user
        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'phone_no' => $request->phone_no,
            'flat_no' => $request->flat_no,
            'is_approved' => $isApproved, // Automatically approve if is_super_admin is 1 or 2
            'is_super_admin' => $isSuper_Admin, // Assign the provided value
        ]);
    
        // Generate Sanctum token
        $token = $user->createToken('auth_token')->plainTextToken;
    
        return response()->json([
            'message' => 'User registered successfully.',
            'user' => $user,
            'token' => $token,
            'is_super_admin' => $user->is_super_admin,
        ], 201);
    }
    
    public function login(Request $request)
    {
        // Validate the incoming request data
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email|max:255',
            'password' => 'required|string|min:6',
        ]);

        // Check if validation fails
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Find the user by email
        $user = User::where('email', $request->email)->first();

        // Check if user exists and if the password is correct
        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['message' => 'Invalid credentials.'], 401);
        }

        // Check if the user is approved
        if (!$user->is_super_admin&&!$user->is_approved) {
            return response()->json(['message' => 'Your account is not approved yet.'], 403);
        }

        // Generate Sanctum token for the user
        $token = $user->createToken('auth_token')->plainTextToken;

        // Return success response with token
        return response()->json([
            'message' => 'Login successful.',
            'user' => $user,
            'token' => $token, // Return token
            'is_super_admin' =>$user->is_super_admin,
        ]);
    }
    public function getUnapprovedUsers()
    {
        // return response()->json("hello");
        $users = User::where('is_super_admin', 0)
        ->where('is_approved', 0)
        ->get();


        return response()->json($users);
    }

    public function approveUser($id)
    {
        $user = User::where('is_approved', 0)
            //->where('is_super_admin', 0)
            ->find($id);

        if (!$user) {
            return response()->json([
                'message' => 'User not found or already approved.',
            ], 404);
        }

        $user->is_approved = 1;
        $user->save();

        return response()->json([
            'message' => 'User approved successfully.',
            'user' => $user,
        ], 200);
    }

    public function deleteUser($id)
{
    if (!auth()->user()->is_super_admin) {
        return response()->json(['message' => 'Unauthorized'], 403);
    }
    
    // Find the user by ID
    $user = User::find($id);

    // Check if user exists
    if (!$user) {
        return response()->json([
            'message' => 'User not found.',
        ], 404);
    }

    // Delete the user
    $user->delete();

    return response()->json([
        'message' => 'User deleted successfully.',
    ], 200);
}


}
