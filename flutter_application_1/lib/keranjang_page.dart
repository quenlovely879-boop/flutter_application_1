import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KeranjangItem {
  String id;
  String nama;
  String harga;
  String qty;
  String? fotoPath;

  KeranjangItem({
    required this.id,
    required this.nama,
    required this.harga,
    required this.qty,
    this.fotoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'qty': qty,
      'fotoPath': fotoPath,
    };
  }

  factory KeranjangItem.fromMap(Map<String, dynamic> map) {
    return KeranjangItem(
      id: map['id'],
      nama: map['nama'],
      harga: map['harga'],
      qty: map['qty'],
      fotoPath: map['fotoPath'],
    );
  }
}

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({Key? key}) : super(key: key);

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  List<KeranjangItem> _keranjang = [];

  @override
  void initState() {
    super.initState();
    _loadKeranjang();
  }

  Future<void> _loadKeranjang() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('keranjang');
    if (data != null) {
      setState(() {
        _keranjang = data
            .map((e) => KeranjangItem.fromMap(json.decode(e)))
            .toList();
      });
    }
  }

  Future<void> _saveKeranjang() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> data = _keranjang.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList('keranjang', data);
  }

  void _deleteItem(int index) async {
    setState(() {
      _keranjang.removeAt(index);
    });
    await _saveKeranjang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF80AB),
        elevation: 0,
        title: const Text(
          'Keranjang',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: _keranjang.isEmpty
          ? const Center(
              child: Text(
                'Keranjang kosong',
                style: TextStyle(
                  color: Color(0xFF2196F3),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _keranjang.length,
                    separatorBuilder: (context, i) =>
                        const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = _keranjang[index];
                      return Card(
                        color: Colors.pink[50],
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          leading: item.fotoPath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(item.fotoPath!),
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.pink[100],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.image,
                                    color: Color(0xFFC51162),
                                  ),
                                ),
                          title: Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD50060),
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'ID: ${item.id}\nHarga: ${item.harga}\nQty: ${item.qty}',
                              style: const TextStyle(color: Color(0xFF2196F3)),
                            ),
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => _deleteItem(index),
                            tooltip: 'Hapus',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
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
                      onPressed: () {
                        Navigator.pushNamed(context, '/transaksi');
                      },
                      child: const Text('Lanjut ke Transaksi'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
