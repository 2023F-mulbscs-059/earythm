import 'dart:io';

import 'package:flutter/material.dart';

/// File-based artwork for io platforms.
Widget artworkImage(String path) => Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ArtPlaceholder(),
    );

class ArtPlaceholder extends StatelessWidget {
  const ArtPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0x338B5CF6), Color(0x3322D3EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.graphic_eq, color: Color(0xFFA78BFA), size: 20),
    );
  }
}
