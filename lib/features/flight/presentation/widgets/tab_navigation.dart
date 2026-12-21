import 'package:flutter/material.dart';

class TabNavigation extends StatelessWidget {
  final ValueNotifier<int> currentTabIndex;

  const TabNavigation({super.key, required this.currentTabIndex});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: currentTabIndex,
      builder: (context, currentIndex, _) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTab(context, 'Flight Details', 0, currentIndex),
              const SizedBox(width: 8),
              _buildTab(context, 'Fare Details', 1, currentIndex),
              const SizedBox(width: 8),
              _buildTab(context, 'Baggage', 2, currentIndex),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTab(
    BuildContext context,
    String title,
    int index,
    int currentIndex,
  ) {
    final isSelected = index == currentIndex;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => currentTabIndex.value = index,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade300,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
