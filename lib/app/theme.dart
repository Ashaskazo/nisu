import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact design tokens extracted from store.css, editorial.css, and website.html.
@immutable
class ByHanshiColors extends ThemeExtension<ByHanshiColors> {
  const ByHanshiColors({
    required this.paper,
    required this.cream,
    required this.ink,
    required this.muted,
    required this.olive,
    required this.oliveHover,
    required this.buttonAddHover,
    required this.gold,
    required this.line,
    required this.imageBg,
    required this.cardGlass,
    required this.footerStart,
    required this.footerEnd,
    required this.footerAccent,
    required this.footerHeading,
    required this.footerCopy,
    required this.footerBorder,
    required this.whatsapp,
    required this.whatsappHover,
    required this.statusPendingBg,
    required this.statusPendingFg,
    required this.statusCompleteBg,
    required this.statusCompleteFg,
    required this.statusCancelledBg,
    required this.statusCancelledFg,
    required this.statusTransitBg,
    required this.statusTransitFg,
  });

  final Color paper;
  final Color cream;
  final Color ink;
  final Color muted;
  final Color olive;
  final Color oliveHover;
  final Color buttonAddHover;
  final Color gold;
  final Color line;
  final Color imageBg;
  final Color cardGlass;
  final Color footerStart;
  final Color footerEnd;
  final Color footerAccent;
  final Color footerHeading;
  final Color footerCopy;
  final Color footerBorder;
  final Color whatsapp;
  final Color whatsappHover;
  final Color statusPendingBg;
  final Color statusPendingFg;
  final Color statusCompleteBg;
  final Color statusCompleteFg;
  final Color statusCancelledBg;
  final Color statusCancelledFg;
  final Color statusTransitBg;
  final Color statusTransitFg;

  static const ByHanshiColors light = ByHanshiColors(
    paper: Color(0xFFFFF0F5),
    cream: Color(0xFFF6E4EC),
    ink: Color(0xFF3C2636),
    muted: Color(0xFF765E6C),
    olive: Color(0xFF743B59),
    oliveHover: Color(0xFF592641),
    buttonAddHover: Color(0xFF60304C),
    gold: Color(0xFF9D5876),
    line: Color(0xFFE6CED8),
    imageBg: Color(0xFFF2DFE8),
    cardGlass: Color(0xCCFFFAFC),
    footerStart: Color(0xFFF8F0F7),
    footerEnd: Color(0xFFF7EAF2),
    footerAccent: Color(0xFF752B73),
    footerHeading: Color(0xFF2C1428),
    footerCopy: Color(0xFF6F666E),
    footerBorder: Color(0xFFDFD2DD),
    whatsapp: Color(0xFF128C7E),
    whatsappHover: Color(0xFF075E54),
    statusPendingBg: Color(0xFFF6EAD7),
    statusPendingFg: Color(0xFF775328),
    statusCompleteBg: Color(0xFFE4EEE6),
    statusCompleteFg: Color(0xFF346244),
    statusCancelledBg: Color(0xFFF6E3E6),
    statusCancelledFg: Color(0xFF963C4E),
    statusTransitBg: Color(0xFFEEE4F0),
    statusTransitFg: Color(0xFF71466E),
  );

  @override
  ByHanshiColors copyWith({
    Color? paper,
    Color? cream,
    Color? ink,
    Color? muted,
    Color? olive,
    Color? oliveHover,
    Color? buttonAddHover,
    Color? gold,
    Color? line,
    Color? imageBg,
    Color? cardGlass,
    Color? footerStart,
    Color? footerEnd,
    Color? footerAccent,
    Color? footerHeading,
    Color? footerCopy,
    Color? footerBorder,
    Color? whatsapp,
    Color? whatsappHover,
    Color? statusPendingBg,
    Color? statusPendingFg,
    Color? statusCompleteBg,
    Color? statusCompleteFg,
    Color? statusCancelledBg,
    Color? statusCancelledFg,
    Color? statusTransitBg,
    Color? statusTransitFg,
  }) {
    return ByHanshiColors(
      paper: paper ?? this.paper,
      cream: cream ?? this.cream,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      olive: olive ?? this.olive,
      oliveHover: oliveHover ?? this.oliveHover,
      buttonAddHover: buttonAddHover ?? this.buttonAddHover,
      gold: gold ?? this.gold,
      line: line ?? this.line,
      imageBg: imageBg ?? this.imageBg,
      cardGlass: cardGlass ?? this.cardGlass,
      footerStart: footerStart ?? this.footerStart,
      footerEnd: footerEnd ?? this.footerEnd,
      footerAccent: footerAccent ?? this.footerAccent,
      footerHeading: footerHeading ?? this.footerHeading,
      footerCopy: footerCopy ?? this.footerCopy,
      footerBorder: footerBorder ?? this.footerBorder,
      whatsapp: whatsapp ?? this.whatsapp,
      whatsappHover: whatsappHover ?? this.whatsappHover,
      statusPendingBg: statusPendingBg ?? this.statusPendingBg,
      statusPendingFg: statusPendingFg ?? this.statusPendingFg,
      statusCompleteBg: statusCompleteBg ?? this.statusCompleteBg,
      statusCompleteFg: statusCompleteFg ?? this.statusCompleteFg,
      statusCancelledBg: statusCancelledBg ?? this.statusCancelledBg,
      statusCancelledFg: statusCancelledFg ?? this.statusCancelledFg,
      statusTransitBg: statusTransitBg ?? this.statusTransitBg,
      statusTransitFg: statusTransitFg ?? this.statusTransitFg,
    );
  }

