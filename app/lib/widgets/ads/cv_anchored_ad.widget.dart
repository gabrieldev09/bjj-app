import 'package:app/widgets/ads/admob_anchored_ad.widget.dart';
import 'package:flutter/material.dart';

class BjjAnchoredAdWidget extends StatefulWidget {
  const BjjAnchoredAdWidget({super.key});

  @override
  State<BjjAnchoredAdWidget> createState() => _BjjAnchoredAdWidgetState();
}

class _BjjAnchoredAdWidgetState extends State<BjjAnchoredAdWidget> {
  @override
  Widget build(BuildContext context) {
    return _buildAnuncioAdmob();
  }

  Widget _buildAnuncioAdmob() {
    return Column(
      children: [
        const Row(children: [Expanded(child: AdmobAnchoredAdWidget())]),
      ],
    );
  }
}
