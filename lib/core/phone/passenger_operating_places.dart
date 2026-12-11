const String kPassengerPlacesCountryComponents = 'country:bo';

final _placesCountryCode = RegExp(r'^[a-z]{2}$');

String passengerPlacesComponents(Iterable<String?> codes) {
  final selected = <String>['bo'];
  for (final raw in codes) {
    final code = raw?.trim().toLowerCase() ?? '';
    if (!_placesCountryCode.hasMatch(code)) continue;
    if (!selected.contains(code)) selected.add(code);
  }
  return 'country:${selected.join('|')}';
}

String passengerPlacesComponentsFromGeoPayload(Object? data) {
  if (data is! List) return kPassengerPlacesCountryComponents;
  final codes = <String>[];
  var sawOperating = false;
  for (final item in data) {
    if (item is! Map) continue;
    final operating = item['operating'];
    if (operating is bool) sawOperating = true;
    if (operating != true) continue;
    final places = item['places_country']?.toString();
    if (places != null && places.isNotEmpty) codes.add(places);
  }
  if (!sawOperating) return kPassengerPlacesCountryComponents;
  return passengerPlacesComponents(codes);
}
