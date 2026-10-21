<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AreaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $officer = $request->user();

        return response()->json([
            'areas' => $officer->accessibleAreas(),
        ]);
    }
}
