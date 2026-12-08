import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';
import 'perangkat_jaringan_materi_screen.dart';

class PerangkatJaringanScreen extends StatelessWidget {
  const PerangkatJaringanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_perangkat_title'),
      themeColor: const Color(0xFFAD8B73),
      onMateriTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PerangkatJaringanMateriScreen(),
          ),
        );
      },
    );
  }
}
