import 'package:flutter/material.dart';

import '../../domain/entities/pokemon_stat_entity.dart';

class PokemonStatBar extends StatelessWidget {
  final PokemonStatEntity stat;

  const PokemonStatBar({
    super.key,
    required this.stat,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final normalizedValue = (stat.baseStat / 255).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              _formatStatName(stat.name),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              stat.baseStat.toString(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: normalizedValue,
                minHeight: 8,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getStatColor(stat.baseStat),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatStatName(String name) {
    return name
        .replaceAll('-', ' ')
        .split(' ')
        .map((word) =>
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : word)
        .join(' ');
  }

  Color _getStatColor(int value) {
    if (value < 50) return Colors.red;
    if (value < 80) return Colors.orange;
    if (value < 100) return Colors.yellow.shade700;
    if (value < 120) return Colors.lightGreen;
    return Colors.green;
  }
}

