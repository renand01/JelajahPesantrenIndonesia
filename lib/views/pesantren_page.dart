import 'package:flutter/material.dart';
import '../models/kabupaten.dart';
import '../models/pesantren.dart';
import '../services/api_service.dart';
import 'detail_pesantren_page.dart';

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
        return item.nama.toLowerCase().contains(query.toLowerCase());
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
    const Color darkTeal = Color(0xFF1A6B5A);
    const Color lightMint = Color(0xFFC4E6C3);
    const Color lightGreenBg = Color(0xFFE8F5E9);
    const Color cardBorder = Color(0xFFB2DFDB);

    return Scaffold(
      backgroundColor: lightGreenBg,
      appBar: AppBar(
        backgroundColor: darkTeal,
        foregroundColor: Colors.white,
        title: Text(
          'Pesantren di ${widget.kabupaten.nama}',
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
                hintText: 'Cari Pesantren...',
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: _filteredPesantren.length,
                  itemBuilder: (context, index) {
                    final ponpes = _filteredPesantren[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetailPesantrenPage(
                                  pesantren: ponpes,
                                  namaKabupaten: widget.kabupaten.nama,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: cardBorder, width: 1.2),
                            ),
                            padding: const EdgeInsets.all(14.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2F1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.mosque_rounded,
                                    color: darkTeal,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ponpes.nama,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF263238),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: lightMint,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'NSPP: ${ponpes.nspp}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: darkTeal,
                                          ),
                                        ),
                                      ),
                                    ],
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