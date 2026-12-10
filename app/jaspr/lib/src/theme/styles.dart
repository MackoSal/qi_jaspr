import 'package:jaspr/dom.dart';

import 'tokens.g.dart';

/// Global styles: the design tokens as CSS custom properties, plus base rules
/// for elements used everywhere. Component-specific rules live next to their
/// component as `@css` getters.
final List<StyleRule> globalStyles = [
  ...tokenStyles,
  css('*, *::before, *::after').styles(boxSizing: BoxSizing.borderBox),
  css('html, body').styles(
    padding: Spacing.zero,
    margin: Spacing.zero,
    color: Tokens.colorText,
    fontFamily: Tokens.fontBase,
    lineHeight: 1.6.em,
    backgroundColor: Tokens.colorBackground,
  ),
  css('a').styles(color: Tokens.colorPrimary),
  css('h1, h2, h3').styles(lineHeight: 1.25.em),
  css('img').styles(height: Unit.auto, maxWidth: 100.percent),
  css('.container').styles(
    maxWidth: Tokens.layoutMaxWidth,
    padding: Padding.symmetric(horizontal: Tokens.space4),
    margin: Margin.symmetric(horizontal: Unit.auto),
  ),
  css('.muted').styles(color: Tokens.colorMuted),
  css('.notice').styles(
    padding: Padding.all(Tokens.space3),
    border: Border.all(color: Tokens.colorBorder, width: 1.px),
    radius: BorderRadius.all(Radius.circular(Tokens.radiusMd)),
    backgroundColor: Tokens.colorSurface,
  ),
  css('.notice.error').styles(
    border: Border.all(color: Tokens.colorDanger, width: 1.px),
    color: Tokens.colorDanger,
  ),
  css('.notice.success').styles(
    border: Border.all(color: Tokens.colorSuccess, width: 1.px),
    color: Tokens.colorSuccess,
  ),
  css('.button, button').styles(
    display: Display.inlineBlock,
    padding: Padding.symmetric(vertical: Tokens.space2, horizontal: Tokens.space4),
    border: Border.unset,
    radius: BorderRadius.all(Radius.circular(Tokens.radiusSm)),
    cursor: Cursor.pointer,
    color: Tokens.colorPrimaryContrast,
    fontSize: 1.rem,
    textDecoration: TextDecoration.none,
    backgroundColor: Tokens.colorPrimary,
  ),
  css('button.secondary').styles(
    border: Border.all(color: Tokens.colorPrimary, width: 1.px),
    color: Tokens.colorPrimary,
    backgroundColor: Colors.transparent,
  ),
  css('button:disabled').styles(opacity: 0.6, cursor: Cursor.wait),
  css('.prose', [css('h2').styles(margin: Margin.only(top: Tokens.space5))]),
];
