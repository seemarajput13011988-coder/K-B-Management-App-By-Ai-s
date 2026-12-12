import 'package:firebase_auth/firebase_auth.dart';

import '../../core/api_client.dart';

class KbUserProfile {
  const KbUserProfile({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.role,
    required this.active,
    this.isSuperAdmin = false,
    this.canManageAdmins = false,
  });

  final String id;
  final String userId;
  final String displayName;
  final String role;
  final bool active;
  final bool isSuperAdmin;
  final bool canManageAdmins;

  factory KbUserProfile.fromJson(Map<String, dynamic> json) {
    final raw = json['user'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException('K&B account profile was not returned by the server.');
    }
    return KbUserProfile(
      id: '${raw['id'] ?? ''}',
      userId: '${raw['userId'] ?? ''}',
      displayName: '${raw['displayName'] ?? ''}',
      role: '${raw['role'] ?? ''}',
      active: raw['active'] == true,
      isSuperAdmin: raw['isSuperAdmin'] == true,
      canManageAdmins: raw['canManageAdmins'] == true,
    );
  }
}

class KbAuthService {
  KbAuthService({FirebaseAuth? auth, required KbApiClient api})
      : _auth = auth ?? FirebaseAuth.instance,
        _api = api;

  final FirebaseAuth _auth;
  final KbApiClient _api;

  Future<KbUserProfile> signIn({
    required String userId,
    required String password,
    required String role,
  }) async {
    final input = userId.trim();
    final email = role == 'admin'
        ? input
        : '${input.toLowerCase()}@accounts.kandbnetservice.in';
    if (email.isEmpty || password.isEmpty) {
      throw const ApiException('Enter your user ID and password.');
    }

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final profile = KbUserProfile.fromJson(await _api.get('/api/auth/me'));
      if (!profile.active) {
        await _auth.signOut();
        throw const ApiException('This K&B account is inactive. Contact an administrator.');
      }
      if (profile.role != role) {
        await _auth.signOut();
        throw const ApiException('The selected account type does not match this K&B account.');
      }
      return profile;
    } on FirebaseAuthException catch (error) {
      throw ApiException(_friendlyAuthError(error));
    } catch (_) {
      if (_auth.currentUser != null) await _auth.signOut();
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _friendlyAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
        return 'The user ID or password is incorrect.';
      case 'user-not-found':
        return 'This account has not been provisioned in K&B Firebase Authentication yet.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in the K&B Firebase project.';
      case 'network-request-failed':
        return 'Could not reach Firebase. Check the internet connection and try again.';
      case 'too-many-requests':
        return 'Too many sign-in attempts. Please wait and try again later.';
      default:
        return error.message ?? 'Firebase sign-in failed.';
    }
  }
}
