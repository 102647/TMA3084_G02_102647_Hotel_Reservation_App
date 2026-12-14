import 'package:cloud_firestore/cloud_firestore.dart';

class RoomService {
  final CollectionReference<Map<String, dynamic>> _rooms =
      FirebaseFirestore.instance.collection('rooms');

  // Read all rooms
  Stream<List<Map<String, dynamic>>> getRooms() {
    return _rooms.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }

  // Add a room
  Future<void> addRoom({
    required String name,
    required String description,
    required int price,
    required bool available,
  }) async {
    await _rooms.add({
      'name': name,
      'description': description,
      'price': price,
      'available': available,
    });
  }

  // Update a room
  Future<void> updateRoom(
    String roomId,
    Map<String, dynamic> data,
  ) async {
    await _rooms.doc(roomId).update(data);
  }

  // Delete a room
  Future<void> deleteRoom(String roomId) async {
    await _rooms.doc(roomId).delete();
  }
}
