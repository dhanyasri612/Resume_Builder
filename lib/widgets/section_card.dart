import 'package:flutter/material.dart';

import '../models/resume_section.dart';

// Icon per section type
IconData _iconForType(SectionType type) {
  switch (type) {
    case SectionType.education:
      return Icons.school_outlined;
    case SectionType.skills:
      return Icons.psychology_outlined;
    case SectionType.projects:
      return Icons.rocket_launch_outlined;
    case SectionType.experience:
      return Icons.work_outline;
    case SectionType.custom:
      return Icons.widgets_outlined;
    case SectionType.certification:
      return Icons.verified_outlined;
    case SectionType.publication:
      return Icons.menu_book_outlined;
  }
}

Color _colorForType(SectionType type) {
  switch (type) {
    case SectionType.education:
      return const Color(0xFF3B82F6);
    case SectionType.skills:
      return const Color(0xFF8B5CF6);
    case SectionType.projects:
      return const Color(0xFF10B981);
    case SectionType.experience:
      return const Color(0xFFF59E0B);
    case SectionType.custom:
      return const Color(0xFF64748B);
    case SectionType.certification:
      return const Color(0xFF0EA5E9);
    case SectionType.publication:
      return const Color(0xFFEC4899);
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.section,
    required this.onEdit,
    required this.onDelete,
    required this.dragHandle,
  });

  final ResumeSection section;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget dragHandle;

  @override
  Widget build(BuildContext context) {
    final typeColor = _colorForType(section.type);
    final typeIcon = _iconForType(section.type);
    final meta = [
      if (section.subtitle.trim().isNotEmpty) section.subtitle.trim(),
      if (section.date.trim().isNotEmpty) section.date.trim(),
      if (section.score.trim().isNotEmpty) section.score.trim(),
    ].join('  |  ');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type icon
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(typeIcon, size: 20, color: typeColor),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          section.type.label,
                          style: TextStyle(
                            color: typeColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    section.description.trim().isNotEmpty
                        ? section.description
                        : (meta.isNotEmpty ? meta : 'No details added yet.'),
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                      height: 1.45,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _ActionButton(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        color: const Color(0xFF0F3D5E),
                        onTap: onEdit,
                      ),
                      const SizedBox(width: 6),
                      _ActionButton(
                        icon: Icons.delete_outline,
                        label: 'Delete',
                        color: const Color(0xFFEF4444),
                        onTap: onDelete,
                      ),
                      const SizedBox(width: 4),
                      dragHandle,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
