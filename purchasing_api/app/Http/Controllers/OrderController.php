<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
{
    /**
     * GET /api/orders
     * Filters: customer_id, product_id, min_total, max_total, from, to, search
     */
    public function index(Request $request)
    {
        $maxTotalRules = ['nullable', 'numeric', 'min:0'];
        if ($request->filled('min_total')) {
            $maxTotalRules[] = 'gte:min_total';
        }

        $toRules = ['nullable', 'date'];
        if ($request->filled('from')) {
            $toRules[] = 'after_or_equal:from';
        }

        $request->validate([
            'customer_id' => 'nullable|integer|exists:customers,id',
            'product_id'  => 'nullable|integer|exists:products,id',
            'min_total'   => 'nullable|numeric|min:0',
            'max_total'   => $maxTotalRules,
            'from'        => 'nullable|date',
            'to'          => $toRules,
            'search'      => 'nullable|string|max:100',
        ]);

        return Order::with(['customer', 'product'])
            ->when($request->filled('customer_id'), fn ($q) => $q->where('customer_id', $request->customer_id))
            ->when($request->filled('product_id'), fn ($q) => $q->where('product_id', $request->product_id))
            ->when($request->filled('min_total'), fn ($q) => $q->where('total', '>=', $request->min_total))
            ->when($request->filled('max_total'), fn ($q) => $q->where('total', '<=', $request->max_total))
            ->when($request->filled('from'), fn ($q) => $q->whereDate('created_at', '>=', $request->from))
            ->when($request->filled('to'), fn ($q) => $q->whereDate('created_at', '<=', $request->to))
            ->when($request->filled('search'), function ($q) use ($request) {
                $s = $request->search;
                $q->where(function ($q) use ($s) {
                    $q->whereHas('customer', fn ($c) => $c->where('name', 'like', "%{$s}%"))
                      ->orWhereHas('product', fn ($p) => $p->where('name', 'like', "%{$s}%"));
                });
            })
            ->latest()
            ->get();
    }

    /**
     * POST /api/orders
     */
    public function store(Request $request)
    {
        $data = $request->validate(
            [
                'customer_id' => 'required|integer|exists:customers,id',
                'product_id'  => 'required|integer|exists:products,id',
                'quantity'    => 'required|integer|min:1|max:100000',
            ],
            [
                'customer_id.required' => 'Please select a customer.',
                'customer_id.exists'   => 'The selected customer does not exist.',
                'product_id.required'  => 'Please select a product.',
                'product_id.exists'    => 'The selected product does not exist.',
                'quantity.required'    => 'Quantity is required.',
                'quantity.integer'     => 'Quantity must be a whole number.',
                'quantity.min'         => 'Quantity must be at least 1.',
            ]
        );

        $order = DB::transaction(function () use ($data) {
            // lockForUpdate prevents wrong stock when two orders arrive at the same time
            $product = Product::lockForUpdate()->findOrFail($data['product_id']);

            if ($product->stock < $data['quantity']) {
                throw ValidationException::withMessages([
                    'quantity' => "Not enough stock. Only {$product->stock} left.",
                ]);
            }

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