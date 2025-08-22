<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Notice;
use App\Models\User;

class NoticeBoardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
    
        // General notices: user_id is null and active
        $generalNotices = Notice::whereNull('user_id')
                                ->where('is_active', true)
                                ->get();
    
        // User specific notices: user_id = authenticated user id and active
        $userNotices = Notice::where('user_id', $user->id)
                             ->where('is_active', true)
                             ->get();
    
        // Combine both collections and remove duplicates if any
        $notices = $generalNotices->merge($userNotices)->unique('id')->values();
    
        return response()->json([
            'notices' => $notices,
        ]);
    }
    

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'content' => 'required|string',
        ]);

        $notice = Notice::create([
            'title' => $request->title,
            'content' => $request->content,
            'created_by' => auth()->user()->id, // Store the user who created the notice
        ]);

        return response()->json($notice, 201);
    }

    public function update(Request $request, $id)
    {
        $notice = Notice::findOrFail($id);
        $notice->update($request->all());
        return response()->json($notice);
    }

    public function destroy($id)
    {
        $notice = Notice::findOrFail($id);
        $notice->delete();
        return response()->json(['message' => 'Notice deleted.']);
    }

    // public function getUnapprovedUsers()
    // {
    //     // return response()->json("hello");
    //     $user = User::where('is_approved', false)->get();

    //     return response()->json($user);
    // }
    public function sendReminder($userId)
    {
        $user = User::find($userId);
        if (!$user) {
            return response()->json([
                'message' => 'User not found.',
            ], 404);
        }
    
        $title = 'Water Bill Payment Reminder';
        $content = "Dear {$user->name}, your water bill is due. Please pay it soon.";
    
        Notice::create([
            'title' => $title,
            'content' => $content,
            'user_id' => $user->id,
            'created_by' => auth()->id() ?? 1, // fallback for testing
            'is_active' => true,
        ]);
    
        return response()->json([
            'message' => 'Reminder sent and notice created.',
        ]);
    }
    

}
