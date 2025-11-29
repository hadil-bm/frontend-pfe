import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool softWrap;
  final bool translate;
  final Map<String, String>? args; // For translations with parameters

  const AppText(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
        this.softWrap = true,
        this.translate = true,
        this.args,
      });

  @override
  Widget build(BuildContext context) {
    final displayText = translate
        ? (args != null ? text.trParams(args!) : text.tr)
        : text;


    return Text(
      displayText,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}

/// A custom Text widget for headlines that automatically translates
class AppHeadline extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final bool translate;

  const AppHeadline(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.translate = true,
      });

  @override
  Widget build(BuildContext context) {
    final displayText = translate ? text.tr : text;

    return Text(
      displayText,
      style: style ?? Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      textAlign: textAlign,
    );
  }
}

/// A custom Text widget for subtitles that automatically translates
class AppSubtitle extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? color;
  final bool translate;

  const AppSubtitle(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.color,
        this.translate = true,
      });

  @override
  Widget build(BuildContext context) {
    final displayText = translate ? text.tr : text;

    return Text(
      displayText,
      style: style ?? TextStyle(
        fontSize: 16,
        color: color ?? Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
      ),
      textAlign: textAlign,
    );
  }
}

/// A custom Text widget for captions that automatically translates
class AppCaption extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? color;
  final bool translate;

  const AppCaption(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.color,
        this.translate = true,
      });

  @override
  Widget build(BuildContext context) {
    final displayText = translate ? text.tr : text;

    return Text(
      displayText,
      style: style ?? TextStyle(
        fontSize: 12,
        color: color ?? Colors.grey,
      ),
      textAlign: textAlign,
    );
  }
}

/// Helper extension for easy translation access
extension TranslationExtension on String {
  /// Translates the string using GetX translations
  String get translated => tr;

  /// Translates with parameters
  String translatedWith(Map<String, String> args) => trParams(args);
}