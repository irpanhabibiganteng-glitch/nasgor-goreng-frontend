import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class TambahMenuScreen extends StatefulWidget {
  @override
  _TambahMenuScreenState createState() => _TambahMenuScreenState();
}

class _TambahMenuScreenState extends State<TambahMenuScreen> {
  final _nama = TextEditingController();
  final _harga = TextEditingController();
  final _deskripsi = TextEditingController();
  XFile? _gambarMenu;
  Uint8List? _gambarMenuBytes;
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _gambarMenu = pickedFile;
        _gambarMenuBytes = bytes;
      });
    }
  }

  Future<void> _simpanMenu() async {
    if (_nama.text.trim().isEmpty ||
        _harga.text.trim().isEmpty ||
        _deskripsi.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi nama, harga, dan deskripsi menu!'),
        ),
      );
      return;
    }

    final harga = int.tryParse(_harga.text.trim());
    if (harga == null || harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga harus berupa angka lebih dari 0')),
      );
      return;
    }

    if (_gambarMenu == null || _gambarMenuBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih gambar dulu!')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final token = await ApiService.getToken();
      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi admin habis. Silakan login lagi.'),
          ),
        );
        return;
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/menu'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['nama_menu'] = _nama.text.trim();
      request.fields['harga'] = harga.toString();
      request.fields['deskripsi'] = _deskripsi.text.trim();
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar_menu',
          _gambarMenuBytes!,
          filename: _gambarMenu!.name,
        ),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Menu berhasil disimpan')));
        Navigator.pop(context);
      } else {
        String message;
        if (response.headers['content-type']?.contains('application/json') ==
            true) {
          try {
            final data = jsonDecode(response.body);
            message = data['message']?.toString() ?? 'Permintaan ditolak';
          } catch (_) {
            message = 'Permintaan ditolak oleh server';
          }
        } else {
          message =
              'Respons tidak valid. Server mungkin bukan alamat API yang benar.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan menu: $message')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan menu: $error')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tambah Menu Baru')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nama,
              decoration: InputDecoration(labelText: 'Nama Menu'),
            ),
            TextField(
              controller: _harga,
              decoration: InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _deskripsi,
              decoration: InputDecoration(labelText: 'Deskripsi'),
            ),
            SizedBox(height: 20),
            _gambarMenuBytes != null
                ? Image.memory(_gambarMenuBytes!, height: 150)
                : const Text('Belum ada gambar'),
            TextButton.icon(
              onPressed: _pickImage,
              icon: Icon(Icons.image),
              label: Text('Upload Gambar Menu'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSaving ? null : _simpanMenu,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
