import 'package:flutter/foundation.dart';

import 'profile_repository.dart';

class ProfileModel extends ChangeNotifier {
  ProfileModel(
    this._repository, {
    required this.signedIn,
    required this.dark,
    required this.ingredient,
  });

  static Future<ProfileModel> restore(ProfileRepository repository) async =>
      ProfileModel(
        repository,
        signedIn: await repository.hasSession(),
        dark: await repository.dark(),
        ingredient: await repository.ingredient(),
      );

  final ProfileRepository _repository;
  bool signedIn;
  bool dark;
  String ingredient;
  bool busy = false;

  Future<void> signIn() async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await _repository.signIn();
      signedIn = true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (!signedIn || busy) return;
    busy = true;
    notifyListeners();
    try {
      await _repository.signOut();
      signedIn = false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> setDark(bool value) async {
    await _repository.setDark(value);
    dark = value;
    notifyListeners();
  }

  Future<void> setIngredient(String value) async {
    await _repository.setIngredient(value);
    ingredient = value;
    notifyListeners();
  }
}
