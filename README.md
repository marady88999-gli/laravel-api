# Purchasing System

A simple purchasing system made of a **Laravel REST API** and a **Flutter app**.
It manages customers, products, and orders. Creating an order automatically
checks and decreases the product stock.

## Project Structure

```
purchasing-system/
├── purchasing_api/   # Laravel REST API (backend)
└── purchasing_app/   # Flutter app (frontend)
```

## Tech Stack

- **Backend:** Laravel (PHP), MySQL
- **Frontend:** Flutter (Dart)
- **API testing:** Postman

## Features

- View products (name, price, stock)
- View customers (name, phone, address)
- View orders with customer and product details
- Create an order from the app (select customer, product, quantity)
- Automatic total calculation (`price x quantity`)
- Stock validation: an order is rejected when stock is not enough
- Database transaction when creating an order, so stock and order stay consistent

## Flutter App Screens

| Screen        | Description                                      |
| ------------- | ------------------------------------------------ |
| Products      | List of products with price and stock            |
| Customers     | List of customers                                |
| Orders        | List of orders and a button to create a new one  |
| Create Order  | Select customer, product and quantity            |

## API Endpoints

Base URL: `http://127.0.0.1:8000/api`

| Method | Endpoint        | Description                    |
| ------ | --------------- | ------------------------------ |
| GET    | `/customers`    | List all customers             |
| POST   | `/customers`    | Create a customer              |
| GET    | `/products`     | List all products              |
| POST   | `/products`     | Create a product               |
| GET    | `/orders`       | List all orders (latest first) |
| POST   | `/orders`       | Create an order                |
| GET    | `/orders/{id}`  | Show one order                 |

### Create Order

`POST /api/orders`

```json
{
  "customer_id": 2,
  "product_id": 1,
  "quantity": 3
}
```

Success response (`201 Created`):

```json
{
  "id": 1,
  "customer_id": 2,
  "product_id": 1,
  "quantity": 3,
  "total": "37.50",
  "customer": { "id": 2, "name": "Suo Marady", "phone": "096 7928657", "address": "Kampong cham" },
  "product": { "id": 1, "name": "Coffee Beans 1kg", "price": "12.50", "stock": 47 }
}
```

Not enough stock (`422`):

```json
{ "message": "Not enough stock" }
```

## Getting Started

### 1. Laravel API

Requirements: PHP 8.2+, Composer, MySQL

```bash
cd purchasing_api
composer install
cp .env.example .env
php artisan key:generate
```

Open `.env` and set your database connection:

```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=your_database_name
DB_USERNAME=your_username
DB_PASSWORD=your_password
```

Then create the tables and start the server:

```bash
php artisan migrate
php artisan serve
```

The API runs at `http://127.0.0.1:8000`.

### 2. Flutter App

Requirements: Flutter SDK

```bash
cd purchasing_app
flutter pub get
flutter run -d windows
```

The API base URL is set in `lib/services/api_service.dart`:

- Windows / Chrome: `http://127.0.0.1:8000/api`
- Android Emulator: `http://10.0.2.2:8000/api`

Make sure the Laravel server is running before starting the app.

## Author

**Suo Marady**
