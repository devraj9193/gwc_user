import 'dart:convert';
import 'dart:math';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Widget webImage(
    String url, {
      double? width,
      double? height,
      BoxFit fit = BoxFit.cover,
      double borderRadius = 0,
      bool isHovered = false,
    }) {
  if (!kIsWeb) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
      ),
    );
  }

  return _WebImage(
    url: url,
    width: width,
    height: height,
    fit: fit,
    borderRadius: borderRadius,
    isHovered: isHovered,
  );
}

class _WebImage extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final bool isHovered;

  const _WebImage({
    required this.url,
    this.width,
    this.height,
    required this.fit,
    required this.borderRadius,
    required this.isHovered,
  });

  @override
  State<_WebImage> createState() => _WebImageState();
}

class _WebImageState extends State<_WebImage> {
  late final String viewType;
  late html.ImageElement image;
  String? _resolvedPlaceholderUrl;

  double? naturalWidth;
  double? naturalHeight;

  @override
  void initState() {
    super.initState();

    viewType =
    "img_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}";

    image = html.ImageElement();
    image.src = widget.url;

    image.onLoad.listen((_) {
      if (mounted) {
        setState(() {
          naturalWidth = image.naturalWidth.toDouble();
          naturalHeight = image.naturalHeight.toDouble();
        });
      }
    });

    // ✅ Load placeholder asset URL properly
    _loadPlaceholderAsset();

    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(viewType, (id) {
      final wrapper = html.DivElement()
        ..style.display = "flex"
        ..style.justifyContent = "center"
        ..style.alignItems = "center"
        ..style.overflow = "hidden"
        ..style.borderRadius = "${widget.borderRadius}px";

      image.onError.listen((_) {
        // ✅ Use resolved placeholder URL
        if (_resolvedPlaceholderUrl != null) {
          image.src = _resolvedPlaceholderUrl!;
        }
      });

      image.style.transition = "transform 300ms";
      image.style.transform = widget.isHovered ? "scale(1.05)" : "scale(1)";
      image.style.borderRadius = "${widget.borderRadius}px";

      switch (widget.fit) {
        case BoxFit.cover:
          image.style.width = "100%";
          image.style.height = "100%";
          image.style.objectFit = "cover";
          break;

        case BoxFit.fill:
          image.style.width = "100%";
          image.style.height = "100%";
          image.style.objectFit = "fill";
          break;

        case BoxFit.contain:
          image.style.maxWidth = "100%";
          image.style.maxHeight = "100%";
          image.style.objectFit = "contain";
          break;

        default:
          image.style.objectFit = "contain";
      }

      wrapper.append(image);

      return wrapper;
    });
  }

  // ✅ Load asset URL using AssetBundle
  Future<void> _loadPlaceholderAsset() async {
    try {
      // Get the asset manifest to find the correct hashed path
      final manifest = await AssetManifest.loadFromAssetBundle(
        DefaultAssetBundle.of(context),
      );

      // Check if asset exists and get the correct path
      final assets = manifest.listAssets();
      final placeholderAsset = assets.firstWhere(
            (asset) => asset.contains('assets/images/placeholder'),
        orElse: () => '',
      );

      if (placeholderAsset.isNotEmpty) {
        // ✅ Use AssetBundle to get the actual URL
        final data = await DefaultAssetBundle.of(context).load(placeholderAsset);
        final bytes = data.buffer.asUint8List();

        // Convert to base64 for direct use
        final base64 = base64Encode(bytes);
        setState(() {
          _resolvedPlaceholderUrl = 'data:image/png;base64,$base64';
        });
      }
    } catch (e) {
      debugPrint('Error loading placeholder: $e');
      // Fallback: try direct path (works in debug, may fail in release)
      setState(() {
        _resolvedPlaceholderUrl = 'assets/images/placeholder.png';
      });
    }
  }

  @override
  void didUpdateWidget(covariant _WebImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      image.src = widget.url;
    }

