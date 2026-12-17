import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import 'favorit_page.dart';
import 'login_page.dart';
import 'riwayat_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const Color darkTeal = Color(0xFF1A6B5A);
  static const Color lightGreenBg = Color(0xFFE8F5E9);
  static const Color cardBorder = Color(0xFFB2DFDB);

  Map<String, String>? _user;
  int _favoriteCount = 0;
  int _historyCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final user = await LocalStorageService.getCurrentUser();
    final favorites = await LocalStorageService.getFavorites();
    final history = await LocalStorageService.getHistory();

    if (!mounted) return;
    setState(() {
      _user = user ??
          {
            'nama': 'Tamu',
            'email': 'tamu@pesantrenku.id',
            'noHp': '-',
            'kota': 'Indonesia',
            'isGuest': 'true',
          };
      _favoriteCount = favorites.length;
      _historyCount = history.length;
      _isLoading = false;
    });
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _showEditProfileDialog() async {
    final namaCtrl = TextEditingController(text: _user?['nama'] ?? '');
    final noHpCtrl = TextEditingController(
      text: (_user?['noHp'] ?? '') == '-' ? '' : (_user?['noHp'] ?? ''),
    );
    final kotaCtrl = TextEditingController(text: _user?['kota'] ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.edit_rounded, color: darkTeal),
            SizedBox(width: 8),
            Text('Edit Profil', style: TextStyle(color: darkTeal, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: namaCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: const Icon(Icons.person_outline, color: darkTeal),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) =>
                      (val == null || val.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noHpCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon',
                    prefixIcon: const Icon(Icons.phone_outlined, color: darkTeal),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: kotaCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Kota / Domisili',
                    prefixIcon: const Icon(Icons.location_city_outlined, color: darkTeal),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: darkTeal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await LocalStorageService.updateCurrentUserProfile(
        nama: namaCtrl.text,
        noHp: noHpCtrl.text.isEmpty ? '-' : noHpCtrl.text,
        kota: kotaCtrl.text.isEmpty ? '-' : kotaCtrl.text,
      );
      await _loadProfileData();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Profil berhasil diperbarui!'),
            ],
          ),
          backgroundColor: darkTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    namaCtrl.dispose();
    noHpCtrl.dispose();
    kotaCtrl.dispose();
  }

  Future<void> _confirmLogout() async {
    final isGuest = _user?['isGuest'] == 'true';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              isGuest ? Icons.login_rounded : Icons.logout_rounded,
              color: isGuest ? darkTeal : Colors.red[400],
            ),
            const SizedBox(width: 8),
            Text(
              isGuest ? 'Masuk Akun?' : 'Keluar Akun?',
              style: const TextStyle(color: darkTeal),
            ),
          ],
        ),
        content: Text(
          isGuest
              ? 'Anda akan diarahkan ke halaman masuk / daftar akun.'
              : 'Apakah Anda yakin ingin keluar dari akun ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              isGuest ? 'Lanjutkan' : 'Keluar',
              style: TextStyle(color: isGuest ? darkTeal : Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = _user?['isGuest'] == 'true';
    final nama = _user?['nama'] ?? 'Pengguna';
    final email = _user?['email'] ?? '-';
    final noHp = (_user?['noHp'] ?? '').isNotEmpty ? _user!['noHp']! : '-';
    final kota = (_user?['kota'] ?? '').isNotEmpty ? _user!['kota']! : '-';

    return Scaffold(
      backgroundColor: lightGreenBg,
      body: Column(
        children: [
          _buildHeader(context, nama, email, isGuest),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: darkTeal))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Stats Card (Favorit & Riwayat)
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.favorite_rounded,
                                iconColor: Colors.red[400]!,
                                label: 'Pesantren Favorit',
                                count: _favoriteCount,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const FavoritPage(),
                                    ),
                                  );
                                  _loadProfileData();
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.history_rounded,
                                iconColor: darkTeal,
                                label: 'Riwayat Pencarian',
                                count: _historyCount,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const RiwayatPage(),
                                    ),
                                  );
                                  _loadProfileData();
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Info cards
                        _buildInfoCard(
                          icon: Icons.person_rounded,
                          title: 'Nama Lengkap',
                          value: nama,
                        ),
                        const SizedBox(height: 10),
                        _buildInfoCard(
                          icon: Icons.email_rounded,
                          title: 'Email',
                          value: email,
                        ),
                        const SizedBox(height: 10),
                        _buildInfoCard(
                          icon: Icons.phone_rounded,
                          title: 'Nomor Telepon',
                          value: noHp,
                        ),
                        const SizedBox(height: 10),
                        _buildInfoCard(
                          icon: Icons.location_city_rounded,
                          title: 'Kota / Domisili',
                          value: kota,
                        ),

                        const SizedBox(height: 22),

                        // Edit & Logout Buttons
                        if (!isGuest) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _showEditProfileDialog,
                              icon: const Icon(Icons.edit_rounded, size: 20),
                              label: const Text(
                                'Edit Profil',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: darkTeal,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _confirmLogout,
                            icon: Icon(
                              isGuest ? Icons.login_rounded : Icons.logout_rounded,
                              size: 20,
                            ),
                            label: Text(
                              isGuest ? 'Masuk / Daftar Akun' : 'Keluar',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isGuest ? darkTeal : Colors.red[400],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String nama, String email, bool isGuest) {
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
            Positioned(
              right: 20,
              bottom: 8,
              child: Opacity(
                opacity: 0.12,
                child: const Icon(Icons.mosque_rounded, size: 95, color: Colors.white),
              ),
            ),
            Positioned(
              left: -15,
              top: -15,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 8, 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                      const Expanded(
                        child: Text(
                          'Profil Saya',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (!isGuest)
                        IconButton(
                          onPressed: _showEditProfileDialog,
                          icon: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Avatar
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                    ),
                    child: Center(
                      child: Text(
                        _getInitials(nama),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC4E6C3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isGuest ? 'Mode Tamu' : 'Pengguna Terdaftar',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: darkTeal,
                      ),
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

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required int count,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorder, width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkTeal,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: darkTeal, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: darkTeal.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: darkTeal,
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
