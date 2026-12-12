import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String initials;
  final String fullName;
  final String specialtyName;
  final String email;
  final String identification;
  final bool isMedicVerified;

  const ProfileHeaderCard({
    super.key,
    required this.initials,
    required this.fullName,
    required this.specialtyName,
    required this.email,
    required this.identification,
    required this.isMedicVerified,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final avatar = CircleAvatar(
          radius: isMobile ? 30 : 36,
          backgroundColor: palette.accent.withValues(alpha: 0.12),
          child: Text(
            initials.isNotEmpty ? initials : 'DR',
            style: TextStyle(
              fontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: palette.accent,
            ),
          ),
        );

        final badgeColor = isMedicVerified ? palette.success : palette.warning;
        final badgeBg = isMedicVerified ? palette.successBg : palette.warningBg;
        final badgeIcon = isMedicVerified ? Icons.verified : Icons.hourglass_bottom_rounded;
        final badgeLabel = isMedicVerified ? 'Médico Verificado' : 'Verificación Pendiente';

        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  fullName.isNotEmpty ? fullName : 'Doctor',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    color: palette.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 14, color: badgeColor),
                      const SizedBox(width: 4),
                      Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              specialtyName,
              style: TextStyle(
                fontSize: 14,
                color: palette.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.email_outlined, size: 14, color: palette.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      email,
                      style: TextStyle(fontSize: 12, color: palette.textSecondary),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.badge_outlined, size: 14, color: palette.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'C.I.: $identification',
                      style: TextStyle(fontSize: 12, color: palette.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              avatar,
              SizedBox(width: isMobile ? 14 : 20),
              Expanded(child: details),
            ],
          ),
        );
      },
    );
  }
}
