import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({Key? key}) : super(key: key);

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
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

  final TextEditingController _idMemberController = TextEditingController();
  String? _selectedMetode;
  List<Map<String, dynamic>> _keranjang = [];
  int _total = 0;
  final List<String> _metodePembayaran = ['Cash', 'E-Wallet', 'Transfer Bank'];
  List<String> _idMemberList = [];
  String? _selectedMemberNama;
  String? _selectedMemberNoHp;
  List<Map<String, dynamic>> _riwayat = [];

  Future<void> _loadMemberList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('members');
    if (data != null) {
      setState(() {
        _idMemberList = data
            .map(
              (e) => (json.decode(e) as Map<String, dynamic>)['id'].toString(),
            )
            .toList();
      });
    }
  }

  Future<void> _loadKeranjang() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('keranjang');
    if (data != null) {
      setState(() {
        _keranjang = data
            .map((e) => json.decode(e) as Map<String, dynamic>)
            .toList();
        _total = _keranjang.fold(
          0,
          (sum, item) =>
              sum +
              (int.tryParse(item['harga'] ?? '0') ?? 0) *
                  (int.tryParse(item['qty'] ?? '1') ?? 1),
        );
      });
    }
  }

  Future<void> _loadRiwayat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('riwayat_transaksi');
    if (data != null) {
      setState(() {
        _riwayat = data
            .map((e) => json.decode(e) as Map<String, dynamic>)
            .toList();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadKeranjang();
    _loadMemberList();
    _loadRiwayat();
  }
  // ...existing code...

  Future<void> _saveRiwayat(Map<String, dynamic> nota) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('riwayat_transaksi');
    List<Map<String, dynamic>> riwayat = data != null
        ? data.map((e) => json.decode(e) as Map<String, dynamic>).toList()
        : [];
    riwayat.insert(0, nota); // terbaru di atas
    await prefs.setStringList(
      'riwayat_transaksi',
      riwayat.map((e) => json.encode(e)).toList(),
    );
    setState(() {
      _riwayat = riwayat;
    });
  }

  void _prosesTransaksi() async {
    if (_keranjang.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Keranjang kosong')));
      return;
    }
    if (_selectedMetode == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih metode pembayaran')));
      return;
    }
    // Simpan transaksi ke history
    final nota = {
      'waktu': DateTime.now().toIso8601String(),
      'idMember': _idMemberController.text,
      'namaMember': _selectedMemberNama,
      'noHpMember': _selectedMemberNoHp,
      'metode': _selectedMetode,
      'barang': _keranjang,
      'total': _total,
    };
    await _saveRiwayat(nota);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('keranjang', []); // Kosongkan keranjang
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Transaksi Anda Berhasil'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nota Transaksi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_idMemberController.text.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ID Member: ${_idMemberController.text}'),
                    if (_selectedMemberNama != null)
                      Text('Nama: $_selectedMemberNama'),
                    if (_selectedMemberNoHp != null)
                      Text('No HP: $_selectedMemberNoHp'),
                  ],
                ),
              Text('Metode: $_selectedMetode'),
              const SizedBox(height: 8),
              const Text(
                'Barang:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._keranjang
                  .map(
                    (item) => Text(
                      '- ${item['nama']} (x${item['qty']}) : ${formatRupiah(item['harga'])}',
                    ),
                  )
                  .toList(),
              const SizedBox(height: 8),
              Text(
                'Total: ${formatRupiah(_total)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF80AB),
        elevation: 0,
        title: const Text(
          'Transaksi',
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
            const Text(
              'ID Member (Opsional):',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFD50060),
              ),
            ),
            DropdownButtonFormField<String>(
              value: _idMemberController.text.isEmpty
                  ? null
                  : _idMemberController.text,
              items: [
                const DropdownMenuItem<String>(
                  value: '',
                  child: Text('Tanpa Member'),
                ),
                ..._idMemberList
                    .map(
                      (id) =>
                          DropdownMenuItem<String>(value: id, child: Text(id)),
                    )
                    .toList(),
              ],
              onChanged: (v) async {
                _idMemberController.text = v ?? '';
                if (v != null && v.isNotEmpty) {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  List<String>? data = prefs.getStringList('members');
                  if (data != null) {
                    final member = data
                        .map((e) => json.decode(e) as Map<String, dynamic>)
                        .firstWhere((m) => m['id'] == v, orElse: () => {});
                    setState(() {
                      _selectedMemberNama = member['nama'] ?? '';
                      _selectedMemberNoHp = member['noHp'] ?? '';
                    });
                  }
                } else {
                  setState(() {
                    _selectedMemberNama = null;
                    _selectedMemberNoHp = null;
                  });
                }
              },
              decoration: const InputDecoration(
                hintText: 'Pilih ID Member jika ada',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Barang yang di-checkout:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFD50060),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _keranjang.isEmpty
                  ? const Center(
                      child: Text(
                        'Keranjang kosong',
                        style: TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _keranjang.length,
                      separatorBuilder: (context, i) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = _keranjang[index];
                        return Card(
                          color: Colors.pink[50],
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: item['fotoPath'] != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      File(item['fotoPath']),
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.pink[100],
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.image,
                                      color: Color(0xFFC51162),
                                    ),
                                  ),
                            title: Text(
                              item['nama'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD50060),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'ID: ${item['id']}\nHarga: ${formatRupiah(item['harga'])}\nQty: ${item['qty']}',
                                style: const TextStyle(
                                  color: Color(0xFF2196F3),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total: Rp $_total',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFFC51162),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFD50060),
              ),
            ),
            DropdownButtonFormField<String>(
              value: _selectedMetode,
              items: _metodePembayaran
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedMetode = v),
              decoration: const InputDecoration(border: OutlineInputBorder()),
              hint: const Text('Pilih metode pembayaran'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF80AB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                onPressed: _prosesTransaksi,
                child: const Text('Proses Transaksi'),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Riwayat Transaksi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFFD50060),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _riwayat.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat',
                        style: TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _riwayat.length,
                      separatorBuilder: (context, i) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final nota = _riwayat[index];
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
