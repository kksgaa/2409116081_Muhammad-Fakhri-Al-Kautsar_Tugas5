import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/registration_provider.dart';
import '../widgets/summary_card.dart';

class RegistrantDetailPage extends StatelessWidget {
  const RegistrantDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as String;
    final registrant = context.read<RegistrationProvider>().getById(id);

    if (registrant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tidak Ditemukan')),
        body: const Center(child: Text('Peserta tidak ditemukan')),
      );
    }

    final colors = [
      Colors.indigo, Colors.blue, Colors.teal, Colors.purple, Colors.orange,
    ];
    final avatarColor = colors[registrant.name.codeUnitAt(0) % colors.length];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          // App Bar dengan avatar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.indigo,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo, Color(0xFF3F51B5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: avatarColor.shade200,
                      child: Text(
                        registrant.initials,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: avatarColor.shade800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      registrant.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Terdaftar: ${registrant.formattedRegisteredAt}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge status
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green.shade600, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Terdaftar',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Data Diri
                  _buildSectionTitle('Data Diri'),
                  SummaryCard(
                      icon: Icons.email,
                      label: 'Email',
                      value: registrant.email),
                  SummaryCard(
                      icon: Icons.phone,
                      label: 'No. HP',
                      value: registrant.phone),
                  SummaryCard(
                      icon: Icons.wc,
                      label: 'Jenis Kelamin',
                      value: registrant.gender,
                      iconColor: registrant.gender == 'Laki-laki'
                          ? Colors.blue
                          : Colors.pink),
                  SummaryCard(
                      icon: Icons.cake,
                      label: 'Tanggal Lahir',
                      value:
                          '${registrant.formattedDateOfBirth} (${registrant.age} tahun)'),
                  const SizedBox(height: 12),

                  // Data Akademik
                  _buildSectionTitle('Data Akademik'),
                  SummaryCard(
                      icon: Icons.school,
                      label: 'Program Studi',
                      value: registrant.programStudi,
                      iconColor: Colors.indigo),
                  SummaryCard(
                      icon: Icons.calendar_view_week,
                      label: 'Semester',
                      value: registrant.semester,
                      iconColor: Colors.teal),
                  const SizedBox(height: 12),

                  // Info Tambahan
                  _buildSectionTitle('Info Tambahan'),
                  SummaryCard(
                      icon: Icons.checkroom,
                      label: 'Ukuran Kaos',
                      value: registrant.shirtSize,
                      iconColor: Colors.purple),
                  SummaryCard(
                      icon: Icons.hotel,
                      label: 'Akomodasi',
                      value: registrant.needAccommodation
                          ? 'Butuh akomodasi'
                          : 'Tidak butuh akomodasi',
                      iconColor: Colors.orange),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }
}

extension on Color {
  Color get shade200 => withOpacity(0.3);
  Color get shade800 => withOpacity(1.0);
}
