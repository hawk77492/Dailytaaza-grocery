# DailyTaaza Grocery App

A Flutter grocery-shopping prototype inspired by quick-commerce apps. It includes a customer shop, exactly 20 sample products, search and category filters, a cart, cash-on-delivery checkout, order history, and an admin order panel.

## Run

1. Install Flutter (Dart SDK 3.3 or later).
2. From the project root, run `flutter pub get`.
3. Run `flutter run` or build an Android APK with `flutter build apk`.

## App features

- Browse 20 sample grocery products, search, and filter by category.
- Add/remove quantities in the cart and see the order total.
- Place a demo cash-on-delivery order with customer name, phone, and address.
- Open **Admin** from the top-right shield icon, view today's orders (or all-time orders), inspect order details, and accept pending orders.
- View order status in the customer's **My Orders** tab.

## Prototype limitations

This version keeps orders in app memory only. They are visible to the admin panel on the same running app instance and disappear when the app is closed; they are not sent to another phone. There is no secure admin login, shared cloud database, payment gateway, inventory synchronization, or delivery tracking. A production multi-user service needs a backend (for example Firebase/Supabase) and authenticated admin access; do not treat this demo admin screen as secured.
