import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';
import '../model/user_model.dart';
import '../model/patient_model.dart';
import '../model/medical_record.dart';

class InputMedicalRecordScreen extends StatefulWidget {
  final User currentUser;

  const InputMedicalRecordScreen({Key? key, required this.currentUser})
      : super(key: key);

  @override
  State<InputMedicalRecordScreen> createState() =>
      _InputMedicalRecordScreenState();
}

class _InputMedicalRecordScreenState extends State<InputMedicalRecordScreen> {
  Patient? _selectedPatient;
  String _selectedTriage = 'Kuning';
  String _selectedDiagnosis = 'Tibia Fraktur';
  String _selectedPetugas = 'Dr. Nanda';
  final _anamnesaController = TextEditingController();
  final _searchController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _triageOptions = [
    {'value': 'Merah',  'label': 'Merah',  'sub': 'Gawat\nDarurat', 'color': const Color(0xFFE53935)},
    {'value': 'Kuning', 'label': 'Kuning', 'sub': 'Darurat',        'color': const Color(0xFFF9A825)},
    {'value': 'Hijau',  'label': 'Hijau',  'sub': 'Tidak\nDarurat', 'color': const Color(0xFF43A047)},
    {'value': 'Hitam',  'label': 'Hitam',  'sub': 'Meninggal',      'color': const Color(0xFF212121)},
  ];

  final List<String> _diagnosisList = [
    'Tibia Fraktur', 'Femur Fraktur', 'Humerus Fraktur',
    'Vulnus Laceratum', 'Vulnus Punctum', 'Trauma Capitis',
    'Cedera Kepala Ringan', 'Cedera Kepala Sedang', 'Cedera Kepala Berat',
  ];

  @override
  void dispose() {
    _anamnesaController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (image != null) setState(() => _selectedImage = File(image.path));
  }

  Future<void> _searchPatient(String query) async {
    if (query.isEmpty) return;
    Patient? patient = query.contains('.')
        ? await DatabaseHelper.instance.getPatientByRmNumber(query)
        : await DatabaseHelper.instance.getPatientByName(query);

    if (patient != null) {
      setState(() => _selectedPatient = patient);
      _showSnack('Pasien ditemukan: ${patient.nama}', Colors.green);
    } else {
      _showSnack('Pasien tidak ditemukan', Colors.red);
    }
  }

  Future<void> _saveRecord() async {
    if (_selectedPatient == null) {
      _showSnack('Silakan pilih pasien terlebih dahulu', Colors.red);
      return;
    }
    setState(() => _isLoading = true);
    final record = MedicalRecord(
      patientId: _selectedPatient!.id!,
      triage: _selectedTriage,
      diagnosis: _selectedDiagnosis,
      petugas: _selectedPetugas,
      anamnesa: _anamnesaController.text,
      fotoPath: _selectedImage?.path,
      createdAt: DateTime.now().toIso8601String(),
    );
    await DatabaseHelper.instance.createMedicalRecord(record);
    setState(() => _isLoading = false);
    _showSnack('Rekam medis berhasil disimpan', Colors.green);
    Navigator.pop(context);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Color get _selectedTriageColor =>
      (_triageOptions.firstWhere((t) => t['value'] == _selectedTriage)['color']
          as Color);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Rekam Medis IGD',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4DB8AC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4DB8AC), Colors.white],
            stops: [0.0, 0.35],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ── Data Pasien ────────────────────────────────────────────────
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Data Pasien',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: _inputDeco('Cari No. RM atau Nama',
                                prefix: const Icon(Icons.search, color: Color(0xFF4DB8AC))),
                            onSubmitted: _searchPatient,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => _searchPatient(_searchController.text),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4DB8AC),
                            padding: const EdgeInsets.all(14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: const Icon(Icons.search, color: Colors.white),
                        ),
                      ],
                    ),
                    if (_selectedPatient != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4DB8AC).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFF4DB8AC).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor:
                                  const Color(0xFF4DB8AC).withOpacity(0.2),
                              child: const Icon(Icons.person,
                                  size: 30, color: Color(0xFF4DB8AC)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RM: ${_selectedPatient!.rmNumber}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                  Text(_selectedPatient!.nama,
                                      style: const TextStyle(
                                          color: Color(0xFF4A90E2),
                                          fontSize: 13)),
                                  Text(
                                      '${_selectedPatient!.usia} Tahun · ${_selectedPatient!.jenisKelamin}',
                                      style: TextStyle(
                                          fontSize: 11, color: Colors.grey[600])),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  setState(() => _selectedPatient = null),
                              icon: const Icon(Icons.close,
                                  size: 18, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Catatan IGD ────────────────────────────────────────────────
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header label
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF4DB8AC), Color(0xFF3A7E8F)]),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Catatan IGD',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 20),

                    // ── TRIAGE CHIP SELECTOR ─────────────────────────────────
                    const Text('Triage',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 10),
                    Row(
                      children: _triageOptions.map((t) {
                        final isSelected = _selectedTriage == t['value'];
                        final color = t['color'] as Color;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedTriage = t['value']),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? color
                                    : color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? color
                                      : color.withOpacity(0.35),
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                            color: color.withOpacity(0.35),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3))
                                      ]
                                    : [],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white : color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    t['label'],
                                    style: TextStyle(
                                      color:
                                          isSelected ? Colors.white : color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    t['sub'],
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.85)
                                          : color.withOpacity(0.75),
                                      fontSize: 9,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Badge triage terpilih
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: _selectedTriageColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: _selectedTriageColor,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Triage dipilih: $_selectedTriage',
                            style: TextStyle(
                                fontSize: 12,
                                color: _selectedTriageColor,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Diagnosis
                    const Text('Diagnosis',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedDiagnosis,
                      decoration: _dropdownDeco(),
                      items: _diagnosisList
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedDiagnosis = v!),
                    ),
                    const SizedBox(height: 14),

                    // Petugas
                    const Text('Petugas',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedPetugas,
                      decoration: _dropdownDeco(),
                      items: ['Dr. Nanda', 'Dr. Budi', 'Dr. Siti']
                          .map((p) =>
                              DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedPetugas = v!),
                    ),
                    const SizedBox(height: 14),

                    // Input Foto
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Input foto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    if (_selectedImage != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(_selectedImage!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover),
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Anamnesa
                    TextField(
                      controller: _anamnesaController,
                      maxLines: 4,
                      decoration: _inputDeco('Anamnesa'),
                    ),
                    const SizedBox(height: 20),

                    // Simpan
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveRecord,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Simpan Medis',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: child,
      );

  InputDecoration _inputDeco(String hint, {Widget? prefix}) => InputDecoration(
        hintText: hint,
        prefixIcon: prefix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: Color(0xFF4DB8AC), width: 1.5)),
      );

  InputDecoration _dropdownDeco() => InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
      );
}