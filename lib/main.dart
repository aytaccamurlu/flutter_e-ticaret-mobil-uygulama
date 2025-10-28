import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(const MyAppRoot());

class MyAppRoot extends StatelessWidget {
  const MyAppRoot({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aytaç Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const MyApp(),
    );
  }
}

class Product {
  final int id;
  final String title;
  final double price;
  final String category;
  final String image;
  final String description;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.image,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        title: json['title'],
        price: (json['price'] as num).toDouble(),
        category: json['category'],
        image: json['image'],
        description: json['description'] ?? "",
      );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<Product> products = [];
  List<String> categories = ['all'];
  String selectedCategory = 'all';
  Map<int, int> cart = {};
  bool loading = true;
  bool showCart = false;
  String searchQuery = "";

  final Map<String, String> categoryTranslations = {
    'all': 'Tümü',
    'electronics': 'Elektronik',
    'jewelery': 'Takı',
    "men's clothing": 'Erkek Giyim',
    "women's clothing": 'Kadın Giyim',
  };

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final catRes = await http.get(
      Uri.parse('https://fakestoreapi.com/products/categories'),
    );
    final prodRes = await http.get(
      Uri.parse('https://fakestoreapi.com/products'),
    );

    categories.addAll(List<String>.from(json.decode(catRes.body)));
    products = (json.decode(prodRes.body) as List)
        .map((e) => Product.fromJson(e))
        .toList();

    setState(() => loading = false);
  }

  int get totalItems => cart.values.fold(0, (sum, item) => sum + item);
  double get totalPrice {
    double sum = 0;
    for (var entry in cart.entries) {
      final p = products.firstWhere((e) => e.id == entry.key);
      sum += p.price * entry.value;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade800,
        leading: showCart
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => showCart = false),
              )
            : null,
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', width: 30, height: 30),
            const SizedBox(width: 10),
            const Text(
              "E-Ticaret",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 5, right: 5),
                child: TextField(
                  onChanged: (val) =>
                      setState(() => searchQuery = val.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Ara...',
                    filled: true,
                    fillColor: Colors.white.withAlpha(30),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    hintStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(8),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: Icon(
                  showCart ? Icons.store : Icons.shopping_cart,
                  size: 30,
                  color: Colors.white,
                ),
                onPressed: () => setState(() => showCart = !showCart),
              ),
              if (totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      totalItems.toString(),
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: showCart
                      ? buildCartPage()
                      : isMobile
                          ? buildMobileLayout()
                          : buildDesktopLayout(),
                ),
                Container(
                  height: 45,
                  alignment: Alignment.center,
                  // ignore: deprecated_member_use
                  color: Colors.black.withOpacity(0),
                  child: const Text(
                    '© 2025 Aytaç Flutter Projesi',
                    style: TextStyle(
                      color: Colors.black54,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget buildMobileLayout() {
    final screenWidth = MediaQuery.of(context).size.width;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: screenWidth * 0.28,
          color: Colors.indigo.shade50,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  "KATEGORİLER",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.indigo,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: categories.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        margin: const EdgeInsets.symmetric(
                            vertical: 2, horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.blue.shade100
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          categoryTranslations[cat] ?? cat.toUpperCase(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.blue : Colors.black,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: buildHomePage(isMobile: true)),
      ],
    );
  }

  Widget buildDesktopLayout() {
    final screenWidth = MediaQuery.of(context).size.width;
    return Row(
      children: [
        Container(
          width: screenWidth * 0.28,
          color: Colors.indigo.shade50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 1, vertical: 8),
                child: Text(
                  "KATEGORİLER",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.indigo,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: categories.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        margin: const EdgeInsets.symmetric(
                            vertical: 2, horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.blue.shade100
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          categoryTranslations[cat] ?? cat.toUpperCase(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.blue : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: buildHomePage()),
      ],
    );
  }

  Widget buildHomePage({bool isMobile = false}) {
    final filtered = products.where((p) {
      final matchCategory =
          selectedCategory == 'all' || p.category == selectedCategory;
      final matchSearch =
          searchQuery.isEmpty || p.title.toLowerCase().contains(searchQuery);
      return matchCategory && matchSearch;
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: filtered.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: isMobile ? 0.45 : 0.7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemBuilder: (context, index) {
        final p = filtered[index];
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.network(
                    p.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  p.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    child: const Text("Detay"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(
                            product: p,
                            categoryName:
                                categoryTranslations[p.category] ?? p.category,
                            onAddToCart: () {
                              setState(() {
                                cart[p.id] = (cart[p.id] ?? 0) + 1;
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildCartPage() {
    final cartItems = products
        .where((p) => cart.containsKey(p.id))
        .map((p) => MapEntry(p, cart[p.id]!))
        .toList();

    if (cartItems.isEmpty) {
      return const Center(child: Text('Sepet boş'));
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: cartItems.map((entry) {
              final product = entry.key;
              final quantity = entry.value;
              return ListTile(
                leading: Image.network(product.image, width: 50),
                title: Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${product.price.toStringAsFixed(2)} ₺ x $quantity',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        setState(() {
                          if (quantity > 1) {
                            cart[product.id] = quantity - 1;
                          } else {
                            cart.remove(product.id);
                          }
                        });
                      },
                    ),
                    Text(quantity.toString()),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () =>
                          setState(() => cart[product.id] = quantity + 1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => cart.remove(product.id)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          // ignore: deprecated_member_use
          color: Colors.indigo.withOpacity(0.1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Toplam: ${totalPrice.toStringAsFixed(2)} ₺',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              ElevatedButton(
                onPressed: totalItems == 0
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              title: const Text(
                                "Satın Alındı!",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.indigo,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: SizedBox(
                                width: double.maxFinite,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Satın alınan ürünler:",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...cartItems.map(
                                      (e) =>
                                          Text("- ${e.key.title} x${e.value}"),
                                    ),
                                    const SizedBox(height: 10),
                                    Divider(color: Colors.grey.shade400),
                                    Text(
                                      "Toplam Tutar: ${totalPrice.toStringAsFixed(2)} ₺",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                Center(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(
                                        255,
                                        122,
                                        230,
                                        230,
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      setState(() => cart.clear());
                                    },
                                    child: const Text("Kapat"),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 107, 233, 233),
                ),
                child: const Text('Satın Al'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final String categoryName;
  final VoidCallback onAddToCart; // sepete ekleme fonksiyonu

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.categoryName,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    // Basit Türkçe açıklama çevirisi
    String descriptionTr = product.description
        .replaceAll("men", "erkek")
        .replaceAll("women", "kadın")
        .replaceAll("clothing", "giyim")
        .replaceAll("jewelery", "takı")
        .replaceAll("cotton", "pamuk")
        .replaceAll("comfortable", "rahat")
        .replaceAll("great", "harika")
        .replaceAll("product", "ürün")
        .replaceAll("perfect", "mükemmel");

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade800,
        title: const Text("Ürün Detayı"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                product.image,
                height: 250,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Kategori: $categoryName",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              "Fiyat: ${product.price.toStringAsFixed(2)} ₺",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Açıklama:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              descriptionTr.isEmpty
                  ? "Bu ürün hakkında açıklama bulunmamaktadır."
                  : product.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text(
                  "Sepete Ekle",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  onAddToCart(); // ana sayfadaki sepete ekler
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Ürün sepete eklendi!"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
