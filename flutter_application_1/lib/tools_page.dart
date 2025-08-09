import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ToolsPage extends StatefulWidget {
  final VoidCallback? onThemeChanged;
  const ToolsPage({Key? key, this.onThemeChanged}) : super(key: key);

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  Color _color = const Color(0xFFFFC1E3); // Pink pastel
  String? _fontFamily;
  File? _logo;

  final List<Color> _colorOptions = [
    Color(0xFFFFC1E3), // Pink pastel
    Color(0xFFB2C7F7), // Biru awan
    Color(0xFFF8BBD0), // Pink muda
    Color(0xFFE1BEE7), // Ungu pastel
    Color(0xFFFFF9C4), // Kuning pastel
    Color(0xFFB2DFDB), // Tosca pastel
    Color(0xFFFFE0B2), // Orange pastel
  ];
  final List<String> _fontOptions = [
    '',
    'Roboto',
    'Montserrat',
    'Lobster',
    'Oswald',
    'Poppins',
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? colorValue = prefs.getInt('theme_color');
    String? font = prefs.getString('theme_font');
    String? logoPath = prefs.getString('logo_path');
    setState(() {
      if (colorValue != null) _color = Color(colorValue);
      _fontFamily = font;
      if (logoPath != null && logoPath.isNotEmpty) _logo = File(logoPath);
    });
  }

  Future<void> _saveSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_color', _color.value);
    await prefs.setString('theme_font', _fontFamily ?? '');
    await prefs.setString('logo_path', _logo?.path ?? '');
    if (widget.onThemeChanged != null) widget.onThemeChanged!();
    if (mounted) {
      Navigator.pop(context);
      // Jika ingin tetap ada notifikasi, bisa gunakan: ScaffoldMessenger.of(context).showSnackBar(...)
    }
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _logo = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6FB),
      appBar: AppBar(
        backgroundColor: _color,
        elevation: 0,
        title: const Text(
          'Tools & Pengaturan',
          style: TextStyle(
            color: Color(0xFF4A90E2), // Biru awan
            fontWeight: FontWeight.bold,
            fontFamily: 'Montserrat',
            fontSize: 22,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ListView(
          children: [
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Warna Tema',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEC407A),
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      children: _colorOptions
                          .map(
                            (c) => GestureDetector(
                              onTap: () => setState(() => _color = c),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: c,
                                  border: Border.all(
                                    width: 3,
                                    color: _color == c
                                        ? const Color(0xFF4A90E2)
                                        : Colors.transparent,
                                  ),
                                  borderRadius: BorderRadius.circular(19),
                                  boxShadow: [
                                    if (_color == c)
                                      const BoxShadow(
                                        color: Color(0xFFB2C7F7),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Font',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEC407A),
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _fontFamily,
                      items: _fontOptions
                          .map(
                            (f) => DropdownMenuItem(
                              value: f,
                              child: Text(
                                f.isEmpty ? 'Default' : f,
                                style: const TextStyle(
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _fontFamily = v),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFFF6FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Logo Toko (Login)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEC407A),
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB2C7F7),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          onPressed: _pickLogo,
                          icon: const Icon(Icons.image),
                          label: const Text('Pilih Logo'),
                        ),
                        const SizedBox(width: 18),
                        _logo != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _logo!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Text(
                                'Belum ada logo',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  color: Colors.grey,
                                ),
                              ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEC407A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          elevation: 2,
                        ),
                        onPressed: _saveSettings,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text('Simpan Pengaturan'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
