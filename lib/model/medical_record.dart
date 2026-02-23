class MedicalRecord {
  final int? id;
  final int patientId;
  final String triage;
  final String diagnosis;
  final String petugas;
  final String? anamnesa;
  final String? fotoPath;
  final String createdAt;

  MedicalRecord({
    this.id,
    required this.patientId,
    required this.triage,
    required this.diagnosis,
    required this.petugas,
    this.anamnesa,
    this.fotoPath,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient_id': patientId,
      'triage': triage,
      'diagnosis': diagnosis,
      'petugas': petugas,
      'anamnesa': anamnesa,
      'foto_path': fotoPath,
      'created_at': createdAt,
    };
  }

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id: json['id'] as int?,
      patientId: json['patient_id'] as int,
      triage: json['triage'] as String,
      diagnosis: json['diagnosis'] as String,
      petugas: json['petugas'] as String,
      anamnesa: json['anamnesa'] as String?,
      fotoPath: json['foto_path'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}