import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../../data/models/app_models.dart';
import 'rw2ha_logo.dart';

enum ReceiptPrinterStage { processing, printing, complete }
enum ReceiptFeedMotion { smooth, stepped }

/// Tactile thermal receipt printer with machined dark housing, recessed OLED status screen,
/// stepped 10-pause paper feed animation, and 40-tooth serrated tear edge.
class ReceiptPrinter extends StatefulWidget {
  const ReceiptPrinter({
    super.key,
    required this.stage,
    required this.paper,
    this.header,
    this.feedMotion = ReceiptFeedMotion.stepped,
    this.animate = true,
  });

  final ReceiptPrinterStage stage;
  final Widget paper;
  final Widget? header;
  final ReceiptFeedMotion feedMotion;
  final bool animate;

  @override
  State<ReceiptPrinter> createState() => _ReceiptPrinterState();
}

class _ReceiptPrinterState extends State<ReceiptPrinter> with SingleTickerProviderStateMixin {
  static const Curve _easeOut = Cubic(0.23, 1, 0.32, 1);
  static const Curve _easeInOut = Cubic(0.77, 0, 0.175, 1);

  late final AnimationController _feedController;
  late final Animation<double> _steppedFeed;
  late final Animation<double> _smoothFeed;

  @override
  void initState() {
    super.initState();
    _feedController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );

    // Mirrors the exact 10-pause stepped thermal paper feed keyframes
    _steppedFeed = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: -0.98, end: -0.91), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.91), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.91, end: -0.81), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.81), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.81, end: -0.70), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.70), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.70, end: -0.58), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.58), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.58, end: -0.45), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.45), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.45, end: -0.32), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.32), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.32, end: -0.20), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.20), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.20, end: -0.10), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.10), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.10, end: -0.03), weight: 7.5),
      TweenSequenceItem(tween: ConstantTween(-0.03), weight: 3.0),
      TweenSequenceItem(tween: Tween(begin: -0.03, end: 0.0), weight: 5.5),
    ]).animate(_feedController);

    _smoothFeed = Tween<double>(begin: -0.98, end: 0.0).animate(
      CurvedAnimation(parent: _feedController, curve: _easeInOut),
    );

    _syncAnimation(initial: true);
  }

  @override
  void didUpdateWidget(covariant ReceiptPrinter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage) {
      _syncAnimation(initial: false);
    }
  }

  void _syncAnimation({required bool initial}) {
    final reduceMotion = !widget.animate;
    if (widget.stage == ReceiptPrinterStage.processing) {
      _feedController.value = 0.0;
    } else if (widget.stage == ReceiptPrinterStage.printing) {
      if (reduceMotion) {
        _feedController.value = 1.0;
      } else {
        _feedController.forward(from: initial ? 0.0 : _feedController.value);
      }
    } else {
      if (reduceMotion) {
        _feedController.value = 1.0;
      } else if (_feedController.value < 1.0 && !_feedController.isAnimating) {
        _feedController.forward();
      }
    }
  }

  @override
  void dispose() {
    _feedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final reduceMotion = !widget.animate || MediaQuery.disableAnimationsOf(context);
    final isVisible = widget.stage != ReceiptPrinterStage.processing;
    final activeFeed = widget.feedMotion == ReceiptFeedMotion.stepped ? _steppedFeed : _smoothFeed;

    final statusText = switch (widget.stage) {
      ReceiptPrinterStage.processing => isAr ? 'جاري معالجة الطلب...' : 'Processing your order',
      ReceiptPrinterStage.printing => isAr ? 'جاري طباعة الإيصال...' : 'Printing your receipt',
      ReceiptPrinterStage.complete => isAr ? 'تم تأكيد الطلب بنجاح' : 'Order complete',
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Machined Printer Housing
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF0A0E14), width: 1.2),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF232B38), Color(0xFF141922)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x550C192C),
                    blurRadius: 32,
                    offset: Offset(0, 18),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.header != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: widget.header!,
                        ),
                      // Recessed OLED Screen
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0D12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF040608)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40FFFFFF),
                              blurRadius: 0,
                              offset: Offset(0, 0.5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            _PrinterStatusIndicator(
                              stage: widget.stage,
                              reduceMotion: reduceMotion,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
                                switchInCurve: _easeOut,
                                switchOutCurve: _easeOut,
                                transitionBuilder: (child, animation) => FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.35),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                                child: Align(
                                  key: ValueKey(widget.stage),
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    statusText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: widget.stage == ReceiptPrinterStage.complete
                                              ? const Color(0xFFD1FAE5)
                                              : const Color(0xFF9CA3AF),
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Bottom Paper Feed Slot
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: -16,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF06080C),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF020305)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Output Paper Chute (clips & feeds the serrated thermal receipt)
            Transform.translate(
              offset: const Offset(0, -14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRect(
                  child: Stack(
                    children: [
                      AnimatedOpacity(
                        opacity: isVisible ? 1.0 : 0.0,
                        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 160),
                        curve: _easeOut,
                        child: AnimatedBuilder(
                          animation: activeFeed,
                          builder: (context, child) {
                            return FractionalTranslation(
                              translation: Offset(0, isVisible ? activeFeed.value : -1.0),
                              child: child,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Container(
                              decoration: const BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x2E0C192C),
                                    blurRadius: 20,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipPath(
                                clipper: const _SerratedReceiptClipper(teeth: 40, depth: 4),
                                child: Container(
                                  width: double.infinity,
                                  color: const Color(0xFFFAF9F6),
                                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                                  child: widget.paper,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isVisible)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 10,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x990C192C), Color(0x000C192C)],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrinterStatusIndicator extends StatelessWidget {
  const _PrinterStatusIndicator({
    required this.stage,
    required this.reduceMotion,
  });

  final ReceiptPrinterStage stage;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final isComplete = stage == ReceiptPrinterStage.complete;
    return SizedBox(
      width: 20,
      height: 20,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 160),
        child: isComplete
            ? const Icon(
                Icons.check_circle_rounded,
                key: ValueKey('complete'),
                size: 18,
                color: Color(0xFF22C55E),
              )
            : const SizedBox(
                key: ValueKey('working'),
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9CA3AF)),
                ),
              ),
      ),
    );
  }
}

class _SerratedReceiptClipper extends CustomClipper<Path> {
  const _SerratedReceiptClipper({required this.teeth, required this.depth});

  final int teeth;
  final double depth;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - depth);

    final segments = teeth * 2;
    final step = size.width / segments;
    for (int i = 0; i < segments; i++) {
      final x = size.width - ((i + 1) * step);
      final y = i.isEven ? size.height : size.height - depth;
      path.lineTo(x, y);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _SerratedReceiptClipper oldClipper) =>
      oldClipper.teeth != teeth || oldClipper.depth != depth;
}

