import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class PrescriptionFormSectionCard extends StatelessWidget {
  final String title;
  final Widget? action;
  final List<Widget> children;

  const PrescriptionFormSectionCard({
    super.key,
    required this.title,
    this.action,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 720;

        final titleRow = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: palette.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                title,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: palette.primary),
              ),
            ),
          ],
        );

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isCompact ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (action != null && isCompact) ...[
                titleRow,
                const SizedBox(height: 8),
                action!,
              ] else ...[
                Row(
                  children: [
                    Expanded(child: titleRow),
                    if (action != null) ...[
                      const SizedBox(width: 12),
                      Flexible(child: action!),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        );
      },
    );
  }
}
