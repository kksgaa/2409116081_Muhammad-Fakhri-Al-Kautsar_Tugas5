# 📱 Registrasi Event — Tech Festival 2026

Aplikasi Flutter untuk pendaftaran peserta event kampus. **Tugas Pertemuan 5**

---

| | |
|---|---|
| **Nama** | `Muhammad Fakhri Al-Kautsar` |
| **NIM** | `2409116081` |
| **Mata Kuliah** | Pemrograman Mobile Bergerak |
| **Pertemuan** | 5 |

---

## 📸 Screenshots

### 1. Form Kosong (Step 1 — Data Diri)

![kosong](https://github.com/user-attachments/assets/df131c0c-03d9-4ea3-adff-e90e902d78f0)

---

### 2. Validation Error

![eror](https://github.com/user-attachments/assets/f8978bef-8407-415f-a7ac-8f89c4c176ea)

---

### 3. Form Terisi (Step 1)

![terisi](https://github.com/user-attachments/assets/a2999fc5-7e99-41f7-a960-62e01479d7d8)


---

### 4. Step 2 — Data Akademik

![step 2](https://github.com/user-attachments/assets/d6935c29-65d3-439c-b822-ceca8a087b17)

---

### 5. Step 3 — Konfirmasi

![step 3](https://github.com/user-attachments/assets/878e7830-6990-4bdd-973f-9b477fa2afd2)

---

### 6. Registrasi Berhasil

![berhasil](https://github.com/user-attachments/assets/78ca8ae0-787a-415c-9721-70966d64502f)

---

### 7. Daftar Peserta

![WhatsApp Image 2026-03-06 at 06 36 53](https://github.com/user-attachments/assets/e874c8e8-6373-47ce-a182-08a2e116d289)

---

### 8. Filter

![filter](https://github.com/user-attachments/assets/259270db-e5d4-43e6-8b37-7da7202e951f)

---

### 9. Edit Peserta

![WhatsApp Image 2026-03-06 at 06 37 34](https://github.com/user-attachments/assets/0f7d2cc9-a706-4f69-92a8-ab479856313d)

---

## ✅ Fitur yang Diimplementasikan

### Syarat Wajib
- [x] Minimal 5 field input berbeda jenis
- [x] Validasi real-time (`AutovalidateMode.onUserInteraction`)
- [x] Minimal 2 jenis input selain TextFormField
- [x] Provider untuk menyimpan data pendaftar
- [x] Halaman list pendaftar
- [x] Error handling dengan try-catch
- [x] Reset form setelah submit berhasil

### Bonus (+20 poin)
- [x] **Multi-step form dengan Stepper** (+10)
- [x] **Edit data pendaftar** (+5)
- [x] **Search & filter pendaftar** (+5)

---

## 🎛️ Jenis Input yang Digunakan

| Widget | Digunakan Untuk |
|---|---|
| `TextFormField` | Nama, Email, No. HP, Password |
| `TextFormField` (readOnly) | Tanggal Lahir (DatePicker) |
| `RadioListTile` | Jenis Kelamin |
| `DropdownButtonFormField` | Program Studi, Semester |
| `SwitchListTile` | Butuh Akomodasi |
| `CheckboxListTile` | Syarat & Ketentuan |
| `GestureDetector` + `AnimatedContainer` | Ukuran Kaos |

---

## 📂 Struktur Project

```
lib/
├── main.dart                          # Entry point + Provider setup + Routes
├── models/
│   └── registrant_model.dart          # Model data peserta
├── providers/
│   └── registration_provider.dart     # State management (ChangeNotifier)
├── pages/
│   ├── registration_page.dart         # Form registrasi (3 step Stepper)
│   ├── registrant_list_page.dart      # Daftar peserta + search + filter
│   ├── registrant_detail_page.dart    # Detail peserta
│   └── edit_registrant_page.dart      # Edit data peserta
└── widgets/
    ├── custom_text_field.dart         # Reusable TextFormField
    ├── section_header.dart            # Header tiap seksi form
    └── summary_card.dart              # Card info di halaman detail
```

---

## ✅ Validasi yang Diimplementasikan

| Field | Aturan Validasi |
|---|---|
| Nama | Wajib diisi, minimal 3 karakter |
| Email | Wajib diisi, format email valid (RegEx) |
| No. HP | Wajib diisi, minimal 10 digit |
| Password | Min. 8 karakter + huruf kapital + angka |
| Tanggal Lahir | Wajib dipilih lewat DatePicker |
| Program Studi | Wajib dipilih |
| Semester | Wajib dipilih |
| Ukuran Kaos | Wajib dipilih |
| Syarat & Ketentuan | Wajib dicentang |
| Email duplikat | Dicek sebelum submit |

---

## 🛠️ Error Handling

```dart
// try-catch di _submitForm()
try {
  // cek email duplikat
  // simulasi proses server
  // simpan ke Provider
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Terjadi kesalahan: ${e.toString()}')),
  );
}
```

---

## 🚀 Cara Menjalankan

```bash
# 1. Clone repository
git clone https://github.com/kksgaa/2409116081_Muhammad-Fakhri-Al-Kautsar_Tugas5.git

# 2. Masuk ke folder project
cd 2409116081_Muhammad-Fakhri-Al-Kautsar_Tugas5

# 3. Install dependencies
flutter pub get

# 4. Jalankan aplikasi
flutter run
```
