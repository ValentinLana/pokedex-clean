import 'package:flutter/material.dart';

class PokemonTypeChip extends StatelessWidget {
  final String type;

  const PokemonTypeChip({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _capitalize(type),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Color _getTypeColor(String type) {
    return switch (type.toLowerCase()) {
      'normal' => const Color(0xFFA8A878),
      'fire' => const Color(0xFFF08030),
      'water' => const Color(0xFF6890F0),
      'electric' => const Color(0xFFF8D030),
      'grass' => const Color(0xFF78C850),
      'ice' => const Color(0xFF98D8D8),
      'fighting' => const Color(0xFFC03028),
      'poison' => const Color(0xFFA040A0),
      'ground' => const Color(0xFFE0C068),
      'flying' => const Color(0xFFA890F0),
      'psychic' => const Color(0xFFF85888),
      'bug' => const Color(0xFFA8B820),
      'rock' => const Color(0xFFB8A038),
      'ghost' => const Color(0xFF705898),
      'dragon' => const Color(0xFF7038F8),
      'dark' => const Color(0xFF705848),
      'steel' => const Color(0xFFB8B8D0),
      'fairy' => const Color(0xFFEE99AC),
      _ => const Color(0xFF68A090),
    };
  }
}

