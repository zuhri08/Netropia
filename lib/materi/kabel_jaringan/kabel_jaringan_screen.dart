import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';
import 'pengertian_kabel_screen.dart';

class KabelJaringanScreen extends StatelessWidget {
  const KabelJaringanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_kabel_title'),
      themeColor: const Color(0xFFAD8B73),
      onMateriTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const PengertianKabelScreen(),
          ),
        );
      },
    );
  }
}
