part of 'visual_effect_selector_card.dart';

class _EffectCatalogCard extends StatelessWidget {
  final _EffectItem item;
  final bool isSelected;
  final bool isDark;
  final Color primaryAccent;
  final VoidCallback onTap;

  const _EffectCatalogCard({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.primaryAccent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = isDark
        ? AppColors.primaryContainer.withValues(alpha: 0.35)
        : AppColors.forestDeep.withValues(alpha: 0.08);
    final inactiveBg = isDark
        ? AppColors.surfaceContainer
        : AppColors.offWhiteCanvas;
    final activeBorder = primaryAccent;
    final inactiveBorder = isDark
        ? AppColors.surfaceContainerHighest
        : AppColors.hairlineBorder;

    final titleColor = isSelected
        ? (isDark ? AppColors.onSurface : AppColors.forestDeep)
        : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurface);

    final subColor = isDark
        ? AppColors.outline
        : AppColors.lightOnSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${item.label}, filter preset',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 108,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? activeBorder : inactiveBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    item.icon,
                    size: 20,
                    color: isSelected
                        ? primaryAccent
                        : (isDark
                              ? AppColors.outline
                              : AppColors.lightOnSurfaceVariant),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: primaryAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        size: 9,
                        color: isDark
                            ? AppColors.obsidianBase
                            : AppColors.white,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: titleColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subLabel,
                    style: TextStyle(
                      fontSize: 9,
                      fontFamily: 'monospace',
                      color: subColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
