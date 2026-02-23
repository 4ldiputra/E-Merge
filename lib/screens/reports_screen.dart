import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _startDate = DateTime(2024, 1, 1);
  DateTime _endDate = DateTime(2026, 12, 31);

  int _totalPatients = 0;
  int _patientsDirawat = 0;
  int _patientsSembuh = 0;
  Map<String, int> _triageStats = {
    'Merah': 0,
    'Kuning': 0,
    'Hijau': 0,
    'Hitam': 0,
  };
  bool _isLoading = true;

  static const _teal = Color(0xFF4DB8AC);

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);

    final total = await DatabaseHelper.instance.getTotalPatients(_startDate, _endDate);
    final triageStats = await DatabaseHelper.instance.getTriageStatistics(_startDate, _endDate);

    setState(() {
      _totalPatients = total;
      _triageStats = triageStats;
      _patientsDirawat = (triageStats['Kuning'] ?? 0) + (triageStats['Merah'] ?? 0);
      _patientsSembuh = (triageStats['Hijau'] ?? 0);
      _isLoading = false;
    });
  }

  Future<void> _selectDateRange() async {
    final result = await showDialog<DateTimeRange>(
      context: context,
      builder: (context) => _DateRangeDialog(
        initialStart: _startDate,
        initialEnd: _endDate,
      ),
    );

    if (result != null) {
      setState(() {
        _startDate = result.start;
        _endDate = result.end;
      });
      _loadStatistics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Laporan & Rekap Data',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _teal,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_teal, Colors.white],
            stops: [0.0, 0.35],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _teal))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Date Range Selector
                    GestureDetector(
                      onTap: _selectDateRange,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                            const Icon(Icons.calendar_today, size: 18, color: _teal),
                            const SizedBox(width: 10),
                            Text(
                              DateFormat('d MMM yyyy').format(_startDate),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                            ),
                            Text(
                              DateFormat('d MMM yyyy').format(_endDate),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _teal.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_calendar, size: 14, color: _teal),
                                  SizedBox(width: 4),
                                  Text('Ubah',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: _teal,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Statistics Container
                    Container(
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
                      child: Column(
                        children: [
                          _buildStatCard('Total Pasien', _totalPatients.toString(), const Color(0xFFE74C3C)),
                          const SizedBox(height: 15),
                          _buildStatCard('Pasien Dirawat', _patientsDirawat.toString(), const Color(0xFFF39C12)),
                          const SizedBox(height: 15),
                          _buildStatCard('Pasien Sembuh', _patientsSembuh.toString(), const Color(0xFF52C41A)),
                          const SizedBox(height: 30),

                          SizedBox(
                            height: 300,
                            child: PieChart(
                              PieChartData(
                                sections: _buildPieChartSections(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 60,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildLegend(),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final totalCount = _triageStats.values.fold<int>(0, (sum, count) => sum + count);
    if (totalCount == 0) {
      return [PieChartSectionData(value: 100, color: Colors.grey[300], title: '', radius: 80)];
    }
    return [
      PieChartSectionData(
        value: (_triageStats['Merah'] ?? 0).toDouble(),
        color: const Color(0xFFE74C3C),
        title: '${((_triageStats['Merah'] ?? 0) / totalCount * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        value: (_triageStats['Kuning'] ?? 0).toDouble(),
        color: const Color(0xFFF39C12),
        title: '${((_triageStats['Kuning'] ?? 0) / totalCount * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        value: (_triageStats['Hijau'] ?? 0).toDouble(),
        color: const Color(0xFF52C41A),
        title: '${((_triageStats['Hijau'] ?? 0) / totalCount * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        value: (_triageStats['Hitam'] ?? 0).toDouble(),
        color: Colors.black87,
        title: '${((_triageStats['Hitam'] ?? 0) / totalCount * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ];
  }

  Widget _buildLegend() {
    final total = _triageStats.values.fold<int>(0, (sum, count) => sum + count);
    String pct(String key) {
      if (total == 0) return '0%';
      return '${((_triageStats[key] ?? 0) / total * 100).toStringAsFixed(1)}%';
    }
    return Column(
      children: [
        _buildLegendItem('Merah (Gawat Darurat)', const Color(0xFFE74C3C), pct('Merah')),
        _buildLegendItem('Kuning (Darurat)', const Color(0xFFF39C12), pct('Kuning')),
        _buildLegendItem('Hijau (Tidak Darurat)', const Color(0xFF52C41A), pct('Hijau')),
        _buildLegendItem('Hitam (Meninggal)', Colors.black87, pct('Hitam')),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, String percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(width: 20, height: 20, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(percentage, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// CUSTOM DATE RANGE DIALOG (sama persis seperti di patient_list_screen)
// ════════════════════════════════════════════════════════════════════════════

class _DateRangeDialog extends StatefulWidget {
  final DateTime initialStart;
  final DateTime initialEnd;

  const _DateRangeDialog({required this.initialStart, required this.initialEnd});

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
      setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1));

  void _nextMonth() =>
      setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1));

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

  bool _isStart(DateTime day) => _startDate != null && _isSameDay(day, _startDate!);
  bool _isEnd(DateTime day) => _endDate != null && _isSameDay(day, _endDate!);
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_teal, Color(0xFF3A9E92)]),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih Rentang Tanggal',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _DateChip(label: 'Dari', date: _startDate, isActive: _selectingStart,
                        onTap: () => setState(() => _selectingStart = true)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward, color: Colors.white70, size: 18),
                    ),
                    _DateChip(label: 'Sampai', date: _endDate, isActive: !_selectingStart,
                        onTap: () => setState(() => _selectingStart = false)),
                  ],
                ),
              ],
            ),
          ),

          // Month Navigation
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_focusedMonth),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  style: IconButton.styleFrom(
                    foregroundColor: _teal,
                    backgroundColor: _teal.withOpacity(0.08),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),

          // Day Labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                  .map((d) => Expanded(
                        child: Text(d,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[600])),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),

          // Calendar Grid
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
                final day = DateTime(_focusedMonth.year, _focusedMonth.month, index - firstWeekday + 1);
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
                    decoration: BoxDecoration(color: bgColor, borderRadius: radius),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                        fontWeight: (isStart || isEnd) ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Footer Buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _teal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Batal', style: TextStyle(color: _teal)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_startDate != null && _endDate != null)
                        ? () => Navigator.pop(context, DateTimeRange(start: _startDate!, end: _endDate!))
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text('Simpan',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  const _DateChip({required this.label, required this.date, required this.isActive, required this.onTap});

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
          border: isActive ? Border.all(color: Colors.white, width: 2) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: isActive ? const Color(0xFF4DB8AC) : Colors.white70,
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