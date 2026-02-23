import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../model/patient_model.dart';
import '../model/medical_record.dart';

class EditPatientScreen extends StatefulWidget {
  final Patient patient;

  const EditPatientScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends State<EditPatientScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSaving = false;

  // ── Patient form controllers ───────────────────────────────────────────────
  late TextEditingController _namaCtrl;
  late TextEditingController _usiaCtrl;
  late TextEditingController _lokasiCtrl;
  late TextEditingController _waktuCtrl;
  late TextEditingController _pengantarCtrl;
  String? _jenisKelamin;

  // ── Medical record state ───────────────────────────────────────────────────
  List<MedicalRecord> _medicalRecords = [];
  bool _isLoadingRecords = true;

  static const _teal = Color(0xFF4DB8AC);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Init patient fields
    _namaCtrl = TextEditingController(text: widget.patient.nama);
    _usiaCtrl =
        TextEditingController(text: widget.patient.usia.toString());
    _lokasiCtrl = TextEditingController(
        text: widget.patient.lokasiDitemukan ?? '');
    _waktuCtrl =
        TextEditingController(text: widget.patient.waktuDitemukan ?? '');
    _pengantarCtrl = TextEditingController(
        text: widget.patient.identitasPengantar ?? '');
    _jenisKelamin = widget.patient.jenisKelamin.isEmpty
        ? null
        : widget.patient.jenisKelamin;

