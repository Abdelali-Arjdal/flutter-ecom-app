import 'dart:async';
import 'package:flutter/foundation.dart';

/// Mock AuthController - Ready for Firebase integration later
/// 
/// Currently uses in-memory storage for demo purposes.
/// When Firebase is ready, replace with FirebaseAuth implementation.
class AuthController extends ChangeNotifier {
  String? _currentUserId;
  String? _currentEmail;
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentUserId => _currentUserId;
  String? get currentEmail => _currentEmail;
  bool get isLoggedIn => _currentUserId != null;

  // Mock stream for auth state changes
  Stream<String?> get authStateChanges {
    final controller = StreamController<String?>.broadcast();
    if (_currentUserId != null) {
      controller.add(_currentUserId);
    }
    return controller.stream;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setError(null);
    _setLoading(true);
    
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock validation
    if (email.trim().isEmpty || password.isEmpty) {
      _setError("Email and password required.");
      _setLoading(false);
      return;
    }
    
    if (!email.contains('@')) {
      _setError("Invalid email.");
      _setLoading(false);
      return;
    }
    
    if (password.length < 6) {
      _setError("Password too short (min 6 characters).");
      _setLoading(false);
      return;
    }
    
    // Mock successful login
    _currentUserId = 'demo_user_${DateTime.now().millisecondsSinceEpoch}';
    _currentEmail = email.trim();
    _setLoading(false);
    notifyListeners();
  }

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    _setError(null);
    _setLoading(true);
    
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock validation
    if (email.trim().isEmpty || password.isEmpty) {
      _setError("Email and password required.");
      _setLoading(false);
      return;
    }
    
    if (!email.contains('@')) {
      _setError("Invalid email.");
      _setLoading(false);
      return;
    }
    
    if (password.length < 6) {
      _setError("Password too short (min 6 characters).");
      _setLoading(false);
      return;
    }
    
    // Mock successful registration
    _currentUserId = 'demo_user_${DateTime.now().millisecondsSinceEpoch}';
    _currentEmail = email.trim();
    _setLoading(false);
    notifyListeners();
  }

  Future<void> signOut() async {
    _setError(null);
    _currentUserId = null;
    _currentEmail = null;
    notifyListeners();
  }
}
