import 'package:flutter/material.dart';
import '../../features/flight/presentation/widgets/custom_back_button.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool isDarkTheme;
  final Color? backgroundColor;
  final bool centerTitle;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.isDarkTheme = false,
    this.backgroundColor,
    this.centerTitle = true,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      automaticallyImplyLeading: showBackButton,
      backgroundColor: backgroundColor ?? (isDarkTheme ? Colors.transparent : Colors.grey.shade50),
      centerTitle: centerTitle,
      titleSpacing: centerTitle ? NavigationToolbar.kMiddleSpacing : 12,
      leadingWidth: showBackButton ? 60 : null,
      leading: showBackButton
          ? Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: CustomBackButton(isDarkTheme: isDarkTheme),
              ),
            )
          : null,
      title: Column(
        crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: isDarkTheme ? Colors.white : Colors.black87, fontSize: 18),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(fontSize: 12, color: isDarkTheme ? Colors.white70 : Colors.grey.shade600, fontWeight: FontWeight.normal),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
