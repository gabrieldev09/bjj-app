import 'package:app/widgets/icones/no_cached_image_container.widget.dart';
import 'package:flutter/material.dart';

class IconeGoogleWidget extends StatelessWidget {
  final double size;

  const IconeGoogleWidget({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return NoCachedImageContainerWidget(
      size: size,
      asset: 'assets/images/icone_google.webp',
    );
  }
}
