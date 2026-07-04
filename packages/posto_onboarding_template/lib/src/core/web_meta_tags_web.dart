import 'dart:html' as html;

class WebMetaTags {
  const WebMetaTags._();

  static void setTitle(String title) {
    html.document.title = title;
  }

  static void setDescription(String description) {
    final meta = html.document.querySelector('meta[name="description"]');
    if (meta != null) {
      meta.setAttribute('content', description);
    } else {
      final el =
          html.MetaElement()
            ..name = 'description'
            ..content = description;
      html.document.head?.append(el);
    }
  }

  static void setThemeColor(String color) {
    final meta = html.document.querySelector('meta[name="theme-color"]');
    if (meta != null) {
      meta.setAttribute('content', color);
    } else {
      final el =
          html.MetaElement()
            ..name = 'theme-color'
            ..content = color;
      html.document.head?.append(el);
    }
  }
}
