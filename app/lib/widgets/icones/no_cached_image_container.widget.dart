import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NoCachedImageContainerWidget extends StatefulWidget {
  final String asset;
  final double size;

  const NoCachedImageContainerWidget({
    super.key,
    required this.asset,
    required this.size,
  });

  @override
  State<NoCachedImageContainerWidget> createState() =>
      _NoCachedImageContainerWidgetState();
}

class _NoCachedImageContainerWidgetState
    extends State<NoCachedImageContainerWidget> {
  late Future<Uint8List> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadAsset();
  }

  Future<Uint8List> _loadAsset() async {
    final ByteData data = await rootBundle.load(widget.asset);
    return data.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: MemoryImage(snapshot.data!),
                fit: BoxFit.contain,
              ),
            ),
          );
        }
        return SizedBox(
          width: widget.size,
          height: widget.size,
        );
      },
    );
  }
}
