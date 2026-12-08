import 'package:flutter/material.dart';
import 'package:foodwastey_mobile/core/theme.dart';

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://adinata-alaudin51-foodwaste.pws.cs.ui.ac.id',
);

class ReportImage extends StatelessWidget {
  const ReportImage({
    super.key,
    this.picture,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
  });
  final String? picture;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final fallback =
        placeholder ??
        Container(
          color: AppColors.accent,
          width: double.infinity,
          height: 150,
          alignment: Alignment.center,
          child: Center(
            child: Text('Tidak ada foto', textAlign: TextAlign.center),
          ),
        );

    final p = picture;
    if (p == null || p.isEmpty) return fallback;
    final url = p.startsWith('http') ? p : '$apiBaseUrl$p';
    return Image.network(
      url,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
