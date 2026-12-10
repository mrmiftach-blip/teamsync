import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    required this.deptName,
    required this.onTap,
  });

  final Report report;
  final String deptName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final gapNeg = r.gap < 0;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      r.title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusBadge(r.status.label, r.status.color, dense: true),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$deptName · ${r.deptId}  •  ${r.id}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 16, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(r.pic,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Icon(Icons.flag_outlined, size: 16, color: r.priority.color),
                  const SizedBox(width: 2),
                  Text(r.priority.label,
                      style: TextStyle(
                          fontSize: 12,
                          color: r.priority.color,
                          fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Realisasi ${_n(r.realisasi)}% / target ${_n(r.target)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '(${r.gap >= 0 ? '+' : ''}${_n(r.gap)})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: gapNeg ? AppColors.danger : AppColors.success,
                    ),
                  ),
                  const Spacer(),
                  Text(fmtDate(r.updated),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
