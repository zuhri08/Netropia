import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';

class KomponenKomputerScreen extends StatelessWidget {
  const KomponenKomputerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_komponen_title'),
      themeColor: const Color(0xFFAD8B73),
    );
  }
}
