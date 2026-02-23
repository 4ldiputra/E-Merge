class Patient {
  final int? id;
  final String rmNumber;
  final String nama;
  final int usia;
  final String jenisKelamin;
  final String? perkiraanUmur;
  final String? lokasiDitemukan;
  final String? waktuDitemukan;
  final String? identitasPengantar;
  final String createdAt;

  Patient({
    this.id,
    required this.rmNumber,
    required this.nama,
    required this.usia,
    required this.jenisKelamin,
    this.perkiraanUmur,
    this.lokasiDitemukan,
    this.waktuDitemukan,
    this.identitasPengantar,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rm_number': rmNumber,
      'nama': nama,
      'usia': usia,
      'jenis_kelamin': jenisKelamin,
      'perkiraan_umur': perkiraanUmur,
      'lokasi_ditemukan': lokasiDitemukan,
      'waktu_ditemukan': waktuDitemukan,
      'identitas_pengantar': identitasPengantar,
      'created_at': createdAt,
    };
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as int?,
      rmNumber: json['rm_number'] as String,
      nama: json['nama'] as String,
      usia: json['usia'] as int,
      jenisKelamin: json['jenis_kelamin'] as String,
      perkiraanUmur: json['perkiraan_umur'] as String?,
      lokasiDitemukan: json['lokasi_ditemukan'] as String?,
      waktuDitemukan: json['waktu_ditemukan'] as String?,
      identitasPengantar: json['identitas_pengantar'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}