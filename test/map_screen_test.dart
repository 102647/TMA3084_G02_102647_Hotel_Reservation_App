import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/map_screen.dart';

void main() {
  group('HotelLocation Tests', () {
    test('AC7 - Hotel location stores correct information', () {
      final hotel = HotelLocation(
        name: 'Green Haven Hotel',
        latitude: 1.46829,
        longitude: 110.42905,
      );

      expect(hotel.name, 'Green Haven Hotel');
      expect(hotel.latitude, 1.46829);
      expect(hotel.longitude, 110.42905);
    });
  });
}