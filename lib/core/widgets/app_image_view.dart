import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constant/app_images.dart';

class AppCachedNetworkImage extends StatelessWidget {
  const AppCachedNetworkImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.radius,
    this.fit,
  });
  final String url;
  final double? height, width, radius;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? 5),
      child: CachedNetworkImage(
        // imageUrl: "${AppUrls.imageBaseUrl}/$url",
        imageUrl: "https://test.com/images/$url",
        height: height ?? 100,
        width: width ?? 100,
        fit: fit ?? BoxFit.cover,
        placeholder: (_, _) => Image.asset(AppImages.noImage, fit: BoxFit.fill),
        errorWidget: (_, _, _) =>
            Image.asset(AppImages.noImage, fit: BoxFit.fill),
      ),
    );
  }
}
