<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
    public function index()
    {
        return Order::with(['customer', 'product'])->latest()->get();
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'customer_id' => 'required|exists:customers,id',
            'product_id'  => 'required|exists:products,id',
            'quantity'    => 'required|integer|min:1',
        ]);

        $product = Product::findOrFail($data['product_id']);

        if ($product->stock < $data['quantity']) {
            return response()->json(['message' => 'Not enough stock'], 422);
        }

        $order = DB::transaction(function () use ($data, $product) {
            $product->decrement('stock', $data['quantity']);

            return Order::create($data + [
                'total' => $product->price * $data['quantity'],
            ]);
        });

        return response()->json($order->load(['customer', 'product']), 201);
    }

    public function show(Order $order)
    {
        return $order->load(['customer', 'product']);
    }
}