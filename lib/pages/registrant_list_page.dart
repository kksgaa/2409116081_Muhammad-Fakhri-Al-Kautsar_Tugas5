import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/registration_provider.dart';
import '../models/registrant_model.dart';

class RegistrantListPage extends StatefulWidget {
  const RegistrantListPage({super.key});

  @override
  State<RegistrantListPage> createState() => _RegistrantListPageState();
}

class _RegistrantListPageState extends State<RegistrantListPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterGender = 'Semua';
  String _filterProdi = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Registrant> _applyFilter(List<Registrant> list) {
    return list.where((r) {
      final matchSearch = _searchQuery.isEmpty ||
          r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.programStudi.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchGender =
          _filterGender == 'Semua' || r.gender == _filterGender;

      final matchProdi =
          _filterProdi == 'Semua' || r.programStudi == _filterProdi;

      return matchSearch && matchGender && matchProdi;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Consumer<RegistrationProvider>(
          builder: (_, provider, _) => Text(
            'Daftar Peserta (${provider.count})',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<RegistrationProvider>(
        builder: (context, provider, _) {
          final filtered = _applyFilter(provider.registrants);
          final prodiList = [
            'Semua',
            ...{...provider.registrants.map((r) => r.programStudi)}
          ];

          return Column(
            children: [
              // ── Stats Banner
              if (provider.count > 0) _buildStatsBanner(provider),

              // ── Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, email, atau prodi...',
                    prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              // ── Filter Chips
              if (provider.count > 0)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Row(
                    children: [
                      const Text('Filter: ',
                          style: TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 13)),
                      _filterChip('Semua', _filterGender == 'Semua' && _filterProdi == 'Semua',
                          () => setState(() {
                                _filterGender = 'Semua';
                                _filterProdi = 'Semua';
                              })),
                      _filterChip('Laki-laki', _filterGender == 'Laki-laki',
                          () => setState(() => _filterGender =
                              _filterGender == 'Laki-laki' ? 'Semua' : 'Laki-laki')),
                      _filterChip('Perempuan', _filterGender == 'Perempuan',
                          () => setState(() => _filterGender =
                              _filterGender == 'Perempuan' ? 'Semua' : 'Perempuan')),
                      _filterChip('🏨 Akomodasi',
                          _filterProdi == '__akomodasi__',
                          () => setState(() => _filterProdi =
                              _filterProdi == '__akomodasi__'
                                  ? 'Semua'
                                  : '__akomodasi__')),
                      ...prodiList.skip(1).map((p) => _filterChip(
                            p,
                            _filterProdi == p,
                            () => setState(() =>
                                _filterProdi = _filterProdi == p ? 'Semua' : p),
                          )),
                    ],
                  ),
                ),

              // ── Hasil filter info
              if (_searchQuery.isNotEmpty || _filterGender != 'Semua' || _filterProdi != 'Semua')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Text('Menampilkan ${filtered.length} dari ${provider.count} peserta',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),

              // ── List
              Expanded(
                child: provider.registrants.isEmpty
                    ? _buildEmptyState()
                    : filtered.isEmpty
                        ? _buildNotFoundState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              return _buildCard(context, filtered[index], provider);
                            },
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context),
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? Colors.indigo : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected ? Colors.indigo : Colors.grey.shade300),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.normal)),
        ),
      ),
    );
  }

  Widget _buildStatsBanner(RegistrationProvider provider) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.indigo, Color(0xFF3F51B5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('Total', '${provider.count}', Icons.people),
          _statItem('Laki-laki', '${provider.maleCount}', Icons.male),
          _statItem('Perempuan', '${provider.femaleCount}', Icons.female),
          _statItem('Akomodasi', '${provider.accommodationCount}', Icons.hotel),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildCard(
      BuildContext context, Registrant r, RegistrationProvider provider) {
    final colors = [Colors.indigo, Colors.blue, Colors.teal, Colors.purple, Colors.orange];
    final color = colors[r.name.codeUnitAt(0) % colors.length];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(r.initials,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Text(r.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.email,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                _chip(r.programStudi, Colors.indigo),
                _chip(r.semester, Colors.teal),
                if (r.needAccommodation) _chip('🏨', Colors.orange),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (val) {
            if (val == 'edit') {
              Navigator.pushNamed(context, '/edit', arguments: r.id);
            } else if (val == 'delete') {
              _confirmDelete(context, r, provider);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(children: [
                Icon(Icons.edit, color: Colors.indigo, size: 18),
                SizedBox(width: 8),
                Text('Edit'),
              ]),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(children: [
                Icon(Icons.delete, color: Colors.red, size: 18),
                SizedBox(width: 8),
                Text('Hapus', style: TextStyle(color: Colors.red)),
              ]),
            ),
          ],
        ),
        onTap: () => Navigator.pushNamed(context, '/detail', arguments: r.id),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Belum ada peserta',
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Daftar sekarang di halaman registrasi!',
              style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Tidak ditemukan',
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text('Coba kata kunci atau filter lain',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, Registrant r, RegistrationProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Peserta?'),
        content: Text('Yakin ingin menghapus ${r.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              provider.removeRegistrant(r.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${r.name} dihapus'),
                backgroundColor: Colors.red,
              ));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
