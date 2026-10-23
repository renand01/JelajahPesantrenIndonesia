class Kabupaten {
  final String id;
  final String nama;

  Kabupaten({required this.id, required this.nama});

  factory Kabupaten.fromJson(Map<String, dynamic> json) {
    return Kabupaten(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
    );
  }
}