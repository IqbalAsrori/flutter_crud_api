import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ============================
// MODEL PRODUCT
// ============================
class Product {
  final int id;
  final String title;
  final String description;
  final double price;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json["id"],
      title: json["title"],
      description: json["description"],
      price: (json["price"] ?? 0).toDouble(),
      createdAt: DateTime.now(),
    );
  }
}

// ============================
// MAIN APP
// ============================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CRUD FakeStoreAPI",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.blueGrey[50],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.indigo[900],
          titleTextStyle: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ============================
// HOME PAGE
// ============================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Product? createdProduct;

  // ============================
  // CREATE
  // ============================
  Future<void> createProduct(String title, String description) async {
    final url = Uri.parse("https://fakestoreapi.com/products");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title,
          "description": description,
          "price": 10.0, // default
          "image": "https://i.pravatar.cc", // default
          "category": "others"
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        setState(() {
          createdProduct = Product.fromJson(data);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil dibuat"), backgroundColor: Colors.green),
        );
      } else {
        throw Exception("Gagal create");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // ============================
  // UPDATE
  // ============================
  Future<void> updateProduct(int id, String title, String description) async {
    final url = Uri.parse("https://fakestoreapi.com/products/$id");

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title,
          "description": description,
          "price": createdProduct!.price,
          "category": "others",
          "image": "https://i.pravatar.cc",
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          createdProduct = Product.fromJson(data);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil diupdate!"), backgroundColor: Colors.green),
        );
      } else {
        throw Exception("Gagal update");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // ============================
  // DELETE
  // ============================
  Future<void> deleteProduct(int id) async {
    final url = Uri.parse("https://fakestoreapi.com/products/$id");

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        setState(() {
          createdProduct = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil dihapus!"), backgroundColor: Colors.green),
        );
      } else {
        throw Exception("Gagal delete");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // ============================
  // DIALOG TAMBAH
  // ============================
  void showAddDialog() {
    final nameC = TextEditingController();
    final jobC = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Data"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, decoration: const InputDecoration(label: Text("Nama"))),
            TextField(controller: jobC, decoration: const InputDecoration(label: Text("Pekerjaan"))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              if (nameC.text.isNotEmpty && jobC.text.isNotEmpty) {
                createProduct(nameC.text, jobC.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }

  // ============================
  // DIALOG UPDATE
  // ============================
  void showUpdateDialog(Product product) {
    final titleC = TextEditingController(text: product.title);
    final descC = TextEditingController(text: product.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Data"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleC, decoration: const InputDecoration(label: Text("Nama"))),
            TextField(controller: descC, decoration: const InputDecoration(label: Text("Pekerjaan"))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              updateProduct(product.id, titleC.text, descC.text);
              Navigator.pop(context);
            },
            child: const Text("Update"),
          )
        ],
      ),
    );
  }

  // ============================
  // DIALOG DELETE
  // ============================
  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Data"),
        content: const Text("Yakin ingin menghapus data ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              deleteProduct(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Hapus"),
          )
        ],
      ),
    );
  }

  // ============================
  // UI
  // ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CRUD FakeStoreAPI")),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        backgroundColor: Colors.indigo[900],
        child: const Icon(Icons.add, size: 28),
      ),
      body: Center(
        child: createdProduct == null
            ? Text(
          "Belum ada data",
          style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w500),
        )
            : Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          createdProduct!.title,
                          style: GoogleFonts.montserrat(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      PopupMenuButton(
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: "update", child: Text("Update")),
                          PopupMenuItem(value: "delete", child: Text("Delete")),
                        ],
                        onSelected: (value) {
                          if (value == "update") {
                            showUpdateDialog(createdProduct!);
                          } else if (value == "delete") {
                            showDeleteDialog(createdProduct!.id);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    createdProduct!.description,
                    style: GoogleFonts.openSans(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text("Harga: \$${createdProduct!.price}"),
                  Text("ID Produk: ${createdProduct!.id}"),
                  const SizedBox(height: 10),
                  Text(
                    "Dibuat: ${DateFormat("dd MMM yyyy, HH:mm").format(createdProduct!.createdAt)}",
                    style: GoogleFonts.openSans(
                        fontSize: 14, color: Colors.blueGrey, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
