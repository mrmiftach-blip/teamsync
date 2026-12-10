import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme.dart';

/// Halaman tujuan untuk semua menu yang belum dikembangkan (MVP).
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.construction_rounded,
                    size: 46, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text('$title segera hadir',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                'Fitur ini belum termasuk dalam versi MVP dan sedang dikembangkan. '
                'Menu dengan teks kabur menandakan fitur tahap berikutnya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(180, 48)),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, Routes.backlog),
                icon: const Icon(Icons.view_list_outlined),
                label: const Text('Lihat jadwalnya di Product Backlog'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