    image.style.transform =
    widget.isHovered ? "scale(1.05)" : "scale(1)";
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width ?? naturalWidth ?? 200;
    final h = widget.height ?? naturalHeight ?? 200;

    return SizedBox(
      width: w,
      height: h,
      child: HtmlElementView(viewType: viewType),
    );
  }
}

//
// import 'dart:math';
// import 'dart:html' as html;
// import 'dart:ui_web' as ui_web;
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
//
// Widget webImage(
//     String url, {
//       double? width,
//       double? height,
//       BoxFit fit = BoxFit.cover,
//       double borderRadius = 0,
//       bool isHovered = false,
//     }) {
//   if (!kIsWeb) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(borderRadius),
//       child: Image.network(
//         url,
//         width: width,
//         height: height,
//         fit: fit,
//       ),
//     );
//   }
//
//   return _WebImage(
//     url: url,
//     width: width,
//     height: height,
//     fit: fit,
//     borderRadius: borderRadius,
//     isHovered: isHovered,
//   );
// }
//
// class _WebImage extends StatefulWidget {
//   final String url;
//   final double? width;
//   final double? height;
//   final BoxFit fit;
//   final double borderRadius;
//   final bool isHovered;
//
//   const _WebImage({
//     required this.url,
//     this.width,
//     this.height,
//     required this.fit,
//     required this.borderRadius,
//     required this.isHovered,
//   });
//
//   @override
//   State<_WebImage> createState() => _WebImageState();
// }
//
// class _WebImageState extends State<_WebImage> {
//   late final String viewType;
//
//   late html.ImageElement image;
//
//   double? naturalWidth;
//   double? naturalHeight;
//
//   @override
//   void initState() {
//     super.initState();
//
//     viewType =
//     "img_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}";
//
//     image = html.ImageElement();
//
//     image.src = widget.url;
//
//     image.onLoad.listen((_) {
//       setState(() {
//         naturalWidth = image.naturalWidth.toDouble();
//         naturalHeight = image.naturalHeight.toDouble();
//       });
//     });
//
//     // ignore: undefined_prefixed_name
//     ui_web.platformViewRegistry.registerViewFactory(viewType, (id) {
//       final wrapper = html.DivElement()
//         ..style.display = "flex"
//         ..style.justifyContent = "center"
//         ..style.alignItems = "center"
//         ..style.overflow = "hidden"
//         ..style.borderRadius = "${widget.borderRadius}px";
//
//       image.onError.listen((_) {
//         image.src = 'assets/images/placeholder.png';
//       });
//
//       image.style.transition = "transform 300ms";
//       image.style.transform = widget.isHovered ? "scale(1.05)" : "scale(1)";
//       image.style.borderRadius = "${widget.borderRadius}px";
//
//       switch (widget.fit) {
//         case BoxFit.cover:
//           image.style.width = "100%";
//           image.style.height = "100%";
//           image.style.objectFit = "cover";
//           break;
//
//         case BoxFit.fill:
//           image.style.width = "100%";
//           image.style.height = "100%";
//           image.style.objectFit = "fill";
//           break;
//
//         case BoxFit.contain:
//           image.style.maxWidth = "100%";
//           image.style.maxHeight = "100%";
//           image.style.objectFit = "contain";
//           break;
//
//         default:
//           image.style.objectFit = "contain";
//       }
//
//       wrapper.append(image);
//
//       return wrapper;
//     });
//   }
//
//   @override
//   void didUpdateWidget(covariant _WebImage oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     if (oldWidget.url != widget.url) {
//       image.src = widget.url;
//     }
//
//     image.style.transform =
//     widget.isHovered ? "scale(1.05)" : "scale(1)";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final w = widget.width ?? naturalWidth ?? 200;
//     final h = widget.height ?? naturalHeight ?? 200;
//
//     return SizedBox(
//       width: w,
//       height: h,
//       child: HtmlElementView(viewType: viewType),
//     );
//   }
// }