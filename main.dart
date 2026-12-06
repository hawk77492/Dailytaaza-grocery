import 'package:flutter/material.dart';

void main() => runApp(const DailyTaazaApp());

const green = Color(0xFF0C831F);
const paleGreen = Color(0xFFEAF7EC);

class DailyTaazaApp extends StatelessWidget {
  const DailyTaazaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'DailyTaaza',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: green),
          scaffoldBackgroundColor: const Color(0xFFF8F8F8),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.white),
        ),
        home: const StorePage(),
      );
}

class Product {
  const Product(this.name, this.category, this.price, this.unit, this.emoji,
      {this.discount = 0});
  final String name;
  final String category;
  final int price;
  final String unit;
  final String emoji;
  final int discount;

  int get sellingPrice => price - discount;
}

const products = <Product>[
  Product('Fresh Tomatoes', 'Vegetables', 35, '500 g', '🍅'),
  Product('Potatoes', 'Vegetables', 30, '1 kg', '🥔'),
  Product('Onions', 'Vegetables', 40, '1 kg', '🧅'),
  Product('Green Chilli', 'Vegetables', 15, '100 g', '🌶️'),
  Product('Coriander', 'Vegetables', 12, '1 bunch', '🌿'),
  Product('Bananas', 'Fruits', 45, '6 pcs', '🍌'),
  Product('Apples', 'Fruits', 160, '1 kg', '🍎', discount: 20),
  Product('Oranges', 'Fruits', 90, '1 kg', '🍊'),
  Product('Whole Milk', 'Dairy', 34, '500 ml', '🥛'),
  Product('Curd', 'Dairy',  forty, '400 g', '🥣'),
  Product('Paneer', 'Dairy', 95, '200 g', '🧀'),
  Product('White Bread', 'Bakery', 40, '400 g', '🍞'),
  Product('Eggs', 'Dairy', 78, '6 pcs', '🥚'),
  Product('Basmati Rice', 'Staples', 110, '1 kg', '🍚'),
  Product('Atta', 'Staples',  sixty, '1 kg', '🌾'),
  Product('Cooking Oil', 'Staples', 145, '1 L', '🫗'),
  Product('Sugar', 'Staples', 48, '1 kg', '🧂'),
  Product('Tea', 'Snacks', 120, '250 g', '🍵'),
  Product('Potato Chips', 'Snacks', 20, '1 pack', '🥔'),
  Product('Bottled Water', 'Drinks', 20, '1 L', '💧'),
];

class OrderLine {
  const OrderLine(this.product, this.quantity);
  final Product product;
  final int quantity;
  int get total => product.sellingPrice * quantity;
}

