part of 'bento_cards.dart';

class _BentoGaugeRing extends StatelessWidget {
  final double value;
  final String text;
  final Color ringColor;
  final Color textColor;
  final List<BoxShadow>? shadows;

  const _BentoGaugeRing({
    required this.value,
    required this.text,
    required this.ringColor,
    required this.textColor,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110.0,
      height: 110.0,
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: shadows),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 4.5,
              backgroundColor: ringColor.withValues(alpha: 0.15),
              color: ringColor,
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
