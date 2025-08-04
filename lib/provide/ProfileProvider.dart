import 'package:flutter/material.dart';
import 'package:playground/model/profile.dart';
import 'package:playground/service/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final AbstractProfileService _service;

  ProfileProvider(this._service);

  Profile? _profile;
  Profile? get profile => _profile;

  Future<void> loadProfile() async {
    final map = await _service.loadProfileMap();
    if (map != null) {
      _profile = Profile.fromMap(map);
      notifyListeners();
    }
  }

  Future<void> saveProfile(Profile profile) async {
    _profile = profile;
    await _service.saveProfileMap(profile.toMap());
    notifyListeners();
  }

  Future<void> clearProfile() async {
    _profile = null;
    await _service.clearProfile();
    notifyListeners();
  }
}
