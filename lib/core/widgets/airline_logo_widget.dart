import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constant/app_images.dart';
import '../constant/app_urls.dart';

class AirlineLogoWidget extends StatelessWidget {
  final String logoPath;
  final double width;
  final double height;
  final BoxFit fit;

  const AirlineLogoWidget({
    super.key,
    required this.logoPath,
    this.width = 32,
    this.height = 32,
    this.fit = BoxFit.contain,
  });

  String get _logoUrl {
    if (logoPath.isEmpty || logoPath.startsWith('assets/')) {
      return '';
    }
    if (logoPath.startsWith('http://') || logoPath.startsWith('https://')) {
      return logoPath;
    }
    try {
      final base = AppUrls.imageBaseUrl;
      final prefix = base.endsWith('/')
          ? base.substring(0, base.length - 1)
          : base;
      final path = logoPath.startsWith('/') ? logoPath.substring(1) : logoPath;
      return "$prefix/$path";
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = _logoUrl;
    if (url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => SizedBox(
          width: width,
          height: height,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) => Image.asset(
          AppImages.noImage,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    } else {
      final assetPath = logoPath.isNotEmpty && logoPath.startsWith('assets/')
          ? logoPath
          : AppImages.noImage;
      return Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          AppImages.noImage,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }
  }
}
