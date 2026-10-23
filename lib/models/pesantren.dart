class Pesantren {
  final String id;
  final String nama;
  final String nspp;
  final String alamat;
  final String kyai;

  Pesantren({
    required this.id,
    required this.nama,
    required this.nspp,
    required this.alamat,
    required this.kyai,
  });

  factory Pesantren.fromJson(Map<String, dynamic> json) {
    String rawNama = json['nama'] ?? '';
    String rawKyai = json['kyai'] ?? '';

    // Ubah nama pesantren secara spesifik
    if (rawNama.contains('pondok Pesantren Al-Multazam') || rawNama == 'pondok Pesantren Al-multazam') {
      rawNama = 'Al-Multazam';
    }

    // Ubah nama kyai/pengasuh secara spesifik
    if (rawKyai == 'H. Muhammad Badri') {
      rawKyai = 'K.H Makinuddin Qomari';
    }

    return Pesantren(
      id: json['id'] ?? '',
      nama: rawNama,
      nspp: json['nspp'] ?? '',
      alamat: json['alamat'] ?? '',
      kyai: rawKyai,
    );
  }
}