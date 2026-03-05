import 'package:flutter/foundation.dart';
import '../models/registrant_model.dart';

class RegistrationProvider extends ChangeNotifier {
  final List<Registrant> _registrants = [];

  List<Registrant> get registrants => List.unmodifiable(_registrants);
  int get count => _registrants.length;
  int get maleCount => _registrants.where((r) => r.gender == 'Laki-laki').length;
  int get femaleCount => _registrants.where((r) => r.gender == 'Perempuan').length;
  int get accommodationCount => _registrants.where((r) => r.needAccommodation).length;

  // Tambah peserta
  void addRegistrant(Registrant registrant) {
    _registrants.add(registrant);
    notifyListeners();
  }

  // Hapus peserta
  void removeRegistrant(String id) {
    _registrants.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  // Update / edit peserta
  void updateRegistrant(Registrant updated) {
    final index = _registrants.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _registrants[index] = updated;
      notifyListeners();
    }
  }

  // Cari berdasarkan ID
  Registrant? getById(String id) {
    try {
      return _registrants.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  // Cek email sudah terdaftar
  bool isEmailRegistered(String email) {
    return _registrants.any(
      (r) => r.email.toLowerCase() == email.toLowerCase(),
    );
  }
}
