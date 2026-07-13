import 'package:flutter/material.dart';

enum EgyptianPlateType {
  private,
  taxi,
  commercial,
  bus,
  tourist,
  diplomatic,
  customs,
  police,
}

extension EgyptianPlateTypeX on EgyptianPlateType {
  String get label => switch (this) {
        EgyptianPlateType.private => 'Private (Malaky)',
        EgyptianPlateType.taxi => 'Taxi',
        EgyptianPlateType.commercial => 'Commercial Truck',
        EgyptianPlateType.bus => 'Bus / Government',
        EgyptianPlateType.tourist => 'Tourist / Limousine',
        EgyptianPlateType.diplomatic => 'Diplomatic',
        EgyptianPlateType.customs => 'Customs / Temporary',
        EgyptianPlateType.police => 'Police',
      };

  String get apiKey => name.toUpperCase();

  Color get bandColor => switch (this) {
        EgyptianPlateType.private => const Color(0xFF6DB8FF),
        EgyptianPlateType.taxi => const Color(0xFFFF9933),
        EgyptianPlateType.commercial => const Color(0xFFCC3333),
        EgyptianPlateType.bus => const Color(0xFFA6A6A6),
        EgyptianPlateType.tourist => const Color(0xFFE0CC99),
        EgyptianPlateType.diplomatic => const Color(0xFF008040),
        EgyptianPlateType.customs => const Color(0xFFFFDD33),
        EgyptianPlateType.police => const Color(0xFF003399),
      };

  // Band text is white for most, except light colors need dark text
  Color get bandTextColor => switch (this) {
        EgyptianPlateType.tourist => Colors.black87,
        EgyptianPlateType.customs => Colors.black87,
        _ => Colors.white,
      };

  static EgyptianPlateType fromApiKey(String? key) {
    if (key == null) return EgyptianPlateType.private;
    return EgyptianPlateType.values.firstWhere(
      (e) => e.apiKey == key.toUpperCase(),
      orElse: () => EgyptianPlateType.private,
    );
  }
}

/// Renders an Egyptian vehicle license plate with the standard layout:
/// colored top band (with flag + EGYPT/Ù…ØµØ±) and split lower section
/// (letters right | numbers left).
class EgyptianPlateWidget extends StatelessWidget {
  final String letters;
  final String numbers;
  final EgyptianPlateType type;
  final double width;

  const EgyptianPlateWidget({
    super.key,
    required this.letters,
    required this.numbers,
    this.type = EgyptianPlateType.private,
    this.width = 240,
  });

  @override
  Widget build(BuildContext context) {
    final bandColor = type.bandColor;
    final textColor = type.bandTextColor;
    final numberFontSize = width * 0.125;
    final bandHeight = width * 0.115;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(width * 0.018),
        border: Border.all(color: Colors.black, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // â”€â”€ Top band â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            height: bandHeight,
            decoration: BoxDecoration(
              color: bandColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(width * 0.016),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: width * 0.03),
            child: Row(
              children: [
                _EgyptianFlag(height: bandHeight * 0.6),
                SizedBox(width: width * 0.025),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        'Ù…ØµØ±',
                        style: TextStyle(
                          fontSize: bandHeight * 0.38,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'EGYPT',
                        style: TextStyle(
                          fontSize: bandHeight * 0.33,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // â”€â”€ Number section â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          IntrinsicHeight(
            child: Row(
              children: [
                // Numbers (left)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: width * 0.045),
                    child: Text(
                      numbers.isEmpty ? '----' : numbers,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: numberFontSize,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                Container(width: 1.5, color: Colors.black26),
                // Letters (right)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: width * 0.045),
                    child: Text(
                      letters.isEmpty ? '---' : letters.characters.join(' '),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: numberFontSize,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EgyptianFlag extends StatelessWidget {
  final double height;
  const _EgyptianFlag({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 1.5,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: Column(
          children: [
            Expanded(child: Container(color: const Color(0xFFCE1126))),
            Expanded(child: Container(color: Colors.white)),
            Expanded(child: Container(color: Colors.black)),
          ],
        ),
      ),
    );
  }
}
