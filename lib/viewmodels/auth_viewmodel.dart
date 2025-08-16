import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../views/auth/otp_verification_page.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool isLoading = false;

  User? get currentUser => _auth.currentUser;


  Future<User?> loginWithEmail(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await setLoginStatus(true);
      await saveCurrentUID(result.user?.uid);
      return result.user;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  Future<User?> registerWithEmail(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await setLoginStatus(true);
      await saveCurrentUID(result.user?.uid);
      return result.user;
    } catch (e) {
      debugPrint('Register error: $e');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint("Reset error: $e");
    }
  }


  Future<void> sendOTP(String phoneNumber, BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();

      String formattedNumber = phoneNumber.trim();
      if (!formattedNumber.startsWith('+')) {
        formattedNumber = '+91$formattedNumber';
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          UserCredential result = await _auth.signInWithCredential(credential);
          await setLoginStatus(true);
          await saveCurrentUID(result.user?.uid);
          notifyListeners();
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint("OTP Send Failed: $e");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message ?? "Verification failed")),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint("OTP sent. Verification ID: $verificationId");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OTPVerificationPage(
                phoneNumber: formattedNumber,
                verificationId: verificationId,
              ),
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint("Auto-retrieval timeout. Verification ID: $verificationId");
        },
      );
    } catch (e) {
      debugPrint("sendOTP error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to send OTP")),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      UserCredential result = await _auth.signInWithCredential(credential);
      await setLoginStatus(true);
      await saveCurrentUID(result.user?.uid);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("OTP verify failed: $e");
      return false;
    }
  }


  Future<void> saveUserProfile(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      debugPrint("Save profile error: $e");
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
    } catch (e) {
      debugPrint("Fetch profile error: $e");
    }
    return null;
  }

  Future<String?> uploadProfilePic(String uid, XFile imageFile) async {
    try {
      final ref = _storage.ref().child('profile_pictures').child('$uid.jpg');
      await ref.putData(await imageFile.readAsBytes());
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Upload failed: $e");
      return null;
    }
  }


  Future<void> setLoginStatus(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', isLoggedIn);
  }

  Future<bool> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  Future<void> saveCurrentUID(String? uid) async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_uid', uid);
  }

  Future<String?> getCurrentUID() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_uid');
  }

  Future<void> clearLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final uid = prefs.getString('current_uid');
    if (uid != null) {
      await prefs.remove('hasFollowedAll_$uid');
    }

    await prefs.remove('is_logged_in');
    await prefs.remove('current_uid');
  }

 
  Future<bool> hasCompletedDashboardTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = await getCurrentUID();
    if (uid == null) return false;
    return prefs.getBool('hasFollowedAll_$uid') ?? false;
  }

  Future<void> markDashboardTasksCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = await getCurrentUID();
    if (uid != null) {
      await prefs.setBool('hasFollowedAll_$uid', true);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await clearLoginStatus();
    notifyListeners();
  }
}