/// Ready-to-use Boost Performance thermal paper layout for an InvoiceModel.
class BoostReceiptPaper extends StatelessWidget {
  const BoostReceiptPaper({
    super.key,
    required this.invoice,
    required this.lang,
  });

  final InvoiceModel invoice;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final isAr = lang == 'ar';
    const ink = Color(0xFF141820);
    const muted = Color(0xFF5A6475);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Rw2haLogo(size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BOOST PERFORMANCE',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: ink,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    '17 Al-Maqrizi St, Heliopolis • 01101179922',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _ReceiptDashedRule(),
        const SizedBox(height: 10),
        _ReceiptRow(
          label: isAr ? 'رقم الفاتورة' : 'INVOICE',
          value: invoice.number,
          bold: true,
        ),
        _ReceiptRow(
          label: isAr ? 'التاريخ' : 'DATE',
          value: AppFormatters.dateShort(invoice.date, lang),
        ),
        _ReceiptRow(
          label: isAr ? 'السيارة' : 'VEHICLE',
          value: invoice.carLabel,
        ),
        const SizedBox(height: 8),
        const _ReceiptDashedRule(),
        const SizedBox(height: 10),
        for (final item in invoice.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${item.title.of(lang)} ×${item.qty}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: ink,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppFormatters.price(item.lineTotal, lang),
                  style: AppTheme.tabular(
                    const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const _ReceiptDashedRule(),
        const SizedBox(height: 8),
        _ReceiptRow(
          label: isAr ? 'المجموع' : 'SUBTOTAL',
          value: AppFormatters.price(invoice.subtotal, lang),
        ),
        if (invoice.discount > 0)
          _ReceiptRow(
            label: isAr ? 'الخصم' : 'DISCOUNT',
            value: '-${AppFormatters.price(invoice.discount, lang)}',
          ),
        if (invoice.pointsDiscount > 0)
          _ReceiptRow(
            label: isAr ? 'نقاط Boost' : 'POINTS',
            value: '-${AppFormatters.price(invoice.pointsDiscount, lang)}',
          ),
        _ReceiptRow(
          label: isAr ? 'الشحن' : 'SHIPPING',
          value: invoice.shipping == 0
              ? (isAr ? 'مجاني' : 'FREE')
              : AppFormatters.price(invoice.shipping, lang),
        ),
        const SizedBox(height: 6),
        const _ReceiptDashedRule(),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              isAr ? 'الإجمالي' : 'TOTAL',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
            const Spacer(),
            Text(
              AppFormatters.price(invoice.total, lang),
              style: AppTheme.tabular(
                const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            '@boost_performance11 • ${isAr ? 'شكراً لثقتك بنا' : 'THANK YOU FOR YOUR VISIT'}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 9.5,
              color: muted,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.5,
              color: Color(0xFF5A6475),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.tabular(
                TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10.5,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: const Color(0xFF141820),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptDashedRule extends StatelessWidget {
  const _ReceiptDashedRule();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 6).floor().clamp(8, 80);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(width: 3, height: 1, color: const Color(0xFFCBD5E1)),
          ),
        );
      },
    );
  }
}
