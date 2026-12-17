import 'package:flutter/material.dart';
import '../models/provinsi.dart';
import '../models/kabupaten.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import 'pesantren_page.dart';

class KabupatenPage extends StatefulWidget {
  final Provinsi provinsi;
  const KabupatenPage({super.key, required this.provinsi});

  @override
  State<KabupatenPage> createState() => _KabupatenPageState();
}

class _KabupatenPageState extends State<KabupatenPage> {
  late Future<List<Kabupaten>> _futureKabupaten;
  List<Kabupaten> _allKabupaten = [];
  List<Kabupaten> _filteredKabupaten = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futureKabupaten = ApiService.fetchKabupaten(widget.provinsi.id).then((list) {
      // Urutkan data berdasarkan abjad A-Z
      list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      _allKabupaten = list;
      _filteredKabupaten = list;
      return list;
    });
  }

  void _filterSearch(String query) {
    setState(() {
      _filteredKabupaten = _allKabupaten
          .where((item) => item.nama.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF1A6B5A);
    const Color lightGreenBg = Color(0xFFE8F5E9);
    const Color cardBorder = Color(0xFFB2DFDB);

    return Scaffold(
      backgroundColor: lightGreenBg,
      appBar: AppBar(
        backgroundColor: darkTeal,
        foregroundColor: Colors.white,
        title: Text(
          'Kab/Kota (${widget.provinsi.nama})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Kabupaten/Kota...',
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: darkTeal, size: 22),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: cardBorder, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: cardBorder, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: darkTeal, width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Kabupaten>>(
              future: _futureKabupaten,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: darkTeal));
                } else if (snapshot.hasError) {
                  return Center(child: Text('Terjadi Kesalahan: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Data tidak ditemukan'));
                }

                if (_filteredKabupaten.isEmpty) {
                  return const Center(child: Text('Kabupaten/Kota tidak ditemukan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: _filteredKabupaten.length,
                  itemBuilder: (context, index) {
                    final kab = _filteredKabupaten[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            LocalStorageService.addHistory(
                              type: 'kabupaten',
                              nama: kab.nama,
                              detail: 'Provinsi ${widget.provinsi.nama}',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PesantrenPage(kabupaten: kab),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2F1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.location_city_rounded,
                                    color: darkTeal,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    kab.nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: Color(0xFF263238),
                                    ),
                                  ),
                                ),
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
}