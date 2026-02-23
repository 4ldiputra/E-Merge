import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../model/patient_model.dart';
import '../model/medical_record.dart';
import 'patient_detail_screen.dart';
import 'edit_patient_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({Key? key}) : super(key: key);

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  List<Patient> _patients = [];
  List<Patient> _filteredPatients = [];
  Map<int, MedicalRecord?> _patientRecords = {};
  final _searchController = TextEditingController();
  DateTime _startDate = DateTime(2025, 4, 1);
  DateTime _endDate = DateTime(2026, 4, 30);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);

    final patients = await DatabaseHelper.instance.getPatientsByDateRange(
      _startDate,
      _endDate,
    );

    Map<int, MedicalRecord?> records = {};
    for (var patient in patients) {
      final patientRecords =
          await DatabaseHelper.instance.getMedicalRecordsByPatient(patient.id!);
      records[patient.id!] =
          patientRecords.isNotEmpty ? patientRecords.first : null;
    }

    setState(() {
      _patients = patients;
      _filteredPatients = patients;
      _patientRecords = records;
      _isLoading = false;
    });
  }

  void _filterPatients(String query) {
    setState(() {
      _filteredPatients = query.isEmpty
          ? _patients
          : _patients.where((p) {
              return p.rmNumber.toLowerCase().contains(query.toLowerCase()) ||
                  p.nama.toLowerCase().contains(query.toLowerCase());
            }).toList();
    });
  }

  // ─── CUSTOM DATE RANGE PICKER ──────────────────────────────────────────────
  Future<void> _selectDateRange() async {
    DateTime tempStart = _startDate;
    DateTime tempEnd = _endDate;

    final result = await showDialog<DateTimeRange>(
      context: context,
      builder: (context) => _DateRangeDialog(
        initialStart: tempStart,
        initialEnd: tempEnd,
      ),
    );

    if (result != null) {
      setState(() {
        _startDate = result.start;
        _endDate = result.end;
      });
      _loadPatients();
    }
  }

  // ─── VIEW DETAIL ───────────────────────────────────────────────────────────
  void _viewDetail(Patient patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDetailScreen(patient: patient),
      ),
    );
  }

  // ─── EDIT PATIENT ──────────────────────────────────────────────────────────
  Future<void> _editPatient(Patient patient) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPatientScreen(patient: patient),
      ),
    );
    if (result == true) _loadPatients();
  }

  // ─── DELETE PATIENT ────────────────────────────────────────────────────────
  Future<void> _deletePatient(Patient patient) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Hapus Pasien'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Apakah Anda yakin ingin menghapus data pasien ini?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No. RM: ${patient.rmNumber}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Nama: ${patient.nama.isEmpty ? '-' : patient.nama}'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Data yang dihapus tidak dapat dikembalikan.',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child:
                const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deletePatient(patient.id!);
      _loadPatients();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Data pasien berhasil dihapus'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  Color _getTriageColor(String? triage) {
    if (triage == null) return Colors.grey;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Input Rekam Medis IGD',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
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
        child: Column(
          children: [
            // ── Search & Filter ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                children: [
                  // Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _filterPatients,
                          decoration: InputDecoration(
                            hintText: 'ID Pasien / Nama Pasien',
                            prefixIcon: const Icon(Icons.search,
                                color: Color(0xFF4DB8AC)),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () =>
                            _filterPatients(_searchController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text('Cari',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Date Range Selector
                  GestureDetector(
                    onTap: _selectDateRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 18, color: Color(0xFF4DB8AC)),
                          const SizedBox(width: 10),
                          Text(
                            DateFormat('d MMM yyyy').format(_startDate),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.arrow_forward,
                                size: 16, color: Colors.grey),
                          ),
                          Text(
                            DateFormat('d MMM yyyy').format(_endDate),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4DB8AC).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.edit_calendar,
                                    size: 14, color: Color(0xFF4DB8AC)),
                                SizedBox(width: 4),
                                Text('Ubah',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4DB8AC),
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Table Header ─────────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3A9E92), Color(0xFF2E7A8F)],
                ),
              ),
              child: Row(
                children: const [
                  Expanded(
                      flex: 2,
                      child: Text('No. RM',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13))),
                  Expanded(
                      flex: 3,
                      child: Text('Nama',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13))),
                  Expanded(
                      flex: 2,
                      child: Text('J. Kelamin',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13))),
                  Expanded(
                      flex: 2,
                      child: Text('Triage',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13))),
                  SizedBox(
                      width: 60,
                      child: Text('Aksi',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                          textAlign: TextAlign.center)),
                ],
              ),
            ),

            // ── Patient List ──────────────────────────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF4DB8AC)))
                  : _filteredPatients.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search,
                                  size: 64, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text('Tidak ada data pasien',
                                  style: TextStyle(
                                      color: Colors.grey[500], fontSize: 15)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredPatients.length,
                          itemBuilder: (context, index) {
                            final patient = _filteredPatients[index];
                            final record = _patientRecords[patient.id];
                            return _buildPatientRow(patient, record, index);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientRow(Patient patient, MedicalRecord? record, int index) {
    final triageColor = _getTriageColor(record?.triage);
    final triageText = record?.triage ?? '-';
    final isEven = index % 2 == 0;

    return InkWell(
      onTap: () => _viewDetail(patient),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isEven ? Colors.white : Colors.grey[50],
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(patient.rmNumber,
                  style: const TextStyle(fontSize: 13)),
            ),
            Expanded(
              flex: 3,
              child: Text(
                patient.nama.isEmpty ? '-' : patient.nama,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                patient.jenisKelamin.isEmpty ? '-' : patient.jenisKelamin,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: triageColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  triageText,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // ── Action Buttons ────────────────────────────────────────────
            SizedBox(
              width: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Edit
                  GestureDetector(
                    onTap: () => _editPatient(patient),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A90E2).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.edit,
                          size: 15, color: Color(0xFF4A90E2)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Delete
                  GestureDetector(
                    onTap: () => _deletePatient(patient),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.delete_outline,
                          size: 15, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// CUSTOM DATE RANGE DIALOG
// ════════════════════════════════════════════════════════════════════════════

class _DateRangeDialog extends StatefulWidget {
  final DateTime initialStart;
  final DateTime initialEnd;

  const _DateRangeDialog(
      {required this.initialStart, required this.initialEnd});

  @override
  State<_DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<_DateRangeDialog> {
  late DateTime _focusedMonth;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _selectingStart = true;

  static const _teal = Color(0xFF4DB8AC);

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStart;
    _endDate = widget.initialEnd;
    _focusedMonth = DateTime(widget.initialStart.year, widget.initialStart.month);
  }

  void _previousMonth() =>
      setState(() => _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month - 1));

  void _nextMonth() =>
      setState(() => _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + 1));

  void _onDayTap(DateTime day) {
    setState(() {
      if (_selectingStart) {
        _startDate = day;
        _endDate = null;
        _selectingStart = false;
      } else {
        if (day.isBefore(_startDate!)) {
          _endDate = _startDate;
          _startDate = day;
        } else {
          _endDate = day;
        }
        _selectingStart = true;
      }
    });
  }

  bool _isInRange(DateTime day) {
    if (_startDate == null || _endDate == null) return false;
    return day.isAfter(_startDate!) && day.isBefore(_endDate!);
  }

  bool _isStart(DateTime day) =>
      _startDate != null && _isSameDay(day, _startDate!);
  bool _isEnd(DateTime day) =>
      _endDate != null && _isSameDay(day, _endDate!);
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ───────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_teal, Color(0xFF3A9E92)],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih Rentang Tanggal',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _DateChip(
                      label: 'Dari',
                      date: _startDate,
                      isActive: _selectingStart,
                      onTap: () =>
                          setState(() => _selectingStart = true),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward,
                          color: Colors.white70, size: 18),
                    ),
                    _DateChip(
                      label: 'Sampai',
                      date: _endDate,
                      isActive: !_selectingStart,
                      onTap: () =>
                          setState(() => _selectingStart = false),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Month Navigation ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: const Icon(Icons.chevron_left),
                  style: IconButton.styleFrom(
                    foregroundColor: _teal,
                    backgroundColor: _teal.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_focusedMonth),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  style: IconButton.styleFrom(
                    foregroundColor: _teal,
                    backgroundColor: _teal.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),

          // ── Day Labels ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                  .map((d) => Expanded(
                        child: Text(d,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600])),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),

          // ── Calendar Grid ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 0,
                childAspectRatio: 1.1,
              ),
              itemCount: firstWeekday + daysInMonth,
              itemBuilder: (context, index) {
                if (index < firstWeekday) return const SizedBox();
                final day = DateTime(
                    _focusedMonth.year, _focusedMonth.month, index - firstWeekday + 1);
                final isStart = _isStart(day);
                final isEnd = _isEnd(day);
                final inRange = _isInRange(day);

                Color? bgColor;
                Color textColor = Colors.black87;
                BorderRadius radius = BorderRadius.circular(6);

                if (isStart || isEnd) {
                  bgColor = _teal;
                  textColor = Colors.white;
                  radius = BorderRadius.circular(8);
                } else if (inRange) {
                  bgColor = _teal.withOpacity(0.15);
                }

                return GestureDetector(
                  onTap: () => _onDayTap(day),
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: radius,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                        fontWeight: (isStart || isEnd)
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Footer Buttons ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _teal),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(color: _teal)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_startDate != null && _endDate != null)
                        ? () => Navigator.pop(
                            context,
                            DateTimeRange(
                                start: _startDate!, end: _endDate!))
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text('Simpan',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final DateTime? date;
  final bool isActive;
  final VoidCallback onTap;

  const _DateChip({
    required this.label,
    required this.date,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: Colors.white, width: 2)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: isActive
                        ? const Color(0xFF4DB8AC)
                        : Colors.white70,
                    fontWeight: FontWeight.w600)),
            Text(
              date != null ? DateFormat('d MMM yyyy').format(date!) : '—',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isActive ? const Color(0xFF4DB8AC) : Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}