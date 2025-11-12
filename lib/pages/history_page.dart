import 'package:flutter/material.dart';
import '../services/attendance_service.dart';
import '../widgets/history_card.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final AttendanceService _attendanceService = AttendanceService();
  Map<String, List<dynamic>> _grouped = {};
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await _attendanceService.getHistory();
      final data = res.data as List<dynamic>? ?? [];

      // group by date
      Map<String, List<dynamic>> grouped = {};
      for (var e in data) {
        String date = e['date'] ?? '';
        if (!grouped.containsKey(date)) grouped[date] = [];
        grouped[date]!.add(e);
      }

      setState(() {
        _grouped = grouped;
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat history: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(child: Text(_error));
    }

    if (_grouped.isEmpty) {
      return const Center(child: Text('Belum ada riwayat kehadiran'));
    }

    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _grouped.entries.length,
        itemBuilder: (context, index) {
          final entry = _grouped.entries.elementAt(index);
          return HistoryCard(date: entry.key, items: entry.value);
        },
      ),
    );
  }
}
