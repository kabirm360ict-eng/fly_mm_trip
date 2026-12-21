import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constant/app_colors.dart';
import '../utilities/app_url_launcher.dart';
export 'package:flutter_html/flutter_html.dart' show Style, Margins, HtmlPaddings, FontSize, LineHeight;

class AppHtmlHelper {
  AppHtmlHelper._();

  static String cleanHtml(dynamic rawHtml) {
    if (rawHtml == null) return '';
    String html = rawHtml.toString().trim();
    if (html.isEmpty || html.toLowerCase() == 'null') return '';

    // Remove HTML comments
    html = html.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

    // 1. Replace common HTML entities
    html = html
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&#160;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&times;', '×')
        .replaceAll('&bull;', '•');

    // 2. Remove non-printable characters, zero-width chars, BOM, private-use glyphs
    html = html.replaceAll(RegExp(r'[\uE000-\uF8FF]'), '');
    html = html.replaceAll(RegExp(r'[\u200B-\u200D\uFEFF\u00A0]'), ' ');
    html = html.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '');

    // 3. Strip intrusive HTML attributes that break mobile layout:
    // width, height, border, dir, data-*, id, class, cellspacing, cellpadding
    html = html.replaceAll(
      RegExp(r'''\s*(?:width|height|border|cellspacing|cellpadding|dir|data-[a-zA-Z0-9_-]+|id|class)=(["'])(?:(?!\1).)*\1''', caseSensitive: false),
      '',
    );

    // 4. Sanitize inline style attributes:
    // Strip out all destructive inline styles (borders, fixed widths, margins, flex, font families, css vars)
    // Keep ONLY safe, clean layout attributes: text-align, font-weight, text-decoration, font-style
    html = html.replaceAllMapped(RegExp(r'''\s*style=(["'])((?:(?!\1).)*)\1''', caseSensitive: false), (match) {
      final rawStyle = match.group(2) ?? '';
      final safeRules = <String>[];
      for (final rule in rawStyle.split(';')) {
        final trimmed = rule.trim();
        if (trimmed.isEmpty) continue;
        final colonIdx = trimmed.indexOf(':');
        if (colonIdx == -1) continue;
        final prop = trimmed.substring(0, colonIdx).trim().toLowerCase();
        final val = trimmed.substring(colonIdx + 1).trim().toLowerCase();

        if (prop == 'text-align' && (val == 'center' || val == 'right' || val == 'left' || val == 'justify')) {
          safeRules.add('text-align: $val');
        } else if (prop == 'font-weight' && (val == 'bold' || val == '700' || val == '600' || val == '800')) {
          safeRules.add('font-weight: bold');
        } else if (prop == 'text-decoration' && val.contains('underline')) {
          safeRules.add('text-decoration: underline');
        } else if (prop == 'font-style' && val.contains('italic')) {
          safeRules.add('font-style: italic');
        }
      }
      if (safeRules.isNotEmpty) {
        return ' style="${safeRules.join('; ')}"';
      }
      return '';
    });

    // 5. Clean empty or whitespace-only style attributes if any remain
    html = html.replaceAll(RegExp(r'''\s*style=(["'])\s*\1''', caseSensitive: false), '');

    // 6. Clean empty paragraphs or tags (<p></p>, <p><br></p>, etc.)
    bool changed = true;
    int iterations = 0;
    while (changed && iterations < 5) {
      final oldHtml = html;
      html = html.replaceAll(RegExp(r'<(p|span|strong|b|em|i|div)[^>]*>\s*(<br\s*/?>|\s)*</\1>', caseSensitive: false), '');
      changed = html != oldHtml;
      iterations++;
    }

    // 7. Normalize whitespace
    html = html.replaceAll(RegExp(r'>\s{2,}'), '> ');
    html = html.replaceAll(RegExp(r'\s{2,}<'), ' <');

    return html.trim();
  }

  /// Checks if the raw HTML contains non-empty visible text or content.
  static bool hasContent(dynamic rawHtml) {
    return cleanHtml(rawHtml).isNotEmpty;
  }

  /// Strips all HTML tags and returns plain text.
  static String stripHtml(dynamic rawHtml) {
    final clean = cleanHtml(rawHtml);
    if (clean.isEmpty) return '';
    return clean.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}

/// A reusable widget to render sanitized HTML content seamlessly with proper
/// typography, responsiveness, and dark/light mode compatibility.
class AppHtmlView extends StatelessWidget {
  final dynamic data;
  final Color? textColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double? lineHeight;
  final Map<String, Style>? customStyles;
  final EdgeInsetsGeometry? padding;
  final Widget? fallback;
  final void Function(String? url)? onLinkTap;

  const AppHtmlView({
    super.key,
    required this.data,
    this.textColor,
    this.fontSize,
    this.fontWeight,
    this.lineHeight,
    this.customStyles,
    this.padding,
    this.fallback,
    this.onLinkTap,
  });

  static String clean(dynamic rawHtml) => AppHtmlHelper.cleanHtml(rawHtml);
  static bool hasContent(dynamic rawHtml) => AppHtmlHelper.hasContent(rawHtml);

