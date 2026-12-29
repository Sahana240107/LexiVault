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
  close('M6 6l12 12M18 6L6 18'),
  keyboard('M3 6h18v12H3zM7 10h.01M12 10h.01M17 10h.01M8 14h8'),
  mic('M9 4a3 3 0 016 0v7a3 3 0 01-6 0zM5 11a7 7 0 0014 0M12 18v3'),
  arrow('M6 18L18 6M9 6h9v9'),
  speaker('M4 9h4l5-4v14l-5-4H4zM17 9q3 3 0 6'),
  flower('M12 9C8 1 2 7 9 11C1 13 6 21 11 15C13 23 21 18 15 13C23 11 18 3 13 9Z'),
  leaf('M4 20C5 9 11 4 21 3C21 13 15 20 4 20ZM4 20L15 9'),
  search('M11 4a7 7 0 100 14 7 7 0 100-14M16 16l5 5'),
  book('M3 5q5-2 9 2 4-4 9-2v14q-5-2-9 2-4-4-9-2zM12 7v14'),
  heart('M12 20C-4 10 6-1 12 7c6-8 16 3 0 13z'),
  quote('M4 17v-5q0-5 6-6v3q-3 1-3 3h3v5zM14 17v-5q0-5 6-6v3q-3 1-3 3h3v5z'),
  pencil('M4 20l1-5L16 4l4 4L9 19zM14 6l4 4'),
  sparkle('M12 3q1 8 9 9-8 1-9 9-1-8-9-9 8-1 9-9z');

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
