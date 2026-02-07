import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ProfileViewModel extends ChangeNotifier {
  // =====================
  // CONTROLLERS
  // =====================
  final usernameController = TextEditingController();
  final fullNameController = TextEditingController();
  final nimController = TextEditingController();
  final phoneController = TextEditingController();
  final bioController = TextEditingController();
  final websiteController = TextEditingController();

  // =====================
  // STATE
  // =====================
  bool isLoading = false;
  String? photoUrl;
  bool _profileLoaded = false;

  // =====================
  // FIREBASE
  // =====================
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  // =====================
  // CLOUDINARY
  // =====================
  static const String cloudName = 'dnysimoia';
  static const String uploadPreset = 'kampusnews';

  // =====================
  // GETTERS
  // =====================
  String get uid => _auth.currentUser!.uid;
  String get email => _auth.currentUser?.email ?? '';

  String get bioText => bioController.text;
  String get websiteText => websiteController.text;

  // =====================
  // RESET PROFILE STATE
  // =====================
  void resetProfile() {
    _profileLoaded = false;
    usernameController.clear();
    fullNameController.clear();
    nimController.clear();
    phoneController.clear();
    bioController.clear();
    websiteController.clear();
    photoUrl = null;
    isLoading = false;
    notifyListeners();
  }

  // =====================
  // LOAD PROFILE (SAFE)
  // =====================
  Future<void> loadProfile() async {
    if (_profileLoaded) return;
    _profileLoaded = true;

    isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        resetProfile();
        return;
      }

      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();

      if (data != null) {
        usernameController.text = data['username'] ?? '';
        fullNameController.text = data['fullName'] ?? '';
        nimController.text = data['nim'] ?? '';
        phoneController.text = data['phone'] ?? '';
        bioController.text = data['bio'] ?? '';
        websiteController.text = data['website'] ?? '';
        photoUrl = data['photoUrl'] ?? '';
      } else {
        resetProfile();
      }
    } catch (e) {
      debugPrint('Load profile error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // =====================
  // SAVE PROFILE
  // =====================
  Future<void> saveProfile() async {
    isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('users').doc(uid).set(
        {
          'username': usernameController.text.trim(),
          'fullName': fullNameController.text.trim(),
          'nim': nimController.text.trim(),
          'phone': phoneController.text.trim(),
          'bio': bioController.text.trim(),
          'website': websiteController.text.trim(),
          'photoUrl': photoUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Save profile error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // =====================
  // PICK & UPLOAD PHOTO
  // =====================
  Future<void> pickProfileImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    isLoading = true;
    notifyListeners();

    try {
      final Uint8List bytes = await image.readAsBytes();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
        ),
      )
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = 'profile_photos'
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: '$uid.jpg',
          ),
        );

      final response = await request.send();
      final responseData =
          json.decode(await response.stream.bytesToString());

      photoUrl = responseData['secure_url'];

      await _firestore.collection('users').doc(uid).set(
        {
          'photoUrl': photoUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Upload photo error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // =====================
  // DISPOSE
  // =====================
  @override
  void dispose() {
    usernameController.dispose();
    fullNameController.dispose();
    nimController.dispose();
    phoneController.dispose();
    bioController.dispose();
    websiteController.dispose();
    super.dispose();
  }
}
