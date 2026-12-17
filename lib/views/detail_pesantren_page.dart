import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/pesantren.dart';
import '../services/local_storage_service.dart';
import '../services/pdf_service.dart';

class DetailPesantrenPage extends StatefulWidget {
  final Pesantren pesantren;
  final String namaKabupaten;

  const DetailPesantrenPage({
    super.key,
    required this.pesantren,
    required this.namaKabupaten,
  });

  @override
  State<DetailPesantrenPage> createState() => _DetailPesantrenPageState();
}

class _DetailPesantrenPageState extends State<DetailPesantrenPage> {
  static const Color darkTeal = Color(0xFF1A6B5A);
  static const Color lightMint = Color(0xFFC4E6C3);
  static const Color bgColor = Color(0xFFE8F5E9);

  bool _isFavorite = false;
  bool _isDownloadingPdf = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    // Record to search history
    LocalStorageService.addHistory(
      type: 'pesantren',
      nama: widget.pesantren.nama,
      detail: widget.namaKabupaten,
    );
  }

  Future<void> _checkFavorite() async {
    final result = await LocalStorageService.isFavorite(widget.pesantren.id);
    setState(() {
      _isFavorite = result;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await LocalStorageService.removeFavorite(widget.pesantren.id);
      setState(() => _isFavorite = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.favorite_border, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Dihapus dari favorit'),
            ],
          ),
          backgroundColor: darkTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      await LocalStorageService.addFavorite(
        pesantren: widget.pesantren,
        namaKabupaten: widget.namaKabupaten,
      );
      setState(() => _isFavorite = true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.favorite, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Ditambahkan ke favorit!'),
            ],
          ),
          backgroundColor: darkTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _downloadPdf() async {
    if (_isDownloadingPdf) return;
    setState(() => _isDownloadingPdf = true);

    try {
      final isDownloaded = await PdfService.downloadPesantrenPdf(
        pesantren: widget.pesantren,
        namaKabupaten: widget.namaKabupaten,
      );
      if (!mounted) return;
      if (isDownloaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Expanded(child: Text('Dokumen PDF berhasil diunduh!')),
              ],
            ),
            backgroundColor: darkTeal,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Gagal membuat dokumen PDF'),
            ],
          ),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloadingPdf = false);
      }
    }
  }

  Future<void> _openGoogleMaps() async {
    final address = '${widget.pesantren.nama}, ${widget.pesantren.alamat}, ${widget.namaKabupaten}';
    final encodedAddress = Uri.encodeComponent(address);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedAddress');

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Tidak dapat membuka Google Maps'),
            ],
          ),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: darkTeal,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Detail Pesantren',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Header Card ---
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF145A4C), Color(0xFF1B7B6A), Color(0xFF2E9E8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: darkTeal.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                        // Mosque icon
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mosque_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Nama Pesantren
                        Text(
                          widget.pesantren.nama,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Badge NSPP
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: lightMint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'NSPP: ${widget.pesantren.nspp}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: darkTeal,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Favorite indicator
                        if (_isFavorite)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.favorite_rounded, color: Colors.red, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Favorit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

            const SizedBox(height: 20),

            // --- Info Detail Cards ---
            _buildInfoCard(
              icon: Icons.person_rounded,
              title: 'Pengasuh / Kyai',
              value: widget.pesantren.kyai.isNotEmpty ? widget.pesantren.kyai : '-',
            ),

            const SizedBox(height: 12),

            _buildInfoCard(
              icon: Icons.location_on_rounded,
              title: 'Alamat',
              value: widget.pesantren.alamat.isNotEmpty ? widget.pesantren.alamat : '-',
            ),

            const SizedBox(height: 12),

            _buildInfoCard(
              icon: Icons.location_city_rounded,
              title: 'Kabupaten / Kota',
              value: widget.namaKabupaten,
            ),

            const SizedBox(height: 12),

            _buildInfoCard(
              icon: Icons.tag_rounded,
              title: 'ID Pesantren',
              value: widget.pesantren.id,
            ),

            const SizedBox(height: 24),

            // --- Tombol Google Maps ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openGoogleMaps,
                icon: const Icon(Icons.map_rounded, size: 20),
                label: const Text(
                  'Buka di Google Maps',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34A853),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // --- Tombol Row ---
            Row(
              children: [
                // Favorite button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 20,
                    ),
                    label: Text(
                      _isFavorite ? 'Hapus Favorit' : 'Tambah Favorit',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFavorite ? Colors.red[400] : darkTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Download PDF button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isDownloadingPdf ? null : _downloadPdf,
                    icon: _isDownloadingPdf
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text(
                      _isDownloadingPdf ? 'Memproses...' : 'Unduh PDF',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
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
              ],
            ),

            const SizedBox(height: 16),
          ],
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
        border: Border.all(color: const Color(0xFFB2DFDB), width: 1.5),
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
