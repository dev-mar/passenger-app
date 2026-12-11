import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../phone/passenger_operating_places.dart';

typedef OperatingPlacesLoader = Future<Object?> Function();

class PassengerOperatingPlacesClient {
  PassengerOperatingPlacesClient({OperatingPlacesLoader? load})
      : _load = load ?? _loadFromApi;

  static final PassengerOperatingPlacesClient instance =
      PassengerOperatingPlacesClient();

  static const Duration freshFor = Duration(minutes: 10);
  static const Duration retryAfterFailure = Duration(seconds: 30);

  final OperatingPlacesLoader _load;
  String? _value;
  DateTime? _freshUntil;
  DateTime? _retryAfter;

  Future<String> components({DateTime? now}) async {
    final clock = now ?? DateTime.now();
    final value = _value;
    final until = _freshUntil;
    if (value != null && until != null && clock.isBefore(until)) return value;
    final hold = _retryAfter;
    if (hold != null && clock.isBefore(hold)) {
      return kPassengerPlacesCountryComponents;
    }
    try {
      final payload = await _load();
      final next = passengerPlacesComponentsFromGeoPayload(payload);
      _value = next;
      _freshUntil = clock.add(freshFor);
      _retryAfter = null;
      return next;
    } on Object {
      _retryAfter = clock.add(retryAfterFailure);
      return kPassengerPlacesCountryComponents;
    }
  }

  void clear() {
    _value = null;
    _freshUntil = null;
    _retryAfter = null;
  }
}

Future<Object?> _loadFromApi() async {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrlAuth,
      connectTimeout: const Duration(seconds: 2),
      receiveTimeout: const Duration(seconds: 2),
      headers: const <String, String>{'Accept': 'application/json'},
    ),
  );
  final response = await dio.get<Map<String, dynamic>>('/geo/full-tree');
  return response.data?['data'];
}
