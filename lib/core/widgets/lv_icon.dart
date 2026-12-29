import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Line icons copied from the approved HTML.
enum LvGlyph {
  home('M3 11l9-8 9 8M5 10v11h14V10M10 21v-6h4v6'),
  journal('M4 5h16v16H4zM4 10h16M8 3v4M16 3v4'),
  dictionary('M5 3h14v18H5zM9 8h6M9 12h6M9 16h4'),
  review('M12 3a9 9 0 100 18 9 9 0 100-18M12 9a3 3 0 100 6 3 3 0 100-6'),
  growth('M4 19l5-7 4 3 7-10M15 5h5v5'),
  plus('M12 5v14M5 12h14'),
  close('M6 6l12 12M18 6L6 18');

  const LvGlyph(this.path);
  final String path;
}

class LvIcon extends StatelessWidget {
  const LvIcon(this.glyph, {super.key, this.size = 22, required this.color});
  final LvGlyph glyph;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000" stroke-width="1.6" stroke-linecap="round" '
        'stroke-linejoin="round"><path d="${glyph.path}"/></svg>',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
}
