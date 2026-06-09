import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user_entity.dart';
import '../datasource/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRemoteDatasourceImpl implements AuthRemoteDataSource {
  AuthRemoteDatasourceImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  }) : _firebaseAuth = firebaseAuth,
       _firestore = firestore;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  @override
  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  @override
  User? getCurrentFirebaseUser() => _firebaseAuth.currentUser;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;
    return _readUser(firebaseUser.uid);
  }

  @override
  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AuthException('Unable to sign in. Please try again.');
    }
    return _readUser(user.uid);
  }

  @override
  Future<UserEntity> signUp({
    required String name,
    required String mobileNumber,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AuthException('Unable to create account. Please try again.');
    }

    await user.updateDisplayName(name);

    final model = UserModel(
      uid: user.uid,
      name: name,
      mobileNumber: mobileNumber,
      email: email,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .set(model.toCreateMap());

    return model;
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  Future<UserEntity> _readUser(String uid) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();

    if (!doc.exists) {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) {
        throw const AuthException('User session expired.');
      }
      return UserModel(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        mobileNumber: '',
        email: firebaseUser.email ?? '',
        createdAt: DateTime.now(),
      );
    }

    return UserModel.fromFirestore(doc);
  }
}
