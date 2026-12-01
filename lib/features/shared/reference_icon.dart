import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The same 24x24, 1.8px-stroke icon language used by the approved web app.
class ReferenceIcon extends StatelessWidget {
  const ReferenceIcon(
    this.name, {
    this.size = 24,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final String name;
  final double size;
  final Color? color;
  final String? semanticLabel;

  static const _paths = <String, String>{
    'video':
        '<rect x="3" y="5" width="12" height="14" rx="2"/><path d="m15 10 6-4v12l-6-4Z"/>',
    'search': '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>',
    'user':
        '<circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/>',
    'location':
        '<path d="M20 10c0 5-8 12-8 12S4 15 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/>',
    'chevron-down': '<path d="m6 9 6 6 6-6"/>',
    'chevron-right': '<path d="m9 18 6-6-6-6"/>',
    'arrow-right': '<path d="M5 12h14"/><path d="m14 7 5 5-5 5"/>',
    'arrow-left': '<path d="M19 12H5"/><path d="m10 17-5-5 5-5"/>',
    'building':
        '<path d="M3 21h18"/><path d="M5 21V9h14v12"/><path d="M3 9h18L12 3 3 9Z"/><path d="M8 13v4M12 13v4M16 13v4"/>',
    'bowl':
        '<path d="M4 11h16a8 8 0 0 1-16 0Z"/><path d="M8 7c0-2 2-2 2-4M14 7c0-2 2-2 2-4"/>',
    'camera':
        '<path d="M14.5 5 13 3h-2L9.5 5H5a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-4.5Z"/><circle cx="12" cy="12" r="4"/>',
    'community':
        '<circle cx="12" cy="8" r="3"/><circle cx="5" cy="10" r="2"/><circle cx="19" cy="10" r="2"/><path d="M7 20v-2a5 5 0 0 1 10 0v2M2 20v-1a4 4 0 0 1 4-4M22 20v-1a4 4 0 0 0-4-4"/>',
    'compass':
        '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5 5-2Z"/>',
    'map':
        '<path d="m3 6 6-3 6 3 6-3v15l-6 3-6-3-6 3V6Z"/><path d="M9 3v15M15 6v15"/>',
    'plus': '<path d="M12 5v14M5 12h14"/>',
    'archive':
        '<path d="M4 7h16v14H4z"/><path d="M3 3h18v4H3z"/><path d="M9 11h6"/>',
    'audio-wave': '<path d="M4 10v4M8 7v10M12 4v16M16 8v8M20 10v4"/>',
    'bookmark': '<path d="M6 4h12v17l-6-4-6 4V4Z"/>',
    'book-open':
        '<path d="M3 5.5A4.5 4.5 0 0 1 7.5 4H11v16H7.5A4.5 4.5 0 0 0 3 21.5v-16Z"/><path d="M21 5.5A4.5 4.5 0 0 0 16.5 4H13v16h3.5a4.5 4.5 0 0 1 4.5 1.5v-16Z"/>',
    'home': '<path d="m3 11 9-8 9 8"/><path d="M5 10v11h14V10M9 21v-7h6v7"/>',
    'target':
        '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 2V0M12 24v-2M2 12H0M24 12h-2"/>',
    'check': '<path d="m5 12 4 4L19 6"/>',
    'copy':
        '<rect x="8" y="8" width="11" height="11" rx="2"/><path d="M16 8V5a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h3"/>',
    'edit':
        '<path d="M4 20h4L19 9l-4-4L4 16v4Z"/><path d="m13.5 6.5 4 4"/><path d="M11 20h9"/>',
    'gps':
        '<circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="2"/><path d="M12 2V0M12 24v-2M2 12H0M24 12h-2"/>',
    'microphone':
        '<rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4M8 22h8"/>',
    'photo-add':
        '<rect x="3" y="5" width="16" height="14" rx="2"/><circle cx="11" cy="12" r="3"/><path d="M8 5 9.5 3h3L14 5M20 8h4M22 6v4"/>',
    'play': '<path d="m8 5 11 7-11 7V5Z"/>',
    'route': '<path d="m12 3 6 18-6-4-6 4 6-18Z"/><path d="M12 17V9"/>',
    'save':
        '<path d="M6 3h12l3 3v15H3V3h3Z"/><path d="M7 3v6h9V3M8 21v-7h8v7"/>',
    'shield':
        '<path d="M12 2 4 5v6c0 5 3.5 9 8 11 4.5-2 8-6 8-11V5l-8-3Z"/><path d="m9 12 2 2 4-5"/>',
    'x': '<path d="m6 6 12 12M18 6 6 18"/>',
    'menu': '<path d="M4 6h16M4 12h16M4 18h16"/>',
    'dashboard':
        '<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/>',
    'gallery':
        '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8" cy="8" r="2"/><path d="m3 17 5-5 4 4 4-6 5 7"/>',
    'lock':
        '<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>',
    'history': '<path d="M3 11a9 9 0 1 1 3 7M3 4v7h7M12 7v5l3 2"/>',
    'eye':
        '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
    'eye-off':
        '<path d="m3 3 18 18M10.6 5.1 12 5c6.5 0 10 7 10 7a18 18 0 0 1-3 4M6.3 6.3A20 20 0 0 0 2 12s3.5 7 10 7a11 11 0 0 0 5-1.2M10 10a3 3 0 0 0 4 4"/>',
  };

  @override
  Widget build(BuildContext context) {
    final markup = _paths[name] ?? _paths['compass']!;
    final effectiveColor = color ?? IconTheme.of(context).color ?? Colors.black;
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">$markup</svg>',
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}
