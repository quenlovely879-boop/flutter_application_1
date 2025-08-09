import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class ReportingPage extends StatefulWidget {
  const ReportingPage({Key? key}) : super(key: key);

  @override
  State<ReportingPage> createState() => _ReportingPageState();
}

class _ReportingPageState extends State<ReportingPage> {
  List<Map<String, dynamic>> _riwayat = [];
  List<Map<String, dynamic>> _filtered = [];
  final TextEditingController _searchController = TextEditingController();
  DateTimeRange? _selectedRange;
  String _periode = 'Harian';

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
    _searchController.addListener(_onSearch);
    _selectedRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 0)),
      end: DateTime.now(),
    );
  }

  Future<void> _loadRiwayat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('riwayat_transaksi');
    if (data != null) {
      setState(() {
        _riwayat = data
            .map((e) => json.decode(e) as Map<String, dynamic>)
            .toList();
        _applyFilter();
      });
    }
  }

  void _applyFilter() {
    List<Map<String, dynamic>> filtered = List.from(_riwayat);
    if (_selectedRange != null) {
      filtered = filtered.where((nota) {
        final waktu = nota['waktu'] ?? '';
        if (waktu.isEmpty) return false;
        final tgl = DateTime.tryParse(waktu);
        if (tgl == null) return false;
        return tgl.isAfter(
              _selectedRange!.start.subtract(const Duration(days: 1)),
            ) &&
            tgl.isBefore(_selectedRange!.end.add(const Duration(days: 1)));
      }).toList();
    }
    _filtered = filtered;
    _onSearch();
  }

  void _onSearch() {
    String q = _searchController.text.toLowerCase();
    setState(() {
      if (q.isEmpty) {
        // Sudah difilter oleh _applyFilter
      } else {
        _filtered = _filtered.where((nota) {
          final member = (nota['idMember'] ?? '').toString().toLowerCase();
          final nama = (nota['namaMember'] ?? '').toString().toLowerCase();
          final noHp = (nota['noHpMember'] ?? '').toString().toLowerCase();
          final waktu = (nota['waktu'] ?? '').toString().toLowerCase();
          final barang = ((nota['barang'] as List?) ?? [])
              .map((b) => (b['nama'] ?? '').toString().toLowerCase())
              .join(' ');
          return member.contains(q) ||
              nama.contains(q) ||
              noHp.contains(q) ||
              waktu.contains(q) ||
              barang.contains(q);
        }).toList();
      }
    });
  }

  Future<void> _selectDateRange() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Pilih Rentang Tanggal',
      locale: const Locale('id'),
    );
    if (picked != null) {
      setState(() {
        _selectedRange = picked;
        _applyFilter();
      });
    }
  }

  void _changePeriode(String? val) {
    if (val == null) return;
    setState(() {
      _periode = val;
      if (_periode == 'Harian') {
        _selectedRange = DateTimeRange(
          start: DateTime.now(),
          end: DateTime.now(),
        );
      } else if (_periode == 'Mingguan') {
        final now = DateTime.now();
        final start = now.subtract(Duration(days: now.weekday - 1));
        final end = start.add(const Duration(days: 6));
        _selectedRange = DateTimeRange(start: start, end: end);
      } else if (_periode == 'Bulanan') {
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 0);
        _selectedRange = DateTimeRange(start: start, end: end);
      }
      _applyFilter();
    });
  }

  String formatRupiah(dynamic value) {
    if (value == null) return 'Rp 0';
    int nominal;
    if (value is int) {
      nominal = value;
    } else if (value is String) {
      nominal = int.tryParse(value.replaceAll('.', '')) ?? 0;
    } else {
      nominal = 0;
    }
    final str = nominal.toString().replaceAll(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      '.',
    );
    return 'Rp $str';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Summary
    int totalTransaksi = _filtered.length;
    int totalBarang = 0;
    int totalMember = _filtered
        .map((e) => e['idMember'] ?? '')
        .where((id) => id.toString().isNotEmpty)
        .toSet()
        .length;
    int totalOmzet = 0;
    for (var nota in _filtered) {
      totalOmzet +=
          int.tryParse(nota['total'].toString().replaceAll('.', '')) ?? 0;
      for (var item in (nota['barang'] as List)) {
        totalBarang += int.tryParse(item['qty'].toString()) ?? 0;
      }
    }
    String periodeLabel = '';
    if (_selectedRange != null) {
      final df = DateFormat('dd MMM yyyy');
      periodeLabel =
          '${df.format(_selectedRange!.start)} - ${df.format(_selectedRange!.end)}';
    } else {
      periodeLabel = '-';
    }
    // Ambil semua tanggal transaksi unik dalam range
    final df = DateFormat('dd MMM yyyy');
    final tanggalTransaksi =
        _filtered
            .map((nota) => nota['waktu'])
            .where((w) => w != null && w.toString().isNotEmpty)
            .map((w) => DateTime.tryParse(w))
            .where((tgl) => tgl != null)
            .map((tgl) => df.format(tgl!))
            .toSet()
            .toList()
          ..sort((a, b) => a.compareTo(b));

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF80AB),
        elevation: 0,
        title: const Text(
          'Reporting',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _periode,
                    items: const [
                      DropdownMenuItem(value: 'Harian', child: Text('Harian')),
                      DropdownMenuItem(
                        value: 'Mingguan',
                        child: Text('Mingguan'),
                      ),
                      DropdownMenuItem(
                        value: 'Bulanan',
                        child: Text('Bulanan'),
                      ),
                    ],
                    onChanged: _changePeriode,
                    decoration: const InputDecoration(
                      labelText: 'Periode',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB2C7F7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _selectDateRange,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Kalender'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Periode: $periodeLabel',
              style: const TextStyle(
                color: Color(0xFF2196F3),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (tanggalTransaksi.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Tanggal ada transaksi:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD50060),
                ),
              ),
              Wrap(
                spacing: 8,
                children: tanggalTransaksi
                    .map(
                      (tgl) => Chip(
                        label: Text(
                          tgl,
                          style: const TextStyle(color: Color(0xFF2196F3)),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.8,
              children: [
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Transaksi',
                          style: TextStyle(
                            color: Color(0xFFD50060),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalTransaksi',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Barang Terjual',
                          style: TextStyle(
                            color: Color(0xFFD50060),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalBarang',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Member',
                          style: TextStyle(
                            color: Color(0xFFD50060),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalMember',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Omzet',
                          style: TextStyle(
                            color: Color(0xFFD50060),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah(totalOmzet),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Cari member, tanggal, barang, dll',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada data',
                        style: TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _filtered.length,
                      separatorBuilder: (context, i) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final nota = _filtered[index];
                        return Card(
                          color: Colors.pink[50],
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            title: Text(
                              'Total: ${formatRupiah(nota['total'])}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD50060),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Waktu: ${nota['waktu']?.toString().replaceFirst('T', ' ').substring(0, 19) ?? ''}',
                                  style: const TextStyle(
                                    color: Color(0xFF2196F3),
                                  ),
                                ),
                                if ((nota['idMember'] ?? '').isNotEmpty)
                                  Text(
                                    'Member: ${nota['idMember']} | ${nota['namaMember'] ?? ''} | ${nota['noHpMember'] ?? ''}',
                                    style: const TextStyle(
                                      color: Color(0xFF2196F3),
                                    ),
                                  ),
                                Text(
                                  'Metode: ${nota['metode']}',
                                  style: const TextStyle(
                                    color: Color(0xFF2196F3),
                                  ),
                                ),
                                const Text(
                                  'Barang:',
                                  style: TextStyle(
                                    color: Color(0xFFD50060),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                ...((nota['barang'] as List)
                                    .map(
                                      (item) => Text(
                                        '- ${item['nama']} (x${item['qty']}) : ${formatRupiah(item['harga'])}',
                                        style: const TextStyle(
                                          color: Color(0xFF2196F3),
                                        ),
                                      ),
                                    )
                                    .toList()),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