class GroceryOrder {
  GroceryOrder({
    required this.id,
    required this.customer,
    required this.phone,
    required this.address,
    required this.lines,
    required this.total,
    required this.createdAt,
  });
  final String id;
  final String customer;
  final String phone;
  final String address;
  final List<OrderLine> lines;
  final int total;
  final DateTime createdAt;
  bool accepted = false;
}

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int selectedTab = 0;
  String selectedCategory = 'All';
  String searchText = '';
  final searchController = TextEditingController();
  final Map<String, int> cart = {};
  final List<GroceryOrder> orders = [];

  int get cartCount => cart.values.fold(0, (sum, quantity) => sum + quantity);
  int get cartTotal => products.fold(
      0, (sum, product) => sum + product.sellingPrice * (cart[product.name] ?? 0));

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void changeQuantity(Product product, int delta) {
    setState(() {
      final next = (cart[product.name] ?? 0) + delta;
      if (next <= 0) {
        cart.remove(product.name);
      } else {
        cart[product.name] = next;
      }
    });
  }

  void openAdmin() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => AdminPage(
        orders: orders,
        onAccept: (order) => setState(() => order.accepted = true),
      ),
    ));
  }

  Future<void> checkout() async {
    if (cartTotal == 0) return;
    final orderDetails = products
        .where((product) => (cart[product.name] ?? 0) > 0)
        .map((product) => OrderLine(product, cart[product.name]!))
        .toList();
    final result = await showDialog<CheckoutDetails>(
      context: context,
      builder: (_) => const CheckoutDialog(),
    );
    if (result == null || !mounted) return;
    setState(() {
      orders.insert(
        0,
        GroceryOrder(
          id: 'DT${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          customer: result.name,
          phone: result.phone,
          address: result.address,
          lines: orderDetails,
          total: cartTotal,
          createdAt: DateTime.now(),
        ),
      );
      cart.clear();
      selectedTab = 2;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order placed! You can track it in My Orders.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [shopPage(), cartPage(), myOrdersPage()];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('DailyTaaza', style: TextStyle(fontWeight: FontWeight.w800)),
          Text('DELIVERING TO • YOUR LOCATION',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade700)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Admin panel',
            onPressed: openAdmin,
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
        ],
      ),
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          NavigationDestination(
            icon: _CartNavIcon(count: cartCount),
            label: 'Cart',
          ),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'My Orders'),
        ],
      ),
    );
  }

  Widget shopPage() {
    final categories = ['All', ...products.map((p) => p.category).toSet()];
    final visible = products.where((product) {
      final matchesCategory = selectedCategory == 'All' ||
          product.category == selectedCategory;
      final matchesSearch = product.name.toLowerCase().contains(searchText);
      return matchesCategory && matchesSearch;
    }).toList();

    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFE6F7E8), Color(0xFFF4FAE7)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Groceries at your doorstep',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Text('Fresh picks • Great prices • Easy ordering'),
          SizedBox(height: 10),
          Row(children: [Icon(Icons.bolt, color: green), Text(' Fast local delivery')]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: searchController,
          onChanged: (value) => setState(() => searchText = value.trim().toLowerCase()),
          decoration: InputDecoration(
            hintText: 'Search for groceries',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 42,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final category = categories[index];
            return ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              onSelected: (_) => setState(() => selectedCategory = category),
              selectedColor: paleGreen,
              side: BorderSide(
                  color: selectedCategory == category ? green : Colors.grey.shade300),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Text('Fresh picks for you  •  ${visible.length} products',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      if (visible.isEmpty)
        const Padding(
          padding: EdgeInsets.all(28),
          child: Center(child: Text('No products found. Try another search.')),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            itemCount: visible.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 230,
            ),
            itemBuilder: (_, index) => ProductCard(
              product: visible[index],
              quantity: cart[visible[index].name] ?? 0,
              onAdd: () => changeQuantity(visible[index], 1),
              onRemove: () => changeQuantity(visible[index], -1),
            ),
          ),
        ),
    ]);
  }

  Widget cartPage() {
    final chosen = products.where((p) => (cart[p.name] ?? 0) > 0).toList();
    if (chosen.isEmpty) {
      return const EmptyState(
          icon: Icons.shopping_basket_outlined,
          title: 'Your cart is empty',
          subtitle: 'Add your favourite groceries from the Shop.');
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Your Cart  •  $cartCount items',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      ...chosen.map((product) => Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              child: Row(children: [
                Text(product.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('₹${product.sellingPrice} / ${product.unit}'),
                ])),
                QuantityControl(
                  quantity: cart[product.name]!,
                  onAdd: () => changeQuantity(product, 1),
                  onRemove: () => changeQuantity(product, -1),
                ),
              ]),
            ),
          )),
      const SizedBox(height: 12),
      Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _priceLine('Items total', '₹$cartTotal'),
            _priceLine('Delivery', 'FREE'),
            const Divider(height: 22),
            _priceLine('To pay', '₹$cartTotal', bold: true),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: checkout,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: Text('Proceed to checkout  •  ₹$cartTotal'),
      ),
    ]);
  }

  Widget myOrdersPage() {
    if (orders.isEmpty) {
      return const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          subtitle: 'Your placed orders will show up here.');
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Your orders',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      ...orders.map((order) => OrderCard(order: order, admin: false)),
    ]);
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        const Icon(Icons.shopping_cart_outlined),
        if (count > 0)
          Positioned(
            right: -9,
            top: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
              child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ),
      ]);
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.quantity,
    required this.onAdd, required this.onRemove});
  final Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 0.5,
        shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Stack(children: [
                Center(child: Text(product.emoji, style: const TextStyle(fontSize: 58))),
                if (product.discount > 0)
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(5)),
                      child: Text('${(product.discount * 100 / product.price).round()}% OFF',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ]),
            ),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(product.unit, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            const SizedBox(height: 7),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('₹${product.sellingPrice}', style: const TextStyle(fontWeight: FontWeight.bold)),
                if (product.discount > 0)
                  Text('₹${product.price}', style: const TextStyle(fontSize: 10, decoration: TextDecoration.lineThrough)),
              ]),
              quantity == 0
                  ? OutlinedButton(
                      onPressed: onAdd,
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(68, 34), padding: const EdgeInsets.symmetric(horizontal: 12),
                          side: const BorderSide(color: green)),
                      child: const Text('ADD', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
                    )
                  : QuantityControl(quantity: quantity, onAdd: onAdd, onRemove: onRemove),
            ]),
          ]),
        ),
      );
}

