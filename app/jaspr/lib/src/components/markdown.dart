import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:markdown/markdown.dart' as md;

/// Renders Markdown from the CMS as HTML, on the server.
///
/// Raw HTML in the source is never passed through (it is shown as text), and
/// links or images with a scheme other than http, https, or mailto lose their
/// URL, so content cannot inject scripts into the page.
class Markdown extends StatelessComponent {
  const Markdown(this.source, {this.classes, super.key});

  final String source;
  final String? classes;

  @override
  Component build(BuildContext context) =>
      div(classes: ['prose', ?classes].join(' '), [RawText(markdownToSafeHtml(source))]);
}

/// Markdown to HTML without raw HTML and without unsafe URLs.
String markdownToSafeHtml(String source) {
  final document = md.Document(
    withDefaultBlockSyntaxes: false,
    blockSyntaxes: const [
      md.EmptyBlockSyntax(),
      md.SetextHeaderSyntax(),
      md.HeaderSyntax(),
      md.FencedCodeBlockSyntax(),
      md.CodeBlockSyntax(),
      md.BlockquoteSyntax(),
      md.HorizontalRuleSyntax(),
      md.UnorderedListSyntax(),
      md.OrderedListSyntax(),
      md.TableSyntax(),
      md.LinkReferenceDefinitionSyntax(),
      md.ParagraphSyntax(),
    ],
    extensionSet: md.ExtensionSet.none,
    inlineSyntaxes: [md.StrikethroughSyntax()],
  );
  final nodes = document.parseLines(source.replaceAll('\r\n', '\n').split('\n'));
  _dropUnsafeUrls(nodes);
  return md.renderToHtml(nodes);
}

final _safeUrl = RegExp(r'^(https?:|mailto:|/(?!/)|#)', caseSensitive: false);

void _dropUnsafeUrls(List<md.Node> nodes) {
  for (final node in nodes) {
    if (node is! md.Element) continue;
    for (final attribute in const ['href', 'src']) {
      final url = node.attributes[attribute];
      if (url != null && !_safeUrl.hasMatch(url.trim())) node.attributes.remove(attribute);
    }
    final children = node.children;
    if (children != null) _dropUnsafeUrls(children);
  }
}
