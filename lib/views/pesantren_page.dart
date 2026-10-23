import 'package:flutter/material.dart';
import '../models/kabupaten.dart';
import '../models/pesantren.dart';
import '../services/api_service.dart';

class PesantrenPage extends StatefulWidget {
  final Kabupaten kabupaten;
  const PesantrenPage({super.key, required this.kabupaten});

  @override
  State<PesantrenPage> createState() => _PesantrenPageState();
}

class _PesantrenPageState extends State<PesantrenPage> {
  late Future<List<Pesantren>> _futurePesantren;
  List<Pesantren> _allPesantren = [];
  List<Pesantren> _filteredPesantren = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futurePesantren = ApiService.fetchPesantren(widget.kabupaten.id).then((list) {
      // Urutkan data berdasarkan abjad nama pesantren A-Z
      list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      _allPesantren = list;
      _filteredPesantren = list;
      return list;
    });
  }

  void _filterSearch(String query) {
    setState(() {
      _filteredPesantren = _allPesantren.where((item) {
        final matchesNama = item.nama.toLowerCase().contains(query.toLowerCase());
        final matchesKyai = item.kyai.toLowerCase().contains(query.toLowerCase());
        final matchesAlamat = item.alamat.toLowerCase().contains(query.toLowerCase());
        return matchesNama || matchesKyai || matchesAlamat;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF1D4F60);
    const Color lightMint = Color(0xFFC4E6C3);

    return Scaffold(
      appBar: AppBar(
        title: Text('Pesantren di ${widget.kabupaten.nama}', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Pesantren, Kyai, Alamat...',
                prefixIcon: const Icon(Icons.search, color: darkTeal),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: lightMint, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: lightMint, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: darkTeal, width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Pesantren>>(
              future: _futurePesantren,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: darkTeal));
                } else if (snapshot.hasError) {
                  return Center(child: Text('Terjadi Kesalahan: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada data pesantren di wilayah ini'));
                }

                if (_filteredPesantren.isEmpty) {
                  return const Center(child: Text('Pesantren tidak ditemukan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: _filteredPesantren.length,
                  itemBuilder: (context, index) {
                    final ponpes = _filteredPesantren[index];
                    return Card(
                      color: Colors.white,
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: lightMint, width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ponpes.nama,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: darkTeal,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: lightMint,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'NSPP: ${ponpes.nspp}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: darkTeal),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.person, size: 16, color: darkTeal),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Pengasuh/Kyai: ${ponpes.kyai}',
                                    style: const TextStyle(color: Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on, size: 16, color: darkTeal),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Alamat: ${ponpes.alamat}',
                                    style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
                                  ),
                                ),
                              ],
                            ),
                          ],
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
}