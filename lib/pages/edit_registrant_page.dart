import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/registrant_model.dart';
import '../providers/registration_provider.dart';
import '../widgets/custom_text_field.dart';

class EditRegistrantPage extends StatefulWidget {
  const EditRegistrantPage({super.key});

  @override
  State<EditRegistrantPage> createState() => _EditRegistrantPageState();
}

class _EditRegistrantPageState extends State<EditRegistrantPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();

  String _selectedGender = 'Laki-laki';
  String? _selectedProdi;
  String? _selectedSemester;
  String? _selectedShirtSize;
  DateTime? _selectedDate;
  bool _needAccommodation = false;
  bool _isLoading = false;

  Registrant? _original;
  bool _initialized = false;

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
    _phoneController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _initData(Registrant r) {
    if (_initialized) return;
    _initialized = true;
    _original = r;
    _nameController.text = r.name;
    _phoneController.text = r.phone;
    _dateController.text = r.formattedDateOfBirth;
    _selectedGender = r.gender;
    _selectedProdi = r.programStudi;
    _selectedSemester = r.semester;
    _selectedShirtSize = r.shirtSize;
    _selectedDate = r.dateOfBirth;
    _needAccommodation = r.needAccommodation;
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
      initialDate: _selectedDate ?? DateTime(2004),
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

  void _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedShirtSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih ukuran kaos'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final provider = context.read<RegistrationProvider>();

    try {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 500));

      final updated = Registrant(
        id: _original!.id,
        name: _nameController.text.trim(),
        email: _original!.email, // email tidak bisa diubah
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        programStudi: _selectedProdi!,
        semester: _selectedSemester!,
        dateOfBirth: _selectedDate!,
        shirtSize: _selectedShirtSize!,
        needAccommodation: _needAccommodation,
        agreeTerms: _original!.agreeTerms,
        registeredAt: _original!.registeredAt,
      );

      provider.updateRegistrant(updated);
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil diperbarui!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as String;
    final registrant = context.read<RegistrationProvider>().getById(id);

    if (registrant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit')),
        body: const Center(child: Text('Data tidak ditemukan')),
      );
    }

    _initData(registrant);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Edit Data Peserta',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info email tidak bisa diubah
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.amber.shade700,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Email tidak dapat diubah: ${registrant.email}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nama
              CustomTextField(
                controller: _nameController,
                label: 'Nama Lengkap *',
                prefixIcon: Icons.badge,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
                  if (v.trim().length < 3) return 'Minimal 3 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // No HP
              CustomTextField(
                controller: _phoneController,
                label: 'No. HP *',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'No. HP wajib diisi';
                  if (v.trim().length < 10) return 'Minimal 10 digit';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Tanggal Lahir
              CustomTextField(
                controller: _dateController,
                label: 'Tanggal Lahir *',
                prefixIcon: Icons.calendar_today,
                readOnly: true,
                onTap: _pickDate,
                suffixIcon: const Icon(Icons.arrow_drop_down),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Tanggal lahir wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // Gender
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

              // Prodi
              DropdownButtonFormField<String>(
                initialValue: _selectedProdi,
                decoration: _deco('Program Studi *', Icons.school),
                items: _prodiList
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedProdi = v),
                validator: (v) => v == null ? 'Pilih program studi' : null,
              ),
              const SizedBox(height: 12),

              // Semester
              DropdownButtonFormField<String>(
                initialValue: _selectedSemester,
                decoration: _deco('Semester *', Icons.calendar_view_week),
                items: _semesterList
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedSemester = v),
                validator: (v) => v == null ? 'Pilih semester' : null,
              ),
              const SizedBox(height: 16),

              // Ukuran Kaos
              const Text(
                'Ukuran Kaos *',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _shirtSizes.map((size) {
                  final selected = _selectedShirtSize == size;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedShirtSize = size),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 56,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected ? Colors.indigo : Colors.white,
                        border: Border.all(
                          color: selected
                              ? Colors.indigo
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
              const SizedBox(height: 16),

              // Akomodasi
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: SwitchListTile(
                  title: const Text('Butuh Akomodasi?'),
                  value: _needAccommodation,
                  onChanged: (v) => setState(() => _needAccommodation = v),
                  activeThumbColor: Colors.indigo,
                  secondary: Icon(
                    _needAccommodation ? Icons.hotel : Icons.hotel_outlined,
                    color: Colors.indigo,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveEdit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save, color: Colors.white),
                  label: Text(
                    _isLoading ? 'Menyimpan...' : 'SIMPAN PERUBAHAN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _deco(String label, IconData icon) => InputDecoration(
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
