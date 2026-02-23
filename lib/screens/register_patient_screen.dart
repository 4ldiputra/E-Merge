import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/patient_model.dart';

class RegisterPatientScreen extends StatefulWidget {
  const RegisterPatientScreen({Key? key}) : super(key: key);

  @override
  State<RegisterPatientScreen> createState() => _RegisterPatientScreenState();
}

class _RegisterPatientScreenState extends State<RegisterPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _jenisKelaminController = TextEditingController();
  final _perkiraanUmurController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _waktuController = TextEditingController();
  final _pengantarController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _jenisKelaminController.dispose();
    _perkiraanUmurController.dispose();
    _lokasiController.dispose();
    _waktuController.dispose();
    _pengantarController.dispose();
    super.dispose();
  }

  Future<void> _savePatient() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Generate RM number
      final patients = await DatabaseHelper.instance.getAllPatients();
      final nextNumber = patients.length + 1;
      final rmNumber = '${nextNumber.toString().padLeft(2, '0')}.XX.XX';

      final patient = Patient(
        rmNumber: rmNumber,
        nama: _namaController.text,
        usia: int.tryParse(_perkiraanUmurController.text) ?? 0,
        jenisKelamin: _jenisKelaminController.text,
        perkiraanUmur: _perkiraanUmurController.text,
        lokasiDitemukan: _lokasiController.text,
        waktuDitemukan: _waktuController.text,
        identitasPengantar: _pengantarController.text,
        createdAt: DateTime.now().toIso8601String(),
      );

      await DatabaseHelper.instance.createPatient(patient);

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pasien berhasil didaftarkan dengan No. RM: $rmNumber'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Pasien Bencana'),
        backgroundColor: const Color(0xFF4DB8AC),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4DB8AC),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No. Triage',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Nama Pasien
                  _buildTextField(
                    controller: _namaController,
                    label: 'Nama Pasien',
                    hint: 'Nama Pasien',
                  ),
                  const SizedBox(height: 15),

                  // Jenis Kelamin
                  _buildTextField(
                    controller: _jenisKelaminController,
                    label: 'Jenis Kelamin',
                    hint: 'Jenis Kelamin',
                  ),
                  const SizedBox(height: 15),

                  // Perkiraan Umur
                  _buildTextField(
                    controller: _perkiraanUmurController,
                    label: 'Perkiraan Umur',
                    hint: 'Perkiraan Umur',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 15),

                  // Lokasi Ditemukan
                  _buildTextField(
                    controller: _lokasiController,
                    label: 'Lokasi Ditemukan',
                    hint: 'Lokasi Ditemukan',
                  ),
                  const SizedBox(height: 15),

                  // Waktu Ditemukan
                  _buildTextField(
                    controller: _waktuController,
                    label: 'Waktu Ditemukan',
                    hint: 'Waktu Ditemukan',
                  ),
                  const SizedBox(height: 15),

                  // Identitas Pengantar
                  _buildTextField(
                    controller: _pengantarController,
                    label: 'Identitas Pengantar',
                    hint: 'Identitas Pengantar',
                  ),
                  const SizedBox(height: 30),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _savePatient,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4DB8AC),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
