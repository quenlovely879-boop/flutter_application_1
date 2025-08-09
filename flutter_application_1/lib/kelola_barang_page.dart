import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'member_page.dart';
import 'keranjang_page.dart';
import 'dart:convert';

class Barang {
  String id;
  String nama;
  String harga;
  String qty;
  String? fotoPath;

  Barang({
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

  factory Barang.fromMap(Map<String, dynamic> map) {
    return Barang(
      id: map['id'],
      nama: map['nama'],
      harga: map['harga'],
      qty: map['qty'],
      fotoPath: map['fotoPath'],
    );
  }
}

class KelolaBarangPage extends StatefulWidget {
  final VoidCallback? onLogout;
  const KelolaBarangPage({Key? key, this.onLogout}) : super(key: key);

  @override
  State<KelolaBarangPage> createState() => _KelolaBarangPageState();
}

class _KelolaBarangPageState extends State<KelolaBarangPage> {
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

  Future<void> _addToKeranjang(Barang barang) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('keranjang');
    List<Map<String, dynamic>> keranjang = data != null
        ? data.map((e) => json.decode(e) as Map<String, dynamic>).toList()
        : [];
    keranjang.add(barang.toMap());
    await prefs.setStringList(
      'keranjang',
      keranjang.map((e) => json.encode(e)).toList(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Barang masuk ke keranjang!')));
  }

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');
  File? _image;
  List<Barang> _barangs = [];
  int? _editIndex;

  @override
  void initState() {
    super.initState();
    _loadBarangs();
  }

  Future<void> _loadBarangs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('barangs');
    if (data != null) {
      setState(() {
        _barangs = data.map((e) => Barang.fromMap(json.decode(e))).toList();
      });
    }
  }

  Future<void> _saveBarangs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> data = _barangs.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList('barangs', data);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  void _resetForm() {
    _idController.clear();
    _namaController.clear();
    _hargaController.clear();
    _qtyController.text = '1';
    _image = null;
    _editIndex = null;
    setState(() {});
  }

  void _addOrEditBarang() async {
    if (_formKey.currentState!.validate()) {
      Barang barang = Barang(
        id: _idController.text,
        nama: _namaController.text,
        harga: _hargaController.text,
        qty: _qtyController.text,
        fotoPath: _image?.path,
      );
      setState(() {
        if (_editIndex != null) {
          _barangs[_editIndex!] = barang;
        } else {
          _barangs.add(barang);
        }
      });
      await _saveBarangs();
      _resetForm();
    }
  }

  void _editBarang(int index) {
    Barang barang = _barangs[index];
    _idController.text = barang.id;
    _namaController.text = barang.nama;
    _hargaController.text = barang.harga;
    _qtyController.text = barang.qty;
    _image = barang.fotoPath != null ? File(barang.fotoPath!) : null;
    _editIndex = index;
    setState(() {});
  }

  void _deleteBarang(int index) async {
    setState(() {
      _barangs.removeAt(index);
    });
    await _saveBarangs();
    _resetForm();
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  int _selectedIndex = 0;

  void _onNavTap(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const MemberPage()),
      );
    } else if (index == 2) {
      Navigator.pushNamed(context, '/keranjang');
    } else if (index == 3) {
      Navigator.pushNamed(context, '/transaksi');
    } else if (index == 4) {
      Navigator.pushNamed(context, '/reporting');
    } else if (index == 5) {
      Navigator.pushNamed(context, '/tools');
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF80AB),
        elevation: 0,
        title: const Text(
          'Ayya Skincare Shop',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFFD50060)),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFD50060),
        unselectedItemColor: Colors.pink[200],
        backgroundColor: const Color(0xFFFFF0F6),
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Barang'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Member'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Repoarting',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Tools'),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.inventory_2, color: Color(0xFFD50060), size: 28),
                SizedBox(width: 8),
                Text(
                  'Kelola Data Barang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Color(0xFFD50060),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _idController,
                              decoration: InputDecoration(
                                labelText: 'ID Barang',
                                filled: true,
                                fillColor: const Color(0xFFFFF0F6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              validator: (v) => v == null || v.isEmpty
                                  ? 'ID wajib diisi'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _namaController,
                              decoration: InputDecoration(
                                labelText: 'Nama Barang',
                                filled: true,
                                fillColor: const Color(0xFFFFF0F6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Nama wajib diisi'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _hargaController,
                              decoration: InputDecoration(
                                labelText: 'Harga',
                                filled: true,
                                fillColor: const Color(0xFFFFF0F6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Harga wajib diisi'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _qtyController,
                              decoration: InputDecoration(
                                labelText: 'Qty',
                                filled: true,
                                fillColor: const Color(0xFFFFF0F6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Qty wajib diisi'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF80AB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _pickImage,
                            icon: const Icon(
                              Icons.image,
                              color: Color(0xFFD50060),
                            ),
                            label: const Text(
                              'Pilih Foto',
                              style: TextStyle(color: Color(0xFFD50060)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _image != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _image!,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Text(
                                  'Belum ada foto',
                                  style: TextStyle(color: Colors.grey),
                                ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD50060),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 2,
                              ),
                              onPressed: _addOrEditBarang,
                              child: Text(
                                _editIndex != null
                                    ? 'Update Barang'
                                    : 'Tambah Barang',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_editIndex != null)
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFD50060),
                                    width: 2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: _resetForm,
                                child: const Text(
                                  'Batal',
                                  style: TextStyle(color: Color(0xFFD50060)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Daftar Barang',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFFD50060),
              ),
            ),
            const SizedBox(height: 10),
            ...List.generate(_barangs.length, (index) {
              final barang = _barangs[index];
              return Card(
                color: Colors.pink[50],
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: barang.fotoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(barang.fotoPath!),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.image, color: Color(0xFFD50060)),
                  title: Text(
                    barang.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD50060),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'ID: ${barang.id}\nHarga: ${formatRupiah(barang.harga)}\nQty: ${barang.qty}',
                    style: const TextStyle(color: Color(0xFFAD1457)),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFAD1457)),
                        onPressed: () => _editBarang(index),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _deleteBarang(index),
                        tooltip: 'Hapus',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: Color(0xFFD50060),
                        ),
                        onPressed: () => _addToKeranjang(barang),
                        tooltip: 'Tambah ke Keranjang',
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
