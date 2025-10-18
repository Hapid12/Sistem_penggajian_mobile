class Karyawan {
  final int? id;
  final String nama;
  final String jabatan;
  final int gajiPokok;
  final int tunjangan;
  final int potongan;
  final int totalGaji;

  Karyawan({
    this.id,
    required this.nama,
    required this.jabatan,
    required this.gajiPokok,
    required this.tunjangan,
    required this.potongan,
    required this.totalGaji,
  });

  // Convert dari objek ke Map (untuk database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'jabatan': jabatan,
      'gajiPokok': gajiPokok,
      'tunjangan': tunjangan,
      'potongan': potongan,
      'totalGaji': totalGaji,
    };
  }

  // Convert dari Map ke objek (untuk ambil data dari database)
  factory Karyawan.fromMap(Map<String, dynamic> map) {
    return Karyawan(
      id: map['id'],
      nama: map['nama'],
      jabatan: map['jabatan'],
      gajiPokok: map['gajiPokok'],
      tunjangan: map['tunjangan'],
      potongan: map['potongan'],
      totalGaji: map['totalGaji'],
    );
  }
}
