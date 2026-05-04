import '../models/user_model.dart';

/// Mock FirestoreService - Ready for Firestore integration later
/// 
/// Currently uses in-memory storage for demo purposes.
/// When Firebase is ready, replace with Firestore implementation.
class FirestoreService {
  // In-memory storage for users
  static final Map<String, UserModel> _users = {};

  /// Get user by ID
  Future<UserModel?> getUser(String userId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Return user if exists, otherwise create a default one
    if (_users.containsKey(userId)) {
      return _users[userId];
    }
    
    // Return null if user doesn't exist
    return null;
  }

  /// Add or update user
  Future<void> addUser(UserModel user) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    _users[user.id] = user;
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    await addUser(user);
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    _users.remove(userId);
  }
}


