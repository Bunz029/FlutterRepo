<?php

namespace App\Http\Controllers;

use App\Models\Building;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class BuildingController extends Controller
{
    public function index()
    {
        return response()->json(Building::all());
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'x_position' => 'required|integer',
            'y_position' => 'required|integer',
            'image' => 'required|image|mimes:jpeg,png,jpg,gif|max:2048',
            'services' => 'nullable|array'
        ]);

        $imagePath = $request->file('image')->store('buildings', 'public');

        $building = Building::create([
            'name' => $request->name,
            'description' => $request->description,
            'x_position' => $request->x_position,
            'y_position' => $request->y_position,
            'image_url' => Storage::url($imagePath),
            'services' => $request->services
        ]);

        return response()->json($building, 201);
    }

    public function update(Request $request, Building $building)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'x_position' => 'required|integer',
            'y_position' => 'required|integer',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
            'services' => 'nullable|array'
        ]);

        if ($request->hasFile('image')) {
            // Delete old image
            Storage::delete(str_replace('/storage', 'public', $building->image_url));
            
            // Store new image
            $imagePath = $request->file('image')->store('buildings', 'public');
            $building->image_url = Storage::url($imagePath);
        }

        $building->update([
            'name' => $request->name,
            'description' => $request->description,
            'x_position' => $request->x_position,
            'y_position' => $request->y_position,
            'services' => $request->services
        ]);

        return response()->json($building);
    }

    public function destroy(Building $building)
    {
        // Delete the building image
        Storage::delete(str_replace('/storage', 'public', $building->image_url));
        
        $building->delete();
        return response()->json(null, 204);
    }
} 