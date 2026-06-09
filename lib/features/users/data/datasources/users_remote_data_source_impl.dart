import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import 'users_remote_data_source.dart';

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  const UsersRemoteDataSourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Stream<List<UserEntity>> watchUsersExcept(String currentUserId) {
    return firestore
        .collection(FirestoreCollections.users)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(UserModel.fromFirestore)
              .where((user) => user.uid != currentUserId)
              .toList(),
        );
  }

  @override
  Stream<Map<String, int>> watchUnreadCounts(String currentUserId) {
    return firestore
        .collectionGroup(FirestoreCollections.messages)
        .where('receiverId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          final unreadCounts = <String, int>{};
          for (final doc in snapshot.docs) {
            final data = doc.data();
            final readBy = List<String>.from(data['readBy'] ?? const []);
            if (readBy.contains(currentUserId)) continue;

            final senderId = (data['senderId'] ?? '') as String;
            if (senderId.isEmpty) continue;
            unreadCounts[senderId] = (unreadCounts[senderId] ?? 0) + 1;
          }
          return unreadCounts;
        });
  }
}
