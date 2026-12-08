import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';

class K3Screen extends StatelessWidget {
  const K3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_k3_title'),
      themeColor: const Color(0xFFAD8B73),
    );
  }
}
