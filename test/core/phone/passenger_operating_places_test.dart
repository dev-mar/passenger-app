import 'package:flutter_test/flutter_test.dart';
import 'package:texi_passenger_app/core/network/passenger_operating_places_client.dart';
import 'package:texi_passenger_app/core/phone/passenger_operating_places.dart';

void main() {
  test('sin países extra el buscador sigue en country:bo', () {
    expect(passengerPlacesComponents(const []), 'country:bo');
    expect(passengerPlacesComponents(const ['bo', 'BO', '']), 'country:bo');
  });

  test('un país operativo se suma y Bolivia queda primero', () {
    expect(
      passengerPlacesComponents(const ['co', 'bo', 'bolivia', '1']),
      'country:bo|co',
    );
  });

  test('un API sin bandera operativa no abre otros países', () {
    expect(
      passengerPlacesComponentsFromGeoPayload([
        {'name': 'Colombia', 'places_country': 'co'},
        {'name': 'Bolivia', 'places_country': 'bo'},
      ]),
      'country:bo',
    );
  });

  test('solo entra el places_country de un país operativo', () {
    expect(
      passengerPlacesComponentsFromGeoPayload([
        {'operating': false, 'places_country': 'us'},
        {'operating': true, 'places_country': 'bo'},
        {'operating': true, 'places_country': 'co'},
      ]),
      'country:bo|co',
    );
  });

  test('si la ficha no responde, la búsqueda sigue en Bolivia', () async {
    final client = PassengerOperatingPlacesClient(
      load: () async => throw StateError('red'),
    );
    final now = DateTime.utc(2026, 12, 10, 12);
    expect(await client.components(now: now), 'country:bo');
    expect(
      await client.components(now: now.add(const Duration(seconds: 10))),
      'country:bo',
    );
  });

  test('una ficha válida se reutiliza sin volver a pedirla', () async {
    var calls = 0;
    final client = PassengerOperatingPlacesClient(
      load: () async {
        calls += 1;
        return [
          {'operating': true, 'places_country': 'bo'},
        ];
      },
    );
    final now = DateTime.utc(2026, 12, 10, 12);
    expect(await client.components(now: now), 'country:bo');
    expect(await client.components(now: now.add(const Duration(minutes: 5))), 'country:bo');
    expect(calls, 1);
  });
}