    _loadRecords();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _namaCtrl.dispose();
    _usiaCtrl.dispose();
    _lokasiCtrl.dispose();
    _waktuCtrl.dispose();
    _pengantarCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final records = await DatabaseHelper.instance
        .getMedicalRecordsByPatient(widget.patient.id!);
    setState(() {
      _medicalRecords = records;
      _isLoadingRecords = false;
    });
  }

  // ── Save patient data ──────────────────────────────────────────────────────
  Future<void> _savePatient() async {
    if (_namaCtrl.text.trim().isEmpty) {
      _showSnack('Nama tidak boleh kosong', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    final updated = Patient(
      id: widget.patient.id,
      rmNumber: widget.patient.rmNumber,
      nama: _namaCtrl.text.trim(),
      usia: int.tryParse(_usiaCtrl.text) ?? widget.patient.usia,
      jenisKelamin: _jenisKelamin ?? widget.patient.jenisKelamin,
      lokasiDitemukan:
          _lokasiCtrl.text.isEmpty ? null : _lokasiCtrl.text.trim(),
      waktuDitemukan:
          _waktuCtrl.text.isEmpty ? null : _waktuCtrl.text.trim(),
      identitasPengantar:
          _pengantarCtrl.text.isEmpty ? null : _pengantarCtrl.text.trim(),
      createdAt: widget.patient.createdAt,
    );

    await DatabaseHelper.instance.updatePatient(updated);
    setState(() => _isSaving = false);
    _showSnack('Data pasien berhasil disimpan');
  }

  // ── Edit medical record dialog ─────────────────────────────────────────────
  Future<void> _editRecord(MedicalRecord record) async {
    final triageCtrl = TextEditingController(text: record.triage);
    final diagnosisCtrl = TextEditingController(text: record.diagnosis);
    final petugasCtrl = TextEditingController(text: record.petugas);
    final anamnesaCtrl =
        TextEditingController(text: record.anamnesa ?? '');
    String selectedTriage = record.triage;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Rekam Medis',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Triage
                const Text('Triage',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: ['Merah', 'Kuning', 'Hijau', 'Hitam']
                      .map((t) => ChoiceChip(
                            label: Text(t),
                            selected: selectedTriage == t,
                            selectedColor: _triageColor(t),
                            labelStyle: TextStyle(
                              color: selectedTriage == t
                                  ? Colors.white
                                  : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => setStateDialog(
                                () => selectedTriage = t),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                _dialogField('Diagnosis', diagnosisCtrl),
                const SizedBox(height: 10),
                _dialogField('Petugas', petugasCtrl),
                const SizedBox(height: 10),
                _dialogField('Anamnesa', anamnesaCtrl, maxLines: 3),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child:
                  const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Simpan',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final updatedRecord = MedicalRecord(
        id: record.id,
        patientId: record.patientId,
        triage: selectedTriage,
        diagnosis: diagnosisCtrl.text.trim(),
        petugas: petugasCtrl.text.trim(),
        anamnesa:
            anamnesaCtrl.text.isEmpty ? null : anamnesaCtrl.text.trim(),
        fotoPath: record.fotoPath,
        createdAt: record.createdAt,
      );
      await DatabaseHelper.instance.updateMedicalRecord(updatedRecord);
      _loadRecords();
      _showSnack('Rekam medis berhasil diperbarui');
    }

    triageCtrl.dispose();
    diagnosisCtrl.dispose();
    petugasCtrl.dispose();
    anamnesaCtrl.dispose();
  }

  // ── Delete medical record ──────────────────────────────────────────────────
  Future<void> _deleteRecord(MedicalRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Rekam Medis'),
          ],
        ),
        content: const Text(
            'Rekam medis ini akan dihapus permanen. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deleteMedicalRecord(record.id!);
      _loadRecords();
      _showSnack('Rekam medis dihapus');
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red[400] : _teal,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Color _triageColor(String triage) {
    switch (triage.toLowerCase()) {
      case 'merah':
        return Colors.red;
      case 'kuning':
        return Colors.yellow[700]!;
      case 'hijau':
        return Colors.green;
      case 'hitam':
        return Colors.black87;
      default:
        return Colors.grey;
    }
  }

  Widget _dialogField(String label, TextEditingController ctrl,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!)),
          ),
        ),
      ],
    );
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit — ${widget.patient.rmNumber}',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _teal,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Done button
          TextButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.check, color: Colors.white, size: 18),
            label: const Text('Selesai',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.person, size: 18), text: 'Data Pasien'),
            Tab(
                icon: Icon(Icons.medical_services, size: 18),
                text: 'Rekam Medis'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPatientTab(),
          _buildRecordsTab(),
        ],
      ),
    );
  }

  // ── Tab 1: Data Pasien ─────────────────────────────────────────────────────
  Widget _buildPatientTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // No. RM (read-only)
          _sectionLabel('No. Rekam Medis'),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(widget.patient.rmNumber,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black54)),
          ),
          const SizedBox(height: 16),

          _sectionLabel('Nama Pasien'),
          _buildTextField(_namaCtrl, 'Masukkan nama pasien'),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('Usia'),
                    _buildTextField(_usiaCtrl, 'Usia',
                        inputType: TextInputType.number),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('Jenis Kelamin'),
                    _buildDropdown(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _sectionLabel('Lokasi Ditemukan'),
          _buildTextField(_lokasiCtrl, 'Opsional'),
          const SizedBox(height: 16),

          _sectionLabel('Waktu Ditemukan'),
          _buildTextField(_waktuCtrl, 'Opsional'),
          const SizedBox(height: 16),

          _sectionLabel('Identitas Pengantar'),
          _buildTextField(_pengantarCtrl, 'Opsional'),
          const SizedBox(height: 28),

          // Save button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _savePatient,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save, color: Colors.white),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan Data Pasien',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 2: Rekam Medis ─────────────────────────────────────────────────────
  Widget _buildRecordsTab() {
    if (_isLoadingRecords) {
      return const Center(
          child: CircularProgressIndicator(color: _teal));
    }

    if (_medicalRecords.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services_outlined,
                size: 64, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('Belum ada rekam medis',
                style: TextStyle(color: Colors.grey[500], fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _medicalRecords.length,
      itemBuilder: (context, index) {
        final record = _medicalRecords[index];
        final color = _triageColor(record.triage);
        final date = DateTime.parse(record.createdAt);
        final dateStr =
            '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(11),
                    topRight: Radius.circular(11),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(record.triage,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Text(dateStr,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[600])),
                    const Spacer(),
                    // Edit icon
                    IconButton(
                      onPressed: () => _editRecord(record),
                      icon: const Icon(Icons.edit, size: 18,
                          color: Color(0xFF4A90E2)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Edit',
                    ),
                    const SizedBox(width: 12),
                    // Delete icon
                    IconButton(
                      onPressed: () => _deleteRecord(record),
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Colors.red),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Hapus',
                    ),
                  ],
                ),
              ),

              // Body
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _recordRow('Diagnosis', record.diagnosis),
                    _recordRow('Petugas', record.petugas),
                    if (record.anamnesa != null &&
                        record.anamnesa!.isNotEmpty)
                      _recordRow('Anamnesa', record.anamnesa!),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black87)),
      );

  Widget _buildTextField(TextEditingController ctrl, String hint,
      {TextInputType inputType = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: inputType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _teal, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: _jenisKelamin,
      hint: Text('Pilih', style: TextStyle(color: Colors.grey[400])),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      items: ['Laki-laki', 'Perempuan']
          .map((v) => DropdownMenuItem(value: v, child: Text(v)))
          .toList(),
      onChanged: (v) => setState(() => _jenisKelamin = v),
    );
  }

  Widget _recordRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          const Text(': ', style: TextStyle(fontSize: 13)),
          Expanded(
              child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}