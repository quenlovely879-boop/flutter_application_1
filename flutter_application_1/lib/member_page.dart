import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'member.dart';

class MemberPage extends StatefulWidget {
  const MemberPage({Key? key}) : super(key: key);

  @override
  State<MemberPage> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  List<Member> _members = [];
  int? _editIndex;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('members');
    if (data != null) {
      final List list = json.decode(data);
      setState(() {
        _members = list.map((e) => Member.fromMap(e)).toList();
      });
    }
  }

  Future<void> _saveMembers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'members',
      json.encode(_members.map((e) => e.toMap()).toList()),
    );
  }

  void _addOrEditMember() {
    final id = _idController.text.trim();
    final nama = _namaController.text.trim();
    final noHp = _noHpController.text.trim();
    if (id.isEmpty || nama.isEmpty || noHp.isEmpty) return;
    setState(() {
      if (_editIndex == null) {
        _members.add(Member(id: id, nama: nama, noHp: noHp));
      } else {
        _members[_editIndex!] = Member(id: id, nama: nama, noHp: noHp);
        _editIndex = null;
      }
      _idController.clear();
      _namaController.clear();
      _noHpController.clear();
    });
    _saveMembers();
  }

  void _editMember(int index) {
    setState(() {
      _editIndex = index;
      _idController.text = _members[index].id;
      _namaController.text = _members[index].nama;
      _noHpController.text = _members[index].noHp;
    });
  }

  void _deleteMember(int index) {
    setState(() {
      _members.removeAt(index);
      if (_editIndex == index) {
        _editIndex = null;
        _idController.clear();
        _namaController.clear();
        _noHpController.clear();
      }
    });
    _saveMembers();
  }

  void _resetForm() {
    setState(() {
      _editIndex = null;
      _idController.clear();
      _namaController.clear();
      _noHpController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF80AB),
        elevation: 0,
        title: const Text(
          'Member Ayya Skincare',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              children: const [
                Icon(Icons.people, color: Color(0xFFD50060), size: 28),
                SizedBox(width: 8),
                Text(
                  'Input Member Baru',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Color(0xFFD50060),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _idController,
                      decoration: const InputDecoration(
                        labelText: 'ID Member',
                        prefixIcon: Icon(Icons.qr_code),
                        hintText: 'ID Member',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Member',
                        prefixIcon: Icon(Icons.person),
                        hintText: 'Nama Member',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noHpController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        prefixIcon: Icon(Icons.phone),
                        hintText: '08xxxxxxxxxx',
                        border: OutlineInputBorder(),
                      ),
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
                            onPressed: _addOrEditMember,
                            child: Text(
                              _editIndex != null ? 'Update' : 'Tambah',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (_editIndex != null) ...[
                          const SizedBox(width: 10),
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
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Daftar Member',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFFD50060),
              ),
            ),
            const SizedBox(height: 10),
            ...List.generate(_members.length, (index) {
              final member = _members[index];
              return Card(
                color: Colors.pink[50],
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFFD50060)),
                  title: Text(
                    member.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD50060),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'ID: ${member.id}\nNo HP: ${member.noHp}',
                    style: const TextStyle(color: Color(0xFFAD1457)),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFAD1457)),
                        onPressed: () => _editMember(index),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteMember(index),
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
