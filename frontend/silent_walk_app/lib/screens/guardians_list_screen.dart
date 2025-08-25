import 'package:flutter/material.dart';

class GuardiansListScreen extends StatelessWidget {
  const GuardiansListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Later: fetch guardians from provider / backend
    final guardians = [
      {"name": "Alice", "phone": "+880123456789"},
      {"name": "Bob", "phone": "+880987654321"},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("My Guardians")),
      body: ListView.builder(
        itemCount: guardians.length,
        itemBuilder: (context, index) {
          final g = guardians[index];
          return ListTile(
            leading: const Icon(Icons.person),
            title: Text(g["name"] ?? ""),
            subtitle: Text(g["phone"] ?? ""),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                // TODO: delete guardian
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: add guardian
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
