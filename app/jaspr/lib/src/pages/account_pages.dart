import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../api/models.dart';
import '../http/responses.dart';
import '../i18n/format.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../i18n/strings.dart';
import '../layout/shell.dart';
import '../theme/tokens.g.dart';
import 'page_base.dart';

/// The login form. It posts straight to the gateway, so the password never
/// passes through this server; the gateway sets the session cookie.
class LoginPage extends StatelessComponent {
  const LoginPage({required this.locale, this.next, this.error, super.key});

  final AppLocale locale;
  final String? next;
  final String? error;

  @override
  Component build(BuildContext context) {
    context.cacheNothing();
    final strings = Strings.of(locale);
    final message = switch (error) {
      'invalid' => strings.loginInvalid,
      'unavailable' => strings.loginUnavailable,
      _ => null,
    };
    return Shell(
      locale: locale,
      title: strings.loginTitle,
      alternates: Shell.samePath((l) => SitePaths.login(l)),
      indexable: false,
      child: section(classes: 'login', [
        h1(id: 'page-title', [.text(strings.loginTitle)]),
        if (message != null)
          p(id: 'login-error', classes: 'notice error', attributes: {'role': 'alert'}, [.text(message)]),
        form(id: 'login-form', action: '/api/auth/login', method: FormMethod.post, [
          input(type: InputType.hidden, name: 'lang', value: locale.name),
          if (next != null) input(type: InputType.hidden, name: 'next', value: next),
          label(htmlFor: 'email', [.text(strings.email)]),
          input(
            id: 'email',
            type: InputType.email,
            name: 'email',
            attributes: {'autocomplete': 'username', 'required': ''},
          ),
          label(htmlFor: 'password', [.text(strings.password)]),
          input(
            id: 'password',
            type: InputType.password,
            name: 'password',
            attributes: {'autocomplete': 'current-password', 'required': ''},
          ),
          button(id: 'login-submit', type: ButtonType.submit, [.text(strings.signIn)]),
        ]),
        p(classes: 'muted', [.text(strings.demoAccountHint)]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.login', [
      css('&').styles(maxWidth: 26.rem),
      css('form').styles(display: Display.grid, gap: Gap.all(Tokens.space2)),
      css('input').styles(
        padding: Padding.all(Tokens.space2),
        border: Border.all(color: Tokens.colorBorder, width: 1.px),
        radius: BorderRadius.all(Radius.circular(Tokens.radiusSm)),
        fontSize: 1.rem,
      ),
    ]),
  ];
}

class AccountPage extends GatewayPage {
  const AccountPage({required super.locale, super.key});

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    context.cacheNothing();
    final user = await gateway.me(); // 401 -> redirect to the login page
    final orders = await gateway.orders();
    final hasCourse = orders.any(
      (o) => o.status == OrderStatus.paid && o.items.any((item) => item.kind == ProductKind.course),
    );
    return Shell(
      locale: locale,
      title: strings.accountTitle,
      alternates: Shell.samePath(SitePaths.account),
      indexable: false,
      child: section(classes: 'account', [
        h1(id: 'page-title', [.text(strings.accountTitle)]),
        p(id: 'greeting', [.text(strings.hello(user.name))]),
        if (hasCourse) p(id: 'course-access', classes: 'notice success', [.text(strings.courseAccess)]),
        h2([.text(strings.ordersTitle)]),
        if (orders.isEmpty)
          p(id: 'no-orders', classes: 'muted', [.text(strings.noOrders)])
        else
          ul(id: 'orders', [
            for (final o in orders)
              li([
                a(href: SitePaths.checkoutReturn(locale, o.id), [.text(strings.orderNumber(o.id))]),
                .text(' · ${formatDate(o.createdAt, locale)} · ${formatMoney(o.total, locale)} · '),
                span(classes: 'order-status', [.text(strings.orderStatus(o.status))]),
              ]),
          ]),
        form(id: 'logout-form', action: '/api/auth/logout', method: FormMethod.post, [
          input(type: InputType.hidden, name: 'lang', value: locale.name),
          button(id: 'logout', classes: 'secondary', type: ButtonType.submit, [.text(strings.signOut)]),
        ]),
      ]),
    );
  }
}
