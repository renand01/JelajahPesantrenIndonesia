import 'package:flutter/material.dart';
import '../models/provinsi.dart';
import '../models/kabupaten.dart';
import '../services/api_service.dart';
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
    const Color darkTeal = Color(0xFF1D4F60);
    const Color lightMint = Color(0xFFC4E6C3);

    return Scaffold(
      appBar: AppBar(
        title: Text('Kab/Kota (${widget.provinsi.nama})', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Kabupaten/Kota...',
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
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredKabupaten.length,
                  itemBuilder: (context, index) {
                    final kab = _filteredKabupaten[index];
                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: lightMint,
                          child: Icon(Icons.location_city, color: darkTeal),
                        ),
                        title: Text(
                          kab.nama,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: darkTeal),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: darkTeal),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PesantrenPage(kabupaten: kab),
                            ),
                          );
                        },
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