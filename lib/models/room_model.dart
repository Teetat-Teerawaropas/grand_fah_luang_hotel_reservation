import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String type;
  final int capacity;
  final double price;
  final String status;
  final String? imageUrl;
  final String description;

  Room({
    required this.id,
    required this.type,
    required this.capacity,
    required this.price,
    required this.status,
    this.imageUrl,
    required this.description,
  });

  // Create Room from Firestore document
  factory Room.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Room(
      id: doc.id,
      type: data['type'] ?? '',
      capacity: data['capacity'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
      status: data['status'] ?? 'available',
      imageUrl: data['imageUrl'],
      description: data['description'] ?? '',
    );
  }

  // Convert Room to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'capacity': capacity,
      'price': price,
      'status': status,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
