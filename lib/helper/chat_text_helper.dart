/// Chat text for display: converts stored HTML (<p>, <br>, &nbsp; ...) to plain text with newlines.
String chatPlainText(String? text) {
  if (text == null || text.isEmpty) return '';
  var t = text
      .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</\s*(p|div|li|h[1-6])\s*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  return t.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
