<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Building extends Model
{
    protected $fillable = [
        'name',
        'description',
        'x_position',
        'y_position',
        'image_url',
        'services'
    ];

    protected $casts = [
        'services' => 'array'
    ];
} 