  @override
  ByHanshiColors lerp(ThemeExtension<ByHanshiColors>? other, double t) {
    if (other is! ByHanshiColors) return this;
    return ByHanshiColors(
      paper: Color.lerp(paper, other.paper, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      olive: Color.lerp(olive, other.olive, t)!,
      oliveHover: Color.lerp(oliveHover, other.oliveHover, t)!,
      buttonAddHover: Color.lerp(buttonAddHover, other.buttonAddHover, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      line: Color.lerp(line, other.line, t)!,
      imageBg: Color.lerp(imageBg, other.imageBg, t)!,
      cardGlass: Color.lerp(cardGlass, other.cardGlass, t)!,
      footerStart: Color.lerp(footerStart, other.footerStart, t)!,
      footerEnd: Color.lerp(footerEnd, other.footerEnd, t)!,
      footerAccent: Color.lerp(footerAccent, other.footerAccent, t)!,
      footerHeading: Color.lerp(footerHeading, other.footerHeading, t)!,
      footerCopy: Color.lerp(footerCopy, other.footerCopy, t)!,
      footerBorder: Color.lerp(footerBorder, other.footerBorder, t)!,
      whatsapp: Color.lerp(whatsapp, other.whatsapp, t)!,
      whatsappHover: Color.lerp(whatsappHover, other.whatsappHover, t)!,
      statusPendingBg: Color.lerp(statusPendingBg, other.statusPendingBg, t)!,
      statusPendingFg: Color.lerp(statusPendingFg, other.statusPendingFg, t)!,
      statusCompleteBg: Color.lerp(statusCompleteBg, other.statusCompleteBg, t)!,
      statusCompleteFg: Color.lerp(statusCompleteFg, other.statusCompleteFg, t)!,
      statusCancelledBg:
          Color.lerp(statusCancelledBg, other.statusCancelledBg, t)!,
      statusCancelledFg:
          Color.lerp(statusCancelledFg, other.statusCancelledFg, t)!,
      statusTransitBg: Color.lerp(statusTransitBg, other.statusTransitBg, t)!,
      statusTransitFg: Color.lerp(statusTransitFg, other.statusTransitFg, t)!,
    );
  }
}

extension ByHanshiThemeAccess on BuildContext {
  ByHanshiColors get colors =>
      Theme.of(this).extension<ByHanshiColors>() ?? ByHanshiColors.light;
}

/// Editorial serif + DM Sans typography helpers matching CSS rules.
abstract final class ByHanshiTypography {
  static TextStyle serif({
    double size = 32,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    double height = 1.16,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      height: height,
      letterSpacing: letterSpacing ?? size * -0.035,
      color: color ?? ByHanshiColors.light.ink,
    );
  }

  static TextStyle sans({
    double size = 16,
    FontWeight weight = FontWeight.w400,
    double height = 1.6,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? ByHanshiColors.light.ink,
    );
  }

  static TextStyle eyebrow({Color? color, double size = 12}) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: size * 0.12,
      height: 1.6,
      color: color ?? ByHanshiColors.light.muted,
    );
  }
}

ThemeData buildByHanshiTheme() {
  const c = ByHanshiColors.light;
  final baseText = GoogleFonts.dmSansTextTheme().apply(
    bodyColor: c.ink,
    displayColor: c.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: c.paper,
    colorScheme: ColorScheme.light(
      primary: c.olive,
      onPrimary: Colors.white,
      secondary: c.gold,
      onSecondary: Colors.white,
      surface: c.paper,
      onSurface: c.ink,
      outline: c.line,
    ),
    textTheme: baseText,
    dividerColor: c.line,
    extensions: const [c],
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.gold, width: 1.5),
      ),
      hintStyle: ByHanshiTypography.sans(
        size: 15,
        color: const Color(0xFF856E7A),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.olive,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: ByHanshiTypography.sans(
          size: 15,
          weight: FontWeight.w600,
        ),
      ),
    ),
  );
}
