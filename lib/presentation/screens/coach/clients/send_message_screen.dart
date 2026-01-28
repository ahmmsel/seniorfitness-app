import 'package:flutter/material.dart';

class SendMessageScreen extends StatelessWidget {
  final String recipient;

  const SendMessageScreen({super.key, required this.recipient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ارسال رسالة'), centerTitle: true),
      body: Center(
        child: Text(
          'إرسال رسالة إلى $recipient',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
