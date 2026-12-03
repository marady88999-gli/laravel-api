<?php

namespace Database\Seeders;

use App\Models\Customer;
use App\Models\Product;
use Illuminate\Database\Seeder;

class SampleDataSeeder extends Seeder
{
    public function run(): void
    {
        // Edit phone and address below to the real values if you have them
        $customers = [
            ['name' => 'Kun Channy',         'phone' => '012 111 111', 'address' => 'Phnom Penh'],
            ['name' => 'Navet SereyVathana', 'phone' => '012 353 337', 'address' => 'Phnom Penh'],
            ['name' => 'Suo Marady',         'phone' => '096 7928657', 'address' => 'Kampong cham'],
            ['name' => 'Chea Lanet',         'phone' => '011 999 159', 'address' => 'Phnom Penh'],
        ];

        foreach ($customers as $c) {
            // firstOrCreate: a name that already exists is skipped, so no duplicates
            Customer::firstOrCreate(['name' => $c['name']], $c);
        }

        $products = [
            ['name' => 'Green Tea 500g',    'price' => 8.00,  'stock' => 100],
            ['name' => 'Cocoa Powder 1kg',  'price' => 15.00, 'stock' => 60],
            ['name' => 'Brown Sugar 1kg',   'price' => 3.50,  'stock' => 200],
            ['name' => 'Milk Powder 900g',  'price' => 11.25, 'stock' => 80],
        ];

        foreach ($products as $p) {
            Product::firstOrCreate(['name' => $p['name']], $p);
        }
    }
}