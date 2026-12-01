<?php

// ! 2. The model that talks to the todos table (Eloquent ORM). This is the "M" in MVC.

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use App\Enums\Category;
use App\Enums\TaskType;
use App\Enums\UrgencyLevel;

#[Fillable(['id', 'name', 'description', 'category', 'is_pending', 'task_type', 'urgency_level', 'start_time', 'end_time'])] // what fields not to guard against mass assignment
class Todo extends Model
{
    use HasUuids;

    protected function casts(): array
    {
        return [
            'category' => Category::class,
            'task_type' => TaskType::class,
            'urgency_level' => UrgencyLevel::class,
            'is_pending' => 'boolean',
            'start_time' => 'datetime',
            'end_time' => 'datetime',
            ];
    }
}
