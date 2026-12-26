String? getYoutubeVideoId(String url) {
  try {
    final uri = Uri.parse(url);
    if (uri.queryParameters.containsKey('v')) return uri.queryParameters['v'];
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (uri.pathSegments.contains('live')) {
      final index = uri.pathSegments.indexOf('live');
      if (uri.pathSegments.length > index + 1) {
        return uri.pathSegments[index + 1];
      }
    }
    if (uri.pathSegments.contains('embed')) {
      final index = uri.pathSegments.indexOf('embed');
      if (uri.pathSegments.length > index + 1) {
        return uri.pathSegments[index + 1];
      }
    }
    return null;
  } catch (e) {
    return null;
  }
}