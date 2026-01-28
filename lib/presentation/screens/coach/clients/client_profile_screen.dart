import 'package:flutter/material.dart';

class ClientProfileScreen extends StatelessWidget {
  final String clientName;

  const ClientProfileScreen({super.key, required this.clientName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عرض الملف'), centerTitle: true),
      body: Center(
        child: Text(
          'ملف $clientName',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
