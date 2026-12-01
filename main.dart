import 'package:flutter/material.dart';

void main() => runApp(const ShopApp());

class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final IconData icon;
  final Color color;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.icon,
    required this.color,
    required this.description,
  });
}

const List<Product> products = [
  Product(
    id: 1,
    name: 'Wireless Headphones',
    category: 'Electronics',
    price: 59.99,
    rating: 4.5,
    icon: Icons.headphones,
    color: Colors.indigo,
    description: 'Bluetooth headphones with noise cancellation and 30-hour battery life.',
  ),
  Product(
    id: 2,
    name: 'Smart Watch',
    category: 'Electronics',
    price: 129.99,
    rating: 4.7,
    icon: Icons.watch,
    color: Colors.teal,
    description:
        'Fitness tracking, heart-rate monitor and message notifications.',
  ),
  Product(
    id: 3,
    name: 'Running Shoes',
    category: 'Fashion',
    price: 79.99,
    rating: 4.3,
    icon: Icons.directions_run,
    color: Colors.deepOrange,
    description: 'Lightweight breathable running shoes with cushioned sole.',
  ),
  Product(
    id: 4,
    name: 'Leather Backpack',
    category: 'Fashion',
    price: 99.99,
    rating: 4.8,
    icon: Icons.backpack,
    color: Colors.brown,
    description: 'Durable leather backpack with padded laptop compartment.',
  ),
  Product(
    id: 5,
    name: 'Coffee Maker',
    category: 'Home',
    price: 89.99,
    rating: 4.6,
    icon: Icons.coffee_maker,
    color: Colors.blueGrey,
    description: '12-cup programmable coffee maker with keep-warm function.',
  ),
  Product(
    id: 6,
    name: 'Desk Lamp',
    category: 'Home',
    price: 34.99,
    rating: 4.2,
    icon: Icons.lightbulb,
    color: Colors.amber,
    description:
        'LED desk lamp with adjustable brightness and USB charging port.',
  ),
  Product(
    id: 7,
    name: 'Bluetooth Speaker',
    category: 'Electronics',
    price: 45.99,
    rating: 4.4,
    icon: Icons.speaker,
    color: Colors.purple,
    description: 'Portable waterproof speaker with deep bass sound.',
  ),
  Product(
    id: 8,
    name: 'Yoga Mat',
    category: 'Fitness',
    price: 24.99,
    rating: 4.6,
    icon: Icons.self_improvement,
    color: Colors.green,
    description: 'Non-slip 6mm yoga mat with carry strap.',
  ),
];

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopEasy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<int, int> cart = {};
  String query = '';
  String category = 'All';

  int get cartCount => cart.values.fold(0, (sum, qty) => sum + qty);

  double get cartTotal {
    double total = 0;
    cart.forEach((id, qty) {
      total += products.firstWhere((p) => p.id == id).price * qty;
    });
    return total;
  }

  void addToCart(Product product) {
    setState(() => cart[product.id] = (cart[product.id] ?? 0) + 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  List<Product> get visibleProducts {
    return products.where((p) {
      final matchesCategory = category == 'All' || p.category == category;
      final matchesQuery = p.name.toLowerCase().contains(query.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      ...{for (final p in products) p.category},
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopEasy'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CartPage(cart: cart, onChanged: () => setState(() {})),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: category == c,
                      onSelected: (_) => setState(() => category = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: visibleProducts.length,
              itemBuilder: (context, index) {
                final product = visibleProducts[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: product,
                          onAdd: addToCart,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            color: product.color.withValues(alpha: 0.15),
                            width: double.infinity,
                            child: Icon(
                              product.icon,
                              size: 64,
                              color: product.color,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Colors.amber,
                                  ),
                                  Text(' ${product.rating}'),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '\$${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_shopping_cart),
                                    onPressed: () => addToCart(product),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final void Function(Product) onAdd;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 260,
            width: double.infinity,
            color: product.color.withValues(alpha: 0.15),
            child: Icon(product.icon, size: 140, color: product.color),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  product.category,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    Text(' ${product.rating} rating'),
                  ],
                ),
                const SizedBox(height: 12),
                Text(product.description),
                const SizedBox(height: 20),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.indigo,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => onAdd(product),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to Cart'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  final Map<int, int> cart;
  final VoidCallback onChanged;

  const CartPage({super.key, required this.cart, required this.onChanged});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  double get total {
    double sum = 0;
    widget.cart.forEach((id, qty) {
      sum += products.firstWhere((p) => p.id == id).price * qty;
    });
    return sum;
  }

  void updateQty(int id, int delta) {
    setState(() {
      final next = (widget.cart[id] ?? 0) + delta;
      if (next <= 0) {
        widget.cart.remove(id);
      } else {
        widget.cart[id] = next;
      }
    });
    widget.onChanged();
  }

  void checkout() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Order placed'),
        content: Text(
          'Thank you! Your order of \$${total.toStringAsFixed(2)} has been placed.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => widget.cart.clear());
              widget.onChanged();
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: items.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final product = products.firstWhere(
                        (p) => p.id == items[index].key,
                      );
                      final qty = items[index].value;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: product.color.withValues(
                            alpha: 0.15,
                          ),
                          child: Icon(product.icon, color: product.color),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)} x $qty',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => updateQty(product.id, -1),
                            ),
                            Text('$qty'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => updateQty(product.id, 1),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: checkout,
                          child: const Text('Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
