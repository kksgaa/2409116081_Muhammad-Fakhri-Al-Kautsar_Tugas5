import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/registrant_model.dart';
import '../providers/registration_provider.dart';
import '../widgets/custom_text_field.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  int _currentStep = 0;

  final _step0Key = GlobalKey<FormState>();
  final _step1Key = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dateController = TextEditingController();

  bool _obscurePassword = true;
  String _selectedGender = 'Laki-laki';
  String? _selectedProdi;
  String? _selectedSemester;
  String? _selectedShirtSize;
  DateTime? _selectedDate;
  bool _needAccommodation = false;
  bool _agreeTerms = false;
  bool _isLoading = false;
  bool _shirtSizeError = false;

  final List<String> _prodiList = [
    'Informatika',
    'Sistem Informasi',
    'Teknik Transportasi Laut',
    'Data Science',
    'Teknik Nuklir',
    'Manajemen Informatika',
  ];

  final List<String> _semesterList = List.generate(
    8,
    (i) => 'Semester ${i + 1}',
  );

  final List<String> _shirtSizes = ['S', 'M', 'L', 'XL', 'XXL'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2004, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.indigo),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _step0Key.currentState?.validate() ?? false;
      case 1:
        return _step1Key.currentState?.validate() ?? false;
      case 2:
        final ok = _selectedShirtSize != null;
        setState(() => _shirtSizeError = !ok);
        return ok;
      default:
        return true;
    }
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      if (_currentStep < 2) {
        setState(() => _currentStep++);
      } else {
        _submitForm();
      }
    }
  }

  void _prevStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  void _submitForm() async {
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap setujui syarat & ketentuan'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final provider = context.read<RegistrationProvider>();

    try {
      if (provider.isEmailRegistered(_emailController.text.trim())) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email sudah terdaftar! Gunakan email lain.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 800));

      final registrant = Registrant(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        programStudi: _selectedProdi!,
        semester: _selectedSemester!,
        dateOfBirth: _selectedDate!,
        shirtSize: _selectedShirtSize!,
        needAccommodation: _needAccommodation,
        agreeTerms: _agreeTerms,
      );

      provider.addRegistrant(registrant);
      setState(() => _isLoading = false);

      if (mounted) _showSuccessDialog(registrant.name);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessDialog(String name) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 56,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Registrasi Berhasil! 🎉',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '$name berhasil didaftarkan ke event.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetForm();
            },
            child: const Text('Daftar Lagi'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/list');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: const Text(
              'Lihat Daftar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    _step0Key.currentState?.reset();
    _step1Key.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _dateController.clear();
    setState(() {
      _currentStep = 0;
      _selectedGender = 'Laki-laki';
      _selectedProdi = null;
      _selectedSemester = null;
      _selectedShirtSize = null;
      _selectedDate = null;
      _needAccommodation = false;
      _agreeTerms = false;
      _shirtSizeError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Registrasi Event',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
        actions: [
          Consumer<RegistrationProvider>(
            builder: (_, provider, _) => Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.people, color: Colors.white),
                  onPressed: () => Navigator.pushNamed(context, '/list'),
                ),
                if (provider.count > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${provider.count}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            decoration: const BoxDecoration(
              color: Colors.indigo,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎓 Tech Festival 2026',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Lengkapi 3 langkah pendaftaran berikut',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stepper(
              currentStep: _currentStep,
              type: StepperType.vertical,
              physics: const ClampingScrollPhysics(),
              onStepTapped: (step) {
                if (step < _currentStep) setState(() => _currentStep = step);
              },
              controlsBuilder: (context, details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    children: [
                      ElevatedButton(
                        onPressed: _isLoading ? null : _nextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _currentStep == 2
                                    ? 'DAFTAR SEKARANG'
                                    : 'Lanjut',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                      if (_currentStep > 0) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _prevStep,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.indigo),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            'Kembali',
                            style: TextStyle(color: Colors.indigo),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
              steps: [_buildStep0(), _buildStep1(), _buildStep2()],
            ),
          ),
        ],
      ),
    );
  }

  // ── STEP 0: Data Diri
  Step _buildStep0() {
    return Step(
      title: const Text(
        'Data Diri',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Nama, email, no. HP, password'),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _step0Key,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            CustomTextField(
              controller: _nameController,
              label: 'Nama Lengkap *',
              hint: 'Masukkan nama lengkap',
              prefixIcon: Icons.badge,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
                if (v.trim().length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _emailController,
              label: 'Email *',
              hint: 'nama@email.com',
              prefixIcon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                if (!RegExp(
                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                ).hasMatch(v.trim())) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _phoneController,
              label: 'No. HP *',
              hint: '08xxxxxxxxxx',
              prefixIcon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'No. HP wajib diisi';
                if (v.trim().length < 10) return 'Minimal 10 digit';
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _passwordController,
              label: 'Password *',
              hint: 'Min. 8 karakter + huruf besar + angka',
              prefixIcon: Icons.lock,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password wajib diisi';
                if (v.length < 8) return 'Minimal 8 karakter';
                if (!v.contains(RegExp(r'[A-Z]'))) {
                  return 'Harus ada huruf kapital';
                }
                if (!v.contains(RegExp(r'[0-9]'))) return 'Harus ada angka';
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _dateController,
              label: 'Tanggal Lahir *',
              hint: 'Pilih tanggal lahir',
              prefixIcon: Icons.calendar_today,
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.arrow_drop_down),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Tanggal lahir wajib diisi';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── STEP 1: Data Akademik
  Step _buildStep1() {
    return Step(
      title: const Text(
        'Data Akademik',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Jenis kelamin, prodi, semester'),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _step1Key,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jenis Kelamin *',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: Row(
                children: ['Laki-laki', 'Perempuan'].map((g) {
                  return Expanded(
                    child: RadioListTile<String>(
                      title: Text(g, style: const TextStyle(fontSize: 14)),
                      value: g,
                      groupValue: _selectedGender,
                      onChanged: (v) => setState(() => _selectedGender = v!),
                      activeColor: Colors.indigo,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedProdi,
              decoration: _dropdownDeco('Program Studi *', Icons.school),
              hint: const Text('Pilih Program Studi'),
              items: _prodiList
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedProdi = v),
              validator: (v) => v == null ? 'Pilih program studi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedSemester,
              decoration: _dropdownDeco('Semester *', Icons.calendar_view_week),
              hint: const Text('Pilih Semester'),
              items: _semesterList
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedSemester = v),
              validator: (v) => v == null ? 'Pilih semester' : null,
            ),
          ],
        ),
      ),
    );
  }

  // ── STEP 2: Info Tambahan & Konfirmasi
  Step _buildStep2() {
    return Step(
      title: const Text(
        'Konfirmasi',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Ukuran kaos, akomodasi & setujui syarat'),
      isActive: _currentStep >= 2,
      state: StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ukuran Kaos
          Text(
            'Ukuran Kaos *',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _shirtSizeError ? Colors.red : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _shirtSizes.map((size) {
              final selected = _selectedShirtSize == size;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedShirtSize = size;
                  _shirtSizeError = false;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 56,
                  height: 48,
                  decoration: BoxDecoration(
                    color: selected ? Colors.indigo : Colors.white,
                    border: Border.all(
                      color: selected
                          ? Colors.indigo
                          : _shirtSizeError
                          ? Colors.red
                          : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    size,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_shirtSizeError)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                'Pilih ukuran kaos',
                style: TextStyle(color: Colors.red.shade700, fontSize: 12),
              ),
            ),
          const SizedBox(height: 16),

          // Akomodasi (Switch)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: SwitchListTile(
              title: const Text('Butuh Akomodasi?'),
              subtitle: Text(
                _needAccommodation
                    ? 'Akan disediakan penginapan'
                    : 'Tidak butuh akomodasi',
                style: TextStyle(
                  fontSize: 12,
                  color: _needAccommodation ? Colors.green : Colors.grey,
                ),
              ),
              value: _needAccommodation,
              onChanged: (v) => setState(() => _needAccommodation = v),
              activeThumbColor: Colors.indigo,
              secondary: Icon(
                _needAccommodation ? Icons.hotel : Icons.hotel_outlined,
                color: Colors.indigo,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Syarat & Ketentuan (Checkbox)
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: _agreeTerms ? Colors.indigo : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(10),
              color: _agreeTerms ? Colors.indigo.shade50 : Colors.white,
            ),
            child: CheckboxListTile(
              title: const Text(
                'Setuju syarat & ketentuan *',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              ),
              subtitle: const Text(
                'Bersedia mengikuti seluruh rangkaian acara',
                style: TextStyle(fontSize: 12),
              ),
              value: _agreeTerms,
              onChanged: (v) => setState(() => _agreeTerms = v ?? false),
              activeColor: Colors.indigo,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
          const SizedBox(height: 16),

          // Ringkasan
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.indigo.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📋 Ringkasan Pendaftaran',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const Divider(),
                _summaryRow(
                  'Nama',
                  _nameController.text.isEmpty ? '-' : _nameController.text,
                ),
                _summaryRow(
                  'Email',
                  _emailController.text.isEmpty ? '-' : _emailController.text,
                ),
                _summaryRow(
                  'No. HP',
                  _phoneController.text.isEmpty ? '-' : _phoneController.text,
                ),
                _summaryRow(
                  'Tgl Lahir',
                  _dateController.text.isEmpty ? '-' : _dateController.text,
                ),
                _summaryRow('Gender', _selectedGender),
                _summaryRow('Prodi', _selectedProdi ?? '-'),
                _summaryRow('Semester', _selectedSemester ?? '-'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dropdownDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
