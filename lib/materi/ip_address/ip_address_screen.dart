import 'package:flutter/material.dart';
import '../../services/localization_service.dart';
import '../materi_detail_layout.dart';

class IpAddressScreen extends StatelessWidget {
  const IpAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MateriDetailLayout(
      title: localizationService.translate('materi_ip_title'),
      themeColor: const Color(0xFFAD8B73),
    );
  }
}
