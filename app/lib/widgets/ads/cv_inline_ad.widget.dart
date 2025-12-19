import 'dart:io';

import 'package:app/widgets/ads/admob_inline_ad.widget.dart';
import 'package:flutter/material.dart';

class BjjInlineAdWidget extends StatefulWidget {
  const BjjInlineAdWidget({super.key});

  @override
  State<BjjInlineAdWidget> createState() => _BjjInlineAdWidgetState();
}

class _BjjInlineAdWidgetState extends State<BjjInlineAdWidget> {
  @override
  Widget build(BuildContext context) {
    return _buildAnuncioAdmob();
  }

  Widget _buildAnuncioAdmob() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  return Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            Platform.isAndroid
                                ? const Color(0xFF222222)
                                : Colors.transparent,
                        width: 0.5,
                      ),
                    ),
                    child: AdmobInlineAdWidget(width: maxWidth),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
