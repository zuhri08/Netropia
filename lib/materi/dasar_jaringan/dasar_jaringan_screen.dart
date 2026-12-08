import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';
import 'pengertian_jaringan_screen.dart';

class DasarJaringanScreen extends StatelessWidget {
  const DasarJaringanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_dasar_title'),
      themeColor: const Color(0xFFAD8B73),
      onMateriTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PengertianJaringanScreen(),
          ),
        );
      },
    );
  }
}
