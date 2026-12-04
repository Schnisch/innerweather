import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

const _logoSvg = '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <rect width="48" height="48" rx="15" fill="#315C4C"/>
  <circle cx="29.5" cy="18.5" r="7.5" fill="#E2E9A9"/>
  <path d="M13 30.25c0-4.28 3.36-7.75 7.5-7.75.69 0 1.36.1 2 .28A9.3 9.3 0 0 1 30.7 18c4.6 0 8.3 3.54 8.3 7.9 0 .53-.05 1.04-.16 1.53A6.47 6.47 0 0 1 35.5 39h-15C16.36 39 13 35.08 13 30.25Z" fill="#F5F7EE"/>
  <path d="M20.5 31.5c2.8 2.2 7.9 2.2 10.7 0" fill="none" stroke="#9DB79B" stroke-width="2" stroke-linecap="round"/>
</svg>''';

/// Bildmarke + Schriftzug „Innerweather“.
class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        SvgPicture.string(_logoSvg, width: 44, height: 44, excludeFromSemantics: true),
        const SizedBox(width: 12),
        const Flexible(
          child: Text('Innerweather',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  TextStyle(color: Color(0xFF294B3F), fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.9)),
        ),
      ]);
}
