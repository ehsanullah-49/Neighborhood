import 'package:firebase_database/firebase_database.dart';
import 'location_service.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final LocationModel? location;
  final String? profileImage;
  final bool isAdmin;
  final bool isDeleted;
  final bool isBanned;
  final String? banReason;
  final int? deletedAt;
  final String? deletedBy;
  final String? phoneNumber;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.location,
    this.profileImage,
    this.isAdmin = false,
    this.isDeleted = false,
    this.isBanned = false,
    this.banReason,
    this.deletedAt,
    this.deletedBy,
    this.phoneNumber,
  });

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
      isAdmin: map['isAdmin'] ?? false,
      isDeleted: map['isDeleted'] ?? false,
      isBanned: map['isBanned'] ?? false,
      banReason: map['banReason'],
      deletedAt: map['deletedAt'],
      deletedBy: map['deletedBy'],
      phoneNumber: map['phoneNumber'],
      location: map['location'] != null
          ? LocationModel.fromJson(Map<String, dynamic>.from(map['location']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'isAdmin': isAdmin,
      'isDeleted': isDeleted,
      'isBanned': isBanned,
      'banReason': banReason,
      'deletedAt': deletedAt,
      'deletedBy': deletedBy,
      'phoneNumber': phoneNumber,
      'location': location?.toJson(),
      'updatedAt': ServerValue.timestamp,
    };
  }
}

class UserService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  /// Create user profile in Realtime Database
  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    required LocationModel location,
  }) async {
    final user = UserModel(
      uid: uid,
      name: name,
      email: email,
      location: location,
    );

    await _db.child('users/$uid').set(user.toJson());
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    LocationModel? location,
  }) async {
    final Map<String, dynamic> updates = {};

    if (name != null) updates['name'] = name;
    if (location != null) updates['location'] = location.toJson();
    updates['updatedAt'] = ServerValue.timestamp;

    await _db.child('users/$uid').update(updates);
  }

  /// Stream of user data
  Stream<UserModel?> getUserStream(String uid) {
    return _db.child('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;
      try {
        final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        return UserModel.fromMap(data);
      } catch (e) {
        // Handle parsing error
        return null;
      }
    });
  }

  /// Get user by ID (one-time fetch)
  Future<UserModel?> getUserById(String uid) async {
    final snapshot = await _db.child('users/$uid').get();
    if (!snapshot.exists) return null;

    try {
      final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
      return UserModel.fromMap(data);
    } catch (e) {
      return null;
    }
  }
}
