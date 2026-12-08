import 'package:flutter/material.dart';

/// Authentic Egyptian License Plate widget (`EGYPT | مصر`) with blue top header,
/// metallic rivet dots, vertical gray center divider, Arabic letters on the right,
/// and Arabic-Indic numerals on the left.
class EgyptLicensePlate extends StatelessWidget {
  const EgyptLicensePlate({
    super.key,
    required this.plate,
    this.compact = false,
  });

  final String plate;
  final bool compact;

  static const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static String toArabicIndic(String input) {
    final buf = StringBuffer();
    for (final code in input.runes) {
      final ch = String.fromCharCode(code);
      final idx = int.tryParse(ch);
      if (idx != null && idx >= 0 && idx <= 9) {
        buf.write(_arabicDigits[idx]);
      } else {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  static String toWesternDigits(String input) {
    final buf = StringBuffer();
    for (final code in input.runes) {
      final ch = String.fromCharCode(code);
      final idx = _arabicDigits.indexOf(ch);
      if (idx != -1) {
        buf.write('$idx');
      } else {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  /// Splits a combined plate string like "س أ ر 4821" or "س ج ط ٢٥٩٤" into (letters, digits).
  static (String letters, String digits) splitPlate(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return ('س ج ط', '٢٥٩٤');

    final lettersBuf = <String>[];
    final digitsBuf = <String>[];

    for (final token in clean.split(RegExp(r'\s+'))) {
      final western = toWesternDigits(token);
      if (RegExp(r'^\d+$').hasMatch(western)) {
        digitsBuf.add(toArabicIndic(western));
      } else {
        // Handle mixed token like "سجر4821"
        for (final rune in token.runes) {
          final ch = String.fromCharCode(rune);
          final w = toWesternDigits(ch);
          if (RegExp(r'^\d$').hasMatch(w)) {
            digitsBuf.add(toArabicIndic(w));
          } else {
            lettersBuf.add(ch);
          }
        }
      }
    }

    final letters = lettersBuf.isEmpty ? 'س أ ر' : lettersBuf.join(' ');
    final digits = digitsBuf.isEmpty ? '٤٨٢١' : digitsBuf.join();
    return (letters, digits);
  }

  @override
  Widget build(BuildContext context) {
    final (letters, digits) = splitPlate(plate);
    final headerHeight = compact ? 18.0 : 28.0;
    final bodyHeight = compact ? 28.0 : 48.0;
    final width = compact ? 138.0 : 240.0;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(compact ? 6 : 10),
          border: Border.all(color: const Color(0xFF0C192C), width: compact ? 1.2 : 1.8),
          boxShadow: compact
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x1F0C192C),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 4.8 : 8.2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Egyptian Blue Top Bar: EGYPT (left) | مصر (right)
              Container(
                height: headerHeight,
                padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
                decoration: const BoxDecoration(
                  color: Color(0xFF1D6AA8),
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF0C192C), width: 1.4),
                  ),
                ),
                child: Stack(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'EGYPT',
                          style: TextStyle(
                            color: const Color(0xFF09131F),
                            fontSize: compact ? 10 : 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'مصر',
                          style: TextStyle(
                            color: const Color(0xFF09131F),
                            fontSize: compact ? 11 : 17,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                        ),
                      ],
                    ),
                    if (!compact) ...[
                      Positioned(
                        left: 0,
                        top: 3,
                        child: _RivetDot(),
                      ),
                      Positioned(
                        right: 0,
                        top: 3,
                        child: _RivetDot(),
                      ),
                    ],
                  ],
                ),
              ),

              // White Plate Body: Arabic-Indic Digits (left) | Gray Divider | Arabic Letters (right)
              SizedBox(
                height: bodyHeight,
                child: Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(
                          digits,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF09131F),
                            fontSize: compact ? 14 : 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: compact ? 1.0 : 2.0,
                            height: 1.05,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: compact ? 2 : 3,
                      height: bodyHeight,
                      color: const Color(0xFF9CA3AF),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          letters,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF09131F),
                            fontSize: compact ? 13 : 22,
                            fontWeight: FontWeight.w800,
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
        ),
      ),
    );
  }
}

class _RivetDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFD1D5DB),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF4B5563), width: 0.6),
      ),
    );
  }
}
