import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceService {
  final CollectionReference<Map<String, dynamic>> _services =
      FirebaseFirestore.instance.collection('services');

  // READ: Get all services in real time.
  Stream<List<Map<String, dynamic>>> getServices() {
    return _services.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }

  // CREATE: Add a new service.
  Future<void> addService({
    required String title,
    required String description,
    required String icon,
  }) async {
    await _services.add({
      'title': title,
      'description': description,
      'icon': icon,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE: Edit an existing service.
  Future<void> updateService(
    String serviceId, {
    required String title,
    required String description,
    required String icon,
  }) async {
    await _services.doc(serviceId).update({
      'title': title,
      'description': description,
      'icon': icon,
    });
  }

  // DELETE: Remove a service.
  Future<void> deleteService(String serviceId) async {
    await _services.doc(serviceId).delete();
  }
}