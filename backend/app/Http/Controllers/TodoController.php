<?php

// ! 3. The 5 CRUD methods, with validation

namespace App\Http\Controllers;

use App\Models\Todo;
use Illuminate\Http\Request;


class TodoController extends Controller
{
    // READ ALL: GET /api/todos
    public function index()
    {
        return Todo::latest()->get();
    }


    public function store(Request $request)
    {
        $validated = $request->validate([
            'id' => ['sometimes', 'uuid'],
            'name' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'category' => ['required', 'string'],
            'is_pending' => ['required', 'boolean'],
            'task_type' => ['required', 'string'],
            'urgency_level' => ['required', 'string'],
            'start_time' => ['required', 'date'],
            'end_time' => ['required', 'date'],
        ]);

        // Step 2: SAVE to the database (an INSERT INTO todos ... query).
        $todo = Todo::create($validated);

        // Step 3: RESPOND with the new todo and status 201 ("Created").
        return response()->json($todo, 201);
    }

    // READ ONE: GET /api/todos/{todo}
    public function show(Todo $todo)
    {
        return $todo;
    }

    // UPDATE: PUT or PATCH /api/todos/{todo}
    public function update(Request $request, Todo $todo)
    {
        // Step 1: VALIDATE.
        // 'sometimes' means: only check a field IF it was sent.
        $validated = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'description' => ['sometimes', 'nullable', 'string'],
            'category' => ['sometimes', 'required', 'string'],
            'is_pending' => ['sometimes', 'required', 'boolean'],
            'task_type' => ['sometimes', 'required', 'string'],
            'urgency_level' => ['sometimes', 'required', 'string'],
            'start_time' => ['sometimes', 'required', 'date'],
            'end_time' => ['sometimes', 'required', 'date'],
        ]);

        // Step 2: SAVE the changes (an UPDATE todos SET ... query).
        // updated_at is refreshed automatically.
        $todo->update($validated);

        // Step 3: RESPOND with the updated todo (status 200 OK by default).
        return $todo;
    }

    // DELETE: DELETE /api/todos/{todo}
    public function destroy(Todo $todo)
    {
        $todo->delete();

        return response()->noContent();
    }
}