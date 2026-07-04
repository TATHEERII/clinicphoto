import 'dart:html' as html;

class WebRouterHelper {
  const WebRouterHelper._();

  static String? getQueryParam(String key) {
    final uri = Uri.parse(html.window.location.href);
    return uri.queryParameters[key];
  }

  static void setQueryParam(String key, String value) {
    final uri = Uri.parse(html.window.location.href);
    final newUri = uri.replace(
      queryParameters: {...uri.queryParameters, key: value},
    );
    html.window.history.pushState(null, '', newUri.toString());
  }

  static void removeQueryParam(String key) {
    final uri = Uri.parse(html.window.location.href);
    final params = Map<String, String>.from(uri.queryParameters)..remove(key);
    final newUri = uri.replace(queryParameters: params.isEmpty ? null : params);
    html.window.history.pushState(null, '', newUri.toString());
  }
}
