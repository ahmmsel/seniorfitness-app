import 'package:flutter/material.dart';

class ChallengeImageWidget extends StatelessWidget {
  final String imageUrl;

  const ChallengeImageWidget({required this.imageUrl, super.key});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: double.infinity,
      height: 300,
      fit: BoxFit.cover,
    );
  }
}

// Widget: ChallengeImageWidget
