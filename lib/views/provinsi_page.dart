import 'package:flutter/material.dart';
import '../models/provinsi.dart';
import '../services/api_service.dart';
import 'kabupaten_page.dart';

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

  @override
  void initState() {
    super.initState();
    _futureProvinsi = ApiService.fetchProvinsi().then((list) {
      // Urutkan data berdasarkan abjad A-Z
      list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      _allProvinsi = list;
      _filteredProvinsi = list;
      return list;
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

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF1D4F60);
    const Color lightMint = Color(0xFFC4E6C3);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Provinsi', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Provinsi...',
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
            child: FutureBuilder<List<Provinsi>>(
              future: _futureProvinsi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: darkTeal));
                } else if (snapshot.hasError) {
                  return Center(child: Text('Terjadi Kesalahan: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Data tidak ditemukan'));
                }

                if (_filteredProvinsi.isEmpty) {
                  return const Center(child: Text('Provinsi tidak ditemukan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredProvinsi.length,
                  itemBuilder: (context, index) {
                    final prov = _filteredProvinsi[index];
                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: lightMint,
                          child: Icon(Icons.map, color: darkTeal),
                        ),
                        title: Text(
                          prov.nama,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: darkTeal),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: darkTeal),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => KabupatenPage(provinsi: prov),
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