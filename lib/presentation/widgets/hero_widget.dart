import 'package:flutter/material.dart';

class HeroWidget extends StatelessWidget {
  final String path;

  const HeroWidget({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return Image(
      image: AssetImage(path),
      width: double.infinity,
      height: 250.0,
      fit: BoxFit.cover,
    );
  }
}
