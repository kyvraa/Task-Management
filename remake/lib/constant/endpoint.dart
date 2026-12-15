/// Destinations in the main navigation shell.
enum Endpoint {
  home,
  profile,
  analytics,
  calendar
}

/// Returns the route path for a navigation destination.
String pathEndpoint({required Endpoint endpoints}) {
  String path = '';
  switch (endpoints) {
    case Endpoint.home:
      path = '/homepage';
      break;

    case Endpoint.profile:
      path = '/profile';
      break;

    case Endpoint.analytics:
      path = '/analytics';
      break;

    case Endpoint.calendar:
      path = '/calendar';
      break;
  }
  return path;
}
