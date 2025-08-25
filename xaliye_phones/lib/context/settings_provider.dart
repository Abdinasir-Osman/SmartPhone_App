import 'package:flutter/material.dart';
import 'dart:io';
import '../models/settings.dart';
import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsModel _settings = SettingsModel(
    pushNotifications: true,
    emailNotifications: true,
    darkMode: false,
    language: 'en',
    biometricLogin: false,
    fullName: '',
    email: '',
    role: 'user',
    phone: '',
  );

  bool _isLoading = false;
  String? _error;

  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load settings from API
  Future<void> loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load profile from API
      final profileData = await SettingsService.getCurrentProfile();

      // Convert API response to SettingsModel
      _settings = SettingsModel(
        pushNotifications: profileData['push_notifications'] ?? true,
        emailNotifications: profileData['email_notifications'] ?? true,
        darkMode: profileData['dark_mode'] ?? false,
        language: profileData['language'] ?? 'en',
        biometricLogin: profileData['biometric_login'] ?? false,
        profileImage: profileData['profile_image'],
        fullName: profileData['full_name'] ?? 'User Name',
        email: profileData['email'] ?? 'user@example.com',
        role: profileData['role'] ?? 'user',
        phone: profileData['phone'] ?? '+2526XXXXXX',
      );
    } catch (e) {
      print('DEBUG: API failed, using default settings: $e');
      // Use default settings if API fails
      _settings = SettingsModel(
        pushNotifications: true,
        emailNotifications: true,
        darkMode: false,
        language: 'en',
        biometricLogin: false,
        fullName: 'User Name',
        email: 'user@example.com',
        role: 'user',
        phone: '+2526XXXXXX',
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update settings
  Future<void> updateSettings(SettingsModel newSettings) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Convert String? profileImage to File? if it's a local path
      File? profileImageFile;
      if (newSettings.profileImage != null &&
          newSettings.profileImage!.startsWith('/')) {
        profileImageFile = File(newSettings.profileImage!);
      }

      // Update profile in API
      final result = await SettingsService.updateProfile(
        fullName: newSettings.fullName,
        email: newSettings.email,
        phone: newSettings.phone,
        profileImage: profileImageFile,
      );

      if (result['success'] == true) {
        _settings = newSettings;
      } else {
        _error = result['message'] ?? 'Failed to update profile';
      }
    } catch (e) {
      _error = 'Failed to update settings: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update individual settings
  Future<void> updatePushNotifications(bool value) async {
    _settings = _settings.copyWith(pushNotifications: value);
    notifyListeners();
  }

  Future<void> updateEmailNotifications(bool value) async {
    _settings = _settings.copyWith(emailNotifications: value);
    notifyListeners();
  }

  Future<void> updateDarkMode(bool value) async {
    _settings = _settings.copyWith(darkMode: value);
    notifyListeners();
  }

  Future<void> updateLanguage(String language) async {
    _settings = _settings.copyWith(language: language);
    notifyListeners();
  }

  Future<void> updateBiometricLogin(bool value) async {
    _settings = _settings.copyWith(biometricLogin: value);
    notifyListeners();
  }

  // Change password
  Future<bool> changePassword({
    String? oldPassword,
    String? currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Use currentPassword if provided, otherwise use oldPassword
      final passwordToUse = currentPassword ?? oldPassword;

      if (passwordToUse == null) {
        _error = 'Current password is required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final result = await SettingsService.changePassword(
        oldPassword: passwordToUse,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      if (result['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Failed to change password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to change password: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear cache
  Future<void> clearCache() async {
    _isLoading = true;
    notifyListeners();

    // Simulate cache clearing
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();
  }

  // Download data
  Future<void> downloadData() async {
    _isLoading = true;
    notifyListeners();

    // Simulate data download
    await Future.delayed(const Duration(seconds: 3));

    _isLoading = false;
    notifyListeners();
  }
}