class QuantityControl extends StatelessWidget {
  const QuantityControl({super.key, required this.quantity, required this.onAdd, required this.onRemove});
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(7)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _qtyButton(Icons.remove, onRemove),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text('$quantity', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          _qtyButton(Icons.add, onAdd),
        ]),
      );
  Widget _qtyButton(IconData icon, VoidCallback action) => InkWell(
        onTap: action,
        child: Padding(padding: const EdgeInsets.all(5), child: Icon(icon, size: 16, color: Colors.white)),
      );
}

class CheckoutDetails {
  const CheckoutDetails(this.name, this.phone, this.address);
  final String name;
  final String phone;
  final String address;
}

class CheckoutDialog extends StatefulWidget {
  const CheckoutDialog({super.key});
  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Delivery details'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: name, textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Your name'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter your name' : null),
            TextFormField(controller: phone, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (value) => value == null || value.trim().length < 10 ? 'Enter a valid phone number' : null),
            TextFormField(controller: address, maxLines: 2,
                decoration: const InputDecoration(labelText: 'Delivery address'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter your address' : null),
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Row(children: [Icon(Icons.payments_outlined, color: green), SizedBox(width: 8), Text('Cash on delivery')]),
            ),
          ])),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, CheckoutDetails(name.text.trim(), phone.text.trim(), address.text.trim()));
              }
            },
            child: const Text('Place order'),
          ),
        ],
      );
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.orders, required this.onAccept});
  final List<GroceryOrder> orders;
  final ValueChanged<GroceryOrder> onAccept;
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  bool todayOnly = true;
  bool isToday(GroceryOrder order) {
    final now = DateTime.now();
    return order.createdAt.year == now.year && order.createdAt.month == now.month && order.createdAt.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.orders.where((order) => !todayOnly || isToday(order)).toList();
    final pending = visible.where((order) => !order.accepted).length;
    final accepted = visible.where((order) => order.accepted).length;
    final revenue = visible.where((order) => order.accepted).fold<int>(0, (sum, order) => sum + order.total);
    return Scaffold(
      appBar: AppBar(title: const Text('Admin • Orders', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _adminMetric('Orders', '${visible.length}', Icons.receipt_long_outlined),
            const SizedBox(width: 8),
            _adminMetric('Pending', '$pending', Icons.hourglass_top, color: Colors.orange),
            const SizedBox(width: 8),
            _adminMetric('Accepted', '$accepted', Icons.check_circle_outline, color: green),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            const Expanded(child: Text('Order queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            FilterChip(
              label: Text(todayOnly ? 'Today' : 'All time'),
              selected: todayOnly,
              onSelected: (value) => setState(() => todayOnly = value),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(alignment: Alignment.centerLeft,
              child: Text('Accepted order value: ₹$revenue', style: TextStyle(color: Colors.grey.shade700))),
        ),
        Expanded(
          child: visible.isEmpty
              ? const EmptyState(icon: Icons.inbox_outlined, title: 'No orders for this view', subtitle: 'New customer orders will appear here.')
              : ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  ...visible.map((order) => OrderCard(
                        order: order,
                        admin: true,
                        onAccept: order.accepted ? null : () {
                          widget.onAccept(order);
                          setState(() {});
                        },
                      )),
                ]),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          color: paleGreen,
          child: const Text('Prototype admin view • Orders are stored only in this app session.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
        ),
      ]),
    );
  }

  Widget _adminMetric(String label, String value, IconData icon, {Color color = green}) =>
      Expanded(
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text(label, style: const TextStyle(fontSize: 11)),
            ]),
          ),
        ),
      );
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.admin, this.onAccept});
  final GroceryOrder order;
  final bool admin;
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    final date = '${order.createdAt.day.toString().padLeft(2, '0')}/${order.createdAt.month.toString().padLeft(2, '0')}/${order.createdAt.year}  ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: order.accepted ? paleGreen : const Color(0xFFFFF3DF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(order.accepted ? 'ACCEPTED' : 'PENDING',
                  style: TextStyle(color: order.accepted ? green : Colors.deepOrange, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 5),
          Text(date, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const Divider(height: 20),
          Text(order.customer, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (admin) Text('Phone: ${order.phone}'),
          Text(order.address, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          ...order.lines.map((line) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  Text('${line.product.emoji}  ${line.product.name} × ${line.quantity}'),
                  const Spacer(),
                  Text('₹${line.total}'),
                ]),
              )),
          const Divider(height: 20),
          Row(children: [
            const Expanded(child: Text('Cash on delivery')),
            Text('₹${order.total}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
          if (admin && !order.accepted) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.check),
                label: const Text('Accept order'),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 58, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
          ]),
        ),
      );
}

Widget _priceLine(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ]),
    );
