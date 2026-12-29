import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/theme.dart';

/// Paper, two soft colour washes and the two botanical watermark layers.
class BotanicalBackground extends StatelessWidget {
  const BotanicalBackground({super.key, required this.child});
  final Widget child;

  Widget _wash(Alignment at, Color color) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: at,
            radius: .7,
            colors: [color, color.withAlpha(0)],
          ),
        ),
      );

  Widget _layer(String asset, double opacity) => Opacity(
        opacity: opacity,
        child: LayoutBuilder(builder: (context, box) {
          final tile = box.maxWidth * 720 / 390;
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemExtent: tile,
            itemCount: (box.maxHeight / tile).ceil(),
            itemBuilder: (_, __) => SvgPicture.asset(asset, fit: BoxFit.fill),
          );
        }),
      );

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: LvColors.paper,
        child: Stack(fit: StackFit.expand, children: [
          _wash(Alignment.topRight, const Color(0x6EEBDDE2)),
          _wash(Alignment.bottomLeft, const Color(0x24A9BCA3)),
          ExcludeSemantics(child: _layer('assets/watermark/layer1.svg', .34)),
          ExcludeSemantics(child: _layer('assets/watermark/layer2.svg', .18)),
          child,
        ]),
      );
}
