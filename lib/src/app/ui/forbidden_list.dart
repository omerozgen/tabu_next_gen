import 'package:flutter/material.dart';

class ForbiddenList extends StatelessWidget {
  final List<String> items;
  const ForbiddenList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final baseSize = MediaQuery.of(context).size.width;
    final scale = baseSize <= 360
        ? 0.9
        : (baseSize < 420
              ? 1.0
              : (baseSize < 520
                    ? 1.05
                    : (baseSize < 720 ? 1.1 : 1.15))); // basit responsive ölçek
    final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16 * scale,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Center(
              child: Text(
                items[i],
                style: textStyle,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (i != items.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(
                height: 1,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
        ],
      ],
    );
  }
}
