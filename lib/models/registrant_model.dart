// lib/models/registrant_model.dart

class Registrant {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String programStudi;
  final String semester;
  final DateTime dateOfBirth;
  final String shirtSize;
  final bool needAccommodation;
  final bool agreeTerms;
  final DateTime registeredAt;

  Registrant({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.programStudi,
    required this.semester,
    required this.dateOfBirth,
    required this.shirtSize,
    required this.needAccommodation,
    required this.agreeTerms,
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();

  // Hitung umur
  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  // Format tanggal lahir
  String get formattedDateOfBirth {
    final months = [
      '',
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${dateOfBirth.day} ${months[dateOfBirth.month]} ${dateOfBirth.year}';
  }

  // Format waktu registrasi
  String get formattedRegisteredAt {
    return '${registeredAt.day}/${registeredAt.month}/${registeredAt.year} '
        '${registeredAt.hour.toString().padLeft(2, '0')}:'
        '${registeredAt.minute.toString().padLeft(2, '0')}';
  }

  // Inisial untuk avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
}
