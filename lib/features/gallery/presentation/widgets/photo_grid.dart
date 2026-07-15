import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

/// A scrollable grid of device photos.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({super.key, required this.assets, required this.onTap});

  final List<AssetEntity> assets;
  final ValueChanged<AssetEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: assets.length,
      itemBuilder: (BuildContext context, int index) {
        final AssetEntity asset = assets[index];
        return GestureDetector(
          onTap: () => onTap(asset),
          child: _Thumbnail(asset: asset),
        );
      },
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.asset});

  final AssetEntity asset;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: asset.thumbnailDataWithSize(const ThumbnailSize.square(200)),
      builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
        final Uint8List? data = snapshot.data;
        if (data != null) {
          return Image.memory(data, fit: BoxFit.cover);
        }
        return const ColoredBox(color: Colors.white10);
      },
    );
  }
}
