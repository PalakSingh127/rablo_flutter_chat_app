import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.mobileNumber,
    required super.email,
    required super.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel.fromMap(data, fallbackUid: doc.id);
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? fallbackUid}) {
    final timestamp = map['createdAt'];
    return UserModel(
      uid: (map['uid'] ?? fallbackUid ?? '') as String,
      name: (map['name'] ?? '') as String,
      mobileNumber: (map['mobileNumber'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'uid': uid,
      'name': name,
      'mobileNumber': mobileNumber,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