  @override
  Widget build(BuildContext context) {
    final cleanData = AppHtmlHelper.cleanHtml(data);

    if (cleanData.isEmpty) {
      return fallback ?? const SizedBox.shrink();
    }

    final effectiveColor = textColor ?? Colors.grey.shade800;
    final effectiveFontSize = fontSize ?? 13.5.sp;
    final effectiveLineHeight = lineHeight ?? 1.5;

    final defaultStyles = <String, Style>{
      "*": Style(backgroundColor: Colors.transparent, margin: Margins.zero, padding: HtmlPaddings.zero),
      "body": Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        fontSize: FontSize(effectiveFontSize),
        color: effectiveColor,
        fontWeight: fontWeight ?? FontWeight.normal,
        backgroundColor: Colors.transparent,
        lineHeight: LineHeight.number(effectiveLineHeight),
      ),
      "p": Style(
        margin: Margins.only(bottom: 8.h),
        backgroundColor: Colors.transparent,
        fontSize: FontSize(effectiveFontSize),
        color: effectiveColor,
        fontWeight: fontWeight ?? FontWeight.normal,
        lineHeight: LineHeight.number(effectiveLineHeight),
      ),
      "span": Style(backgroundColor: Colors.transparent, fontSize: FontSize(effectiveFontSize)),
      "strong": Style(backgroundColor: Colors.transparent, fontWeight: FontWeight.bold),
      "b": Style(backgroundColor: Colors.transparent, fontWeight: FontWeight.bold),
      "em": Style(backgroundColor: Colors.transparent, fontStyle: FontStyle.italic),
      "i": Style(backgroundColor: Colors.transparent, fontStyle: FontStyle.italic),
      "u": Style(backgroundColor: Colors.transparent, textDecoration: TextDecoration.underline),
      "ul": Style(
        margin: Margins.only(top: 4.h, bottom: 8.h, left: 16.w),
        padding: HtmlPaddings.zero,
      ),
      "ol": Style(
        margin: Margins.only(top: 4.h, bottom: 8.h, left: 16.w),
        padding: HtmlPaddings.zero,
      ),
      "li": Style(
        margin: Margins.only(bottom: 6.h),
        padding: HtmlPaddings.zero,
        fontSize: FontSize(effectiveFontSize),
        color: effectiveColor,
        lineHeight: LineHeight.number(effectiveLineHeight),
      ),
      "h1": Style(
        fontSize: FontSize(effectiveFontSize + 5.sp),
        fontWeight: FontWeight.bold,
        color: AppColors.seed,
        margin: Margins.only(top: 14.h, bottom: 6.h),
      ),
      "h2": Style(
        fontSize: FontSize(effectiveFontSize + 3.5.sp),
        fontWeight: FontWeight.bold,
        color: AppColors.seed,
        margin: Margins.only(top: 14.h, bottom: 6.h),
      ),
      "h3": Style(
        fontSize: FontSize(effectiveFontSize + 2.sp),
        fontWeight: FontWeight.bold,
        color: AppColors.seed,
        margin: Margins.only(top: 12.h, bottom: 5.h),
      ),
      "h4": Style(
        fontSize: FontSize(effectiveFontSize + 1.sp),
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        margin: Margins.only(top: 10.h, bottom: 4.h),
      ),
      "h5": Style(
        fontSize: FontSize(effectiveFontSize),
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        margin: Margins.only(top: 8.h, bottom: 3.h),
      ),
      "h6": Style(
        fontSize: FontSize(effectiveFontSize - 1.sp),
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        margin: Margins.only(top: 6.h, bottom: 2.h),
      ),
      "a": Style(color: AppColors.seed, textDecoration: TextDecoration.underline),
      "table": Style(
        margin: Margins.only(top: 8.h, bottom: 12.h),
        width: Width(100, Unit.percent),
        border: Border.all(color: Colors.grey.shade300, width: 1.w),
        backgroundColor: Colors.white,
      ),
      "thead": Style(backgroundColor: AppColors.seed.withValues(alpha: 0.08)),
      "th": Style(
        padding: HtmlPaddings.symmetric(horizontal: 10.w, vertical: 8.h),
        fontSize: FontSize(effectiveFontSize),
        fontWeight: FontWeight.bold,
        color: AppColors.seed,
        border: Border.all(color: Colors.grey.shade200, width: 0.5.w),
        backgroundColor: AppColors.seed.withValues(alpha: 0.06),
      ),
      "tr": Style(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5.w),
        ),
      ),
      "td": Style(
        padding: HtmlPaddings.symmetric(horizontal: 10.w, vertical: 8.h),
        fontSize: FontSize(effectiveFontSize - 0.5.sp),
        color: effectiveColor,
        border: Border.all(color: Colors.grey.shade200, width: 0.5.w),
      ),
    };

    if (customStyles != null) {
      defaultStyles.addAll(customStyles!);
    }

    Widget content = Html(
      data: cleanData,
      style: defaultStyles,
      onLinkTap: (url, _, _) {
        if (onLinkTap != null) {
          onLinkTap!(url);
        } else if (url != null && url.isNotEmpty) {
          launchAppUrl(type: UrlLauncherType.url, value: url);
        }
      },
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return content;
  }
}
