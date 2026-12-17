import 'package:flutter/material.dart';
import '../models/provinsi.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import 'kabupaten_page.dart';
import 'favorit_page.dart';
import 'login_page.dart';
import 'profil_page.dart';
import 'riwayat_page.dart';

class ProvinsiPage extends StatefulWidget {
  const ProvinsiPage({super.key});

  @override
  State<ProvinsiPage> createState() => _ProvinsiPageState();
}

class _ProvinsiPageState extends State<ProvinsiPage> {
  late Future<List<Provinsi>> _futureProvinsi;
  List<Provinsi> _allProvinsi = [];
  List<Provinsi> _filteredProvinsi = [];
  final TextEditingController _searchController = TextEditingController();
  Map<String, String>? _currentUser;

  static const Color darkTeal = Color(0xFF1A6B5A);
  static const Color lightGreenBg = Color(0xFFE8F5E9);
  static const Color cardBorder = Color(0xFFB2DFDB);

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _futureProvinsi = ApiService.fetchProvinsi().then((list) {
      list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      _allProvinsi = list;
      _filteredProvinsi = list;
      return list;
    });
  }

  Future<void> _loadCurrentUser() async {
    final user = await LocalStorageService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _currentUser = user;
    });
  }

  void _filterSearch(String query) {
    setState(() {
      _filteredProvinsi = _allProvinsi
          .where((item) => item.nama.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.mosque_rounded, color: darkTeal),
            SizedBox(width: 8),
            Text('Tentang Aplikasi', style: TextStyle(color: darkTeal)),
          ],
        ),
        content: const Text(
          'Jelajah Pesantren Indonesia\n\n'
          'Aplikasi untuk mencari dan menemukan pesantren terbaik di seluruh Indonesia.\n\n'
          'Versi 1.0.0',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: darkTeal)),
          ),
        ],
      ),
    );
  }

  void _showBantuanDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.help_outline_rounded, color: darkTeal),
            SizedBox(width: 8),
            Text('Bantuan', style: TextStyle(color: darkTeal)),
          ],
        ),
        content: const Text(
          'Cara Menggunakan Aplikasi:\n\n'
          '1. Pilih provinsi dari daftar\n'
          '2. Pilih kabupaten/kota\n'
          '3. Lihat daftar pesantren\n'
          '4. Klik pesantren untuk detail\n\n'
          'Gunakan kolom pencarian untuk mencari provinsi dengan cepat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: darkTeal)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout_rounded, color: Colors.red[400]),
            const SizedBox(width: 8),
            const Text('Keluar Akun?', style: TextStyle(color: darkTeal)),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.logout();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreenBg,
      body: Column(
        children: [
          // ===== CUSTOM HEADER =====
          _buildHeader(context),

          // ===== SEARCH BAR =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Provinsi..',
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: darkTeal, size: 22),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: cardBorder, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: cardBorder, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: darkTeal, width: 1.5),
                ),
              ),
            ),
          ),

          // ===== PROVINCE LIST =====
          Expanded(
            child: FutureBuilder<List<Provinsi>>(
              future: _futureProvinsi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: darkTeal),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 12),
                          Text(
                            'Terjadi Kesalahan:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Data tidak ditemukan'));
                }

                if (_filteredProvinsi.isEmpty) {
                  return const Center(child: Text('Provinsi tidak ditemukan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: _filteredProvinsi.length,
                  itemBuilder: (context, index) {
                    final prov = _filteredProvinsi[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            // Record search history
                            LocalStorageService.addHistory(
                              type: 'provinsi',
                              nama: prov.nama,
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => KabupatenPage(provinsi: prov),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            child: Row(
                              children: [
                                // Map icon
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2F1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.map_outlined,
                                    color: darkTeal,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Province name
                                Expanded(
                                  child: Text(
                                    prov.nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: Color(0xFF263238),
                                    ),
                                  ),
                                ),
                                // Arrow
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.grey,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF145A4C), Color(0xFF1B7B6A), Color(0xFF2E9E8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Decorative elements - mosque silhouette & leaves
            Positioned(
              right: 20,
              bottom: 10,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.mosque_rounded,
                  size: 120,
                  color: Colors.white,
                ),
              ),
            ),
            // Decorative circles
            Positioned(
              left: -20,
              top: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: -10,
              top: 20,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            // Leaf decorations
            Positioned(
              left: 10,
              bottom: 5,
              child: Opacity(
                opacity: 0.2,
                child: Icon(Icons.eco_rounded, size: 40, color: Colors.white),
              ),
            ),
            Positioned(
              left: 40,
              bottom: 20,
              child: Opacity(
                opacity: 0.12,
                child: Icon(Icons.eco_rounded, size: 28, color: Colors.white),
              ),
            ),

            // Main content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: mosque icon + user badge + 3-dot menu
                  Row(
                    children: [
                      // Mosque icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.mosque_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (_currentUser != null)
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ProfilPage(),
                                  ),
                                );
                                _loadCurrentUser();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        'Halo, ${_currentUser!['nama'] ?? 'Pengguna'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      // 3-dot popup menu
                      PopupMenuButton<String>(
                        icon: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.more_vert,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        offset: const Offset(0, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        color: Colors.white,
                        elevation: 8,
                        onSelected: (value) async {
                          switch (value) {
                            case 'profil':
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ProfilPage(),
                                ),
                              );
                              _loadCurrentUser();
                              break;
                            case 'favorit':
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const FavoritPage(),
                                ),
                              );
                              break;
                            case 'riwayat':
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RiwayatPage(),
                                ),
                              );
                              break;
                            case 'tentang':
                              _showAboutDialog(context);
                              break;
                            case 'bantuan':
                              _showBantuanDialog(context);
                              break;
                            case 'logout':
                              _confirmLogout(context);
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'profil',
                            child: Row(
                              children: [
                                Icon(Icons.person_rounded, color: darkTeal, size: 20),
                                const SizedBox(width: 10),
                                const Text(
                                  'Profil Saya',
                                  style: TextStyle(
                                    color: darkTeal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'favorit',
                            child: Row(
                              children: [
                                Icon(Icons.favorite_rounded, color: darkTeal, size: 20),
                                const SizedBox(width: 10),
                                const Text(
                                  'Pesantren Favorit',
                                  style: TextStyle(
                                    color: darkTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'riwayat',
                            child: Row(
                              children: [
                                Icon(Icons.history_rounded, color: darkTeal, size: 20),
                                const SizedBox(width: 10),
                                const Text(
                                  'Riwayat Pencarian',
                                  style: TextStyle(
                                    color: darkTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'tentang',
                            child: Row(
                              children: [
                                Icon(Icons.info_outline_rounded, color: darkTeal, size: 20),
                                const SizedBox(width: 10),
                                const Text(
                                  'Tentang Aplikasi',
                                  style: TextStyle(
                                    color: darkTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'bantuan',
                            child: Row(
                              children: [
                                Icon(Icons.help_outline_rounded, color: darkTeal, size: 20),
                                const SizedBox(width: 10),
                                const Text(
                                  'Bantuan',
                                  style: TextStyle(
                                    color: darkTeal,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout_rounded, color: Colors.red[400], size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'Keluar',
                                  style: TextStyle(
                                    color: Colors.red[400],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Title
                  const Text(
                    'Jelajah\nPesantren Indonesia',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    'Temukan pesantren terbaik\ndi seluruh Indonesia ✦',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
