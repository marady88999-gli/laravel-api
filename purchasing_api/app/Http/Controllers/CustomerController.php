<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use Illuminate\Http\Request;

class CustomerController extends Controller
{
    /**
     * GET /api/customers?search=...
     */
    public function index(Request $request)
    {
        $request->validate([
            'search' => 'nullable|string|max:100',
        ]);

        return Customer::query()
            ->when($request->filled('search'), function ($q) use ($request) {
                $s = $request->search;
                $q->where(function ($q) use ($s) {
                    $q->where('name', 'like', "%{$s}%")
                      ->orWhere('phone', 'like', "%{$s}%")
                      ->orWhere('address', 'like', "%{$s}%");
                });
            })
            ->orderBy('id')
            ->get();
    }

    public function store(Request $request)
    {
        $data = $request->validate($this->rules(), $this->messages());

        return response()->json(Customer::create($data), 201);
    }

    public function show(Customer $customer)
    {
        return $customer;
    }

    public function update(Request $request, Customer $customer)
    {
        $data = $request->validate($this->rules(true), $this->messages());
        $customer->update($data);

        return $customer;
    }

    public function destroy(Customer $customer)
    {
        $customer->delete();

        return response()->noContent();
    }

    private function rules(bool $partial = false): array
    {
        $required = $partial ? 'sometimes|required' : 'required';

        return [
            'name'    => "{$required}|string|min:2|max:255",
            'phone'   => ['nullable', 'string', 'max:20', 'regex:/^[0-9+\s\-]{6,20}$/'],
            'address' => 'nullable|string|max:255',
        ];
    }

    private function messages(): array
    {
        return [
            'name.required' => 'Customer name is required.',
            'name.min'      => 'Customer name must be at least 2 characters.',
            'phone.regex'   => 'Phone number may only contain digits, spaces, + and -.',
        ];
    }
}