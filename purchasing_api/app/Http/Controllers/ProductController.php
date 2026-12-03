<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    /**
     * GET /api/products
     * Filters: search, min_price, max_price, in_stock
     */
    public function index(Request $request)
    {
        $maxPriceRules = ['nullable', 'numeric', 'min:0'];
        if ($request->filled('min_price')) {
            $maxPriceRules[] = 'gte:min_price';
        }

        $request->validate([
            'search'    => 'nullable|string|max:100',
            'min_price' => 'nullable|numeric|min:0',
            'max_price' => $maxPriceRules,
            'in_stock'  => 'nullable|boolean',
        ]);

        return Product::query()
            ->when($request->filled('search'), fn ($q) => $q->where('name', 'like', "%{$request->search}%"))
            ->when($request->filled('min_price'), fn ($q) => $q->where('price', '>=', $request->min_price))
            ->when($request->filled('max_price'), fn ($q) => $q->where('price', '<=', $request->max_price))
            ->when($request->boolean('in_stock'), fn ($q) => $q->where('stock', '>', 0))
            ->orderBy('id')
            ->get();
    }

    public function store(Request $request)
    {
        $data = $request->validate($this->rules(), $this->messages());

        return response()->json(Product::create($data), 201);
    }

    public function show(Product $product)
    {
        return $product;
    }

    public function update(Request $request, Product $product)
    {
        $data = $request->validate($this->rules(true), $this->messages());
        $product->update($data);

        return $product;
    }

    public function destroy(Product $product)
    {
        $product->delete();

        return response()->noContent();
    }

    private function rules(bool $partial = false): array
    {
        $required = $partial ? 'sometimes|required' : 'required';

        return [
            'name'  => "{$required}|string|min:2|max:255",
            'price' => "{$required}|numeric|min:0|max:99999999",
            'stock' => "{$required}|integer|min:0",
        ];
    }

    private function messages(): array
    {
        return [
            'name.required'  => 'Product name is required.',
            'price.required' => 'Price is required.',
            'price.numeric'  => 'Price must be a number.',
            'price.min'      => 'Price cannot be negative.',
            'stock.required' => 'Stock is required.',
            'stock.integer'  => 'Stock must be a whole number.',
            'stock.min'      => 'Stock cannot be negative.',
        ];
    }
}