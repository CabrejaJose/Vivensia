import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.dart';

/// Avatar con iniciales. Decorativo: el nombre debe mostrarse junto a él.
class VivAvatar extends StatelessWidget {
  const VivAvatar({required this.name, super.key, this.size = 40});

  final String name;
  final double size;

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: VivRadius.pillAll,
        ),
        child: Text(
          initialsOf(name),
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}
