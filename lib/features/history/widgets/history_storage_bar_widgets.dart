part of 'history_storage_bar.dart';

class _StorageProgressBar extends StatelessWidget {
  final bool hasItems, isDark;
  final double? usageFraction;
  const _StorageProgressBar({
    required this.hasItems,
    this.usageFraction,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final widthFactor = (usageFraction ?? (hasItems ? 0.15 : 0.01)).clamp(
      0.01,
      1.0,
    );
    final trackBg = isDark
        ? AppColors.surfaceContainer
        : AppColors.hairlineBorder;
    final activeBarColor = isDark ? AppColors.mintSage : AppColors.forestDeep;

    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          decoration: BoxDecoration(
            color: activeBarColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
