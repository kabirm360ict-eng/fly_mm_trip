import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../bloc/fare_rules/fare_rules_bloc.dart';
import '../bloc/fare_rules/fare_rules_event.dart';
import '../bloc/fare_rules/fare_rules_state.dart';
import 'policy_tab.dart';

class FareRulesTab extends StatefulWidget {
  final String? searchId;
  final String? flightId;
  final VoidCallback? onRetry;

  const FareRulesTab({super.key, this.searchId, this.flightId, this.onRetry});

  @override
  State<FareRulesTab> createState() => _FareRulesTabState();
}

class _FareRulesTabState extends State<FareRulesTab> {
  @override
  void initState() {
    super.initState();
    _fetchRules();
  }

  @override
  void didUpdateWidget(covariant FareRulesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchId != oldWidget.searchId || widget.flightId != oldWidget.flightId) {
      _fetchRules(force: true);
    }
  }

  void _fetchRules({bool force = false}) {
    final sId = widget.searchId?.trim() ?? '';
    final fId = widget.flightId?.trim() ?? '';
    if (sId.isNotEmpty && fId.isNotEmpty) {
      final bloc = context.read<FareRulesBloc>();
      if (!force && bloc.state is FareRulesSuccessState) {
        return;
      }
      bloc.add(GetFareRulesEvent(searchId: sId, flightId: fId));
    }
  }

  void _handleRetry() {
    if (widget.onRetry != null) {
      widget.onRetry!();
    } else {
      _fetchRules(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sId = widget.searchId?.trim() ?? '';
    final fId = widget.flightId?.trim() ?? '';

    if (sId.isEmpty || fId.isEmpty) {
      return const PolicyTab();
    }

    return BlocBuilder<FareRulesBloc, FareRulesState>(
      builder: (context, state) {
        if (state is FareRulesLoadingState || state is FareRulesInitialState) {
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(cs),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 16.w),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(strokeWidth: 2.5),
                        SizedBox(height: 16.h),
                        Text(
                          'Loading fare rules...',
                          style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is FareRulesFailureState) {
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(cs),
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 36.sp, color: Colors.orange.shade700),
                        SizedBox(height: 12.h),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700),
                        ),
                        SizedBox(height: 16.h),
                        OutlinedButton.icon(
                          onPressed: _handleRetry,
                          icon: Icon(Icons.refresh_rounded, size: 16.sp),
                          label: const Text('Try Again'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.seed,
                            side: const BorderSide(color: AppColors.seed),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is FareRulesSuccessState) {
          final data = state.fareRules.data;
          final hasData = data != null &&
              (data is! String || data.trim().isNotEmpty) &&
              (data is! List || data.isNotEmpty) &&
              (data is! Map || data.isNotEmpty);

          if (!hasData) {
            return const PolicyTab();
          }

          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(cs, onRefresh: _handleRetry),
                Padding(padding: EdgeInsets.all(16.w), child: _buildRulesContent(data, cs)),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHeader(ColorScheme cs, {VoidCallback? onRefresh}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: cs.primary.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.gavel_rounded, size: 16.sp, color: cs.primary),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Fare Rules & Policies',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: cs.primary),
            ),
          ),
          if (onRefresh != null)
            InkWell(
              onTap: onRefresh,
              borderRadius: BorderRadius.circular(16.r),
              child: Padding(
                padding: EdgeInsets.all(4.r),
                child: Icon(Icons.refresh_rounded, size: 16.sp, color: cs.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRulesContent(dynamic data, ColorScheme cs) {
    if (data == null) {
      return _buildEmptyState();
    }

    if (data is String) {
      return _buildStringContent(data, cs);
    }

    if (data is List) {
      return _buildListContent(data, cs);
    }

    if (data is Map) {
      if (data.isEmpty) return _buildEmptyState();
      return _buildMapContent(data, cs);
    }

    return SelectableText(
      data.toString(),
      style: TextStyle(fontSize: 13.sp, height: 1.5, color: cs.onSurface.withValues(alpha: 0.85)),
    );
  }

  Widget _buildStringContent(String raw, ColorScheme cs) {
    if (raw.trim().isEmpty) return _buildEmptyState();

    final lower = raw.toLowerCase();
    final isRichHtml =
        lower.contains('<table') ||
        lower.contains('<ul') ||
        lower.contains('<ol') ||
        lower.contains('<h1') ||
        lower.contains('<h2') ||
        lower.contains('<h3') ||
        lower.contains('<h4');

    if (isRichHtml) {
      final cleanedHtml = raw.trim().replaceAll('&nbsp;', ' ').replaceAll(RegExp(r'<p[^>]*>(?:\s|<br[^>]*>|<span[^>]*>\s*</span>)*</p>'), '');

      return Html(
        data: cleanedHtml,
        style: {
          "body": Style(
            fontSize: FontSize(13.sp),
            color: Colors.black87,
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            lineHeight: LineHeight.number(1.5),
          ),
          "h3": Style(fontSize: FontSize(14.5.sp), fontWeight: FontWeight.bold, color: AppColors.seed, margin: Margins.only(top: 8, bottom: 6)),
          "h4": Style(fontSize: FontSize(13.5.sp), fontWeight: FontWeight.w700, color: Colors.black87, margin: Margins.only(top: 8, bottom: 4)),
          "p": Style(fontSize: FontSize(13.sp), color: Colors.black87, margin: Margins.only(bottom: 6), lineHeight: LineHeight.number(1.45)),
          "strong": Style(fontWeight: FontWeight.bold, color: Colors.black87),
          "table": Style(
            backgroundColor: Colors.grey.shade50,
            border: Border.all(color: cs.outline.withValues(alpha: 0.15)),
            margin: Margins.symmetric(vertical: 8),
          ),
          "th": Style(padding: HtmlPaddings.all(8), backgroundColor: cs.primary.withValues(alpha: 0.08), fontWeight: FontWeight.bold),
          "td": Style(
            padding: HtmlPaddings.all(8),
            border: Border(bottom: BorderSide(color: cs.outline.withValues(alpha: 0.1))),
          ),
          "hr": Style(
            margin: Margins.symmetric(vertical: 8),
            border: Border(bottom: BorderSide(color: cs.outline.withValues(alpha: 0.15), width: 1)),
          ),
        },
      );
    }

    final normalized = raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</?p[^>]*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</?span[^>]*>', caseSensitive: false), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&');

    final lines = normalized.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    if (lines.isEmpty) return _buildEmptyState();

    final List<_FareRuleSection> sections = [];
    final List<String> notes = [];
    final List<String> unclassified = [];

    _FareRuleSection? currentSection;

    for (final line in lines) {
      if (line.startsWith('*') ||
          line.toLowerCase().startsWith('note:') ||
          line.toLowerCase().startsWith('important:') ||
          line.toLowerCase().startsWith('disclaimer:')) {
        if (currentSection != null) {
          sections.add(currentSection);
          currentSection = null;
        }
        notes.add(line);
        continue;
      }

      final colonIndex = line.indexOf(':');
      if (colonIndex != -1 && colonIndex < 35 && !line.substring(0, colonIndex).contains('=')) {
        final titlePart = line.substring(0, colonIndex).trim();
        final restPart = line.substring(colonIndex + 1).trim();

        if (currentSection != null) {
          sections.add(currentSection);
          currentSection = null;
        }

        if (restPart.isNotEmpty) {
          sections.add(_FareRuleSection(title: titlePart, content: restPart, icon: _getSectionIcon(titlePart)));
        } else {
          currentSection = _FareRuleSection(title: titlePart, content: '', icon: _getSectionIcon(titlePart));
        }
      } else {
        if (currentSection != null) {
          if (currentSection.content.isEmpty) {
            currentSection = _FareRuleSection(title: currentSection.title, content: line, icon: currentSection.icon);
          } else {
            currentSection = _FareRuleSection(title: currentSection.title, content: '${currentSection.content}\n$line', icon: currentSection.icon);
          }
        } else {
          unclassified.add(line);
        }
      }
    }

    if (currentSection != null) {
      sections.add(currentSection);
    }

    if (sections.isEmpty && notes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: unclassified.map((item) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 6.h, right: 8.w),
                  child: Icon(Icons.circle, size: 6.r, color: cs.primary),
                ),
                Expanded(
                  child: SelectableText(
                    item,
                    style: TextStyle(fontSize: 13.sp, height: 1.45, color: cs.onSurface.withValues(alpha: 0.85)),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (unclassified.isNotEmpty)
          ...unclassified.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: SelectableText(
                item,
                style: TextStyle(fontSize: 13.sp, height: 1.45, color: cs.onSurface.withValues(alpha: 0.85)),
              ),
            ),
          ),
        ...sections.map((sec) => _buildSectionCard(sec, cs)),
        if (notes.isNotEmpty) _buildNotesCard(notes, cs),
      ],
    );
  }

  Widget _buildSectionCard(_FareRuleSection section, ColorScheme cs, {Widget? customBody}) {
    final sectionColor = _getSectionColor(section.title, cs);
    final isFormula = section.content.contains('=') || section.content.contains('+');

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: sectionColor.withValues(alpha: 0.07),
              borderRadius: BorderRadius.vertical(top: Radius.circular(9.r)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(4.5.r),
                  decoration: BoxDecoration(color: sectionColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Icon(section.icon, size: 13.sp, color: sectionColor),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    section.title,
                    style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
          if (customBody != null)
            customBody
          else
            Padding(
              padding: EdgeInsets.all(12.w),
              child: isFormula
                  ? Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 2.h, right: 6.w),
                            child: Icon(Icons.calculate_outlined, size: 14.sp, color: Colors.grey.shade600),
                          ),
                          Expanded(
                            child: SelectableText(
                              section.content,
                              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: Colors.black87, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    )
                  : SelectableText(
                      section.content,
                      style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(List<String> notes, ColorScheme cs) {
    return Container(
      margin: EdgeInsets.only(top: 4.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h, right: 8.w),
            child: Icon(Icons.info_outline_rounded, size: 16.sp, color: const Color(0xFFD97706)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: notes.map((note) {
                final cleanNote = note.startsWith('*') ? note.substring(1).trim() : note.trim();
                return Padding(
                  padding: EdgeInsets.only(bottom: notes.indexOf(note) == notes.length - 1 ? 0 : 6.h),
                  child: Text(
                    cleanNote,
                    style: TextStyle(fontSize: 12.sp, color: const Color(0xFF92400E), height: 1.4, fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListContent(List list, ColorScheme cs) {
    if (list.isEmpty) return _buildEmptyState();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: list.asMap().entries.map((entry) {
        final item = entry.value;

        if (item is Map) {
          return _buildMapContent(item, cs);
        }

        if (item is String) {
          return _buildStringContent(item, cs);
        }

        return Container(
          margin: EdgeInsets.only(bottom: 8.h),
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: cs.outline.withValues(alpha: 0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 5.h, right: 8.w),
                child: Icon(Icons.circle, size: 5.r, color: cs.primary),
              ),
              Expanded(
                child: SelectableText(
                  item.toString(),
                  style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: cs.onSurface.withValues(alpha: 0.85)),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMapContent(Map map, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: map.entries.map((entry) {
        final keyStr = entry.key.toString().replaceAll('_', ' ').trim();
        final capitalizedKey = keyStr.isEmpty ? 'RULES' : keyStr[0].toUpperCase() + (keyStr.length > 1 ? keyStr.substring(1) : '');
        final val = entry.value;

        if (val is Map) {
          return _buildSectionCard(
            _FareRuleSection(title: capitalizedKey, content: '', icon: _getSectionIcon(capitalizedKey)),
            cs,
            customBody: Padding(padding: EdgeInsets.all(12.w), child: _buildMapContent(val, cs)),
          );
        }

        String contentStr = '';
        if (val is List) {
          contentStr = val.map((v) => '• ${v.toString()}').join('\n');
        } else {
          contentStr = val?.toString() ?? '--';
        }

        return _buildSectionCard(_FareRuleSection(title: capitalizedKey, content: contentStr, icon: _getSectionIcon(capitalizedKey)), cs);
      }).toList(),
    );
  }

  IconData _getSectionIcon(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('cancel') || lower.contains('refund') || lower.contains('void')) {
      return Icons.cancel_outlined;
    }
    if (lower.contains('re-issue') || lower.contains('reissue') || lower.contains('change') || lower.contains('reschedule')) {
      return Icons.published_with_changes_rounded;
    }
    if (lower.contains('valid') || lower.contains('period') || lower.contains('time')) {
      return Icons.event_available_outlined;
    }
    if (lower.contains('baggage') || lower.contains('luggage') || lower.contains('weight')) {
      return Icons.luggage_outlined;
    }
    if (lower.contains('no show') || lower.contains('noshow') || lower.contains('penalty')) {
      return Icons.person_off_outlined;
    }
    if (lower.contains('child') || lower.contains('infant') || lower.contains('passenger')) {
      return Icons.people_outline_rounded;
    }
    return Icons.article_outlined;
  }

  Color _getSectionColor(String title, ColorScheme cs) {
    final lower = title.toLowerCase();
    if (lower.contains('cancel') || lower.contains('void') || lower.contains('penalty') || lower.contains('no show')) {
      return const Color(0xFFD32F2F);
    }
    if (lower.contains('re-issue') || lower.contains('reissue') || lower.contains('change')) {
      return const Color(0xFF0288D1);
    }
    if (lower.contains('valid') || lower.contains('period')) {
      return const Color(0xFF2E7D32);
    }
    if (lower.contains('refund')) {
      return const Color(0xFF7B1FA2);
    }
    return cs.primary;
  }

  Widget _buildEmptyState() {
    return const PolicyTab();
  }
}

class _FareRuleSection {
  final String title;
  final String content;
  final IconData icon;

  _FareRuleSection({required this.title, required this.content, required this.icon});
}
