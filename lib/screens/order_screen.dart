import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class PesanScreen extends StatefulWidget {
  final Map menu;
  PesanScreen({required this.menu});

  @override
  _PesanScreenState createState() => _PesanScreenState();
}

class _PesanScreenState extends State<PesanScreen> {
  final _jumlah = TextEditingController(text: "1");
  XFile? _buktiBayar;
  Uint8List? _buktiBayarBytes;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _buktiBayar = pickedFile;
        _buktiBayarBytes = bytes;
      });
    }
  }

  Future<void> _kirimPesanan() async {
    if (_buktiBayar == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload bukti transfer dulu!')));
      return;
    }
    final token = await ApiService.getToken();
    final total =
        int.parse(_jumlah.text) * int.parse(widget.menu['harga'].toString());

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiService.baseUrl}/pesanan'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['total_harga'] = total.toString();
    request.files.add(
      http.MultipartFile.fromBytes(
        'bukti_bayar',
        _buktiBayarBytes!,
        filename: _buktiBayar!.name,
      ),
    );

    final response = await request.send();
    if (response.statusCode == 201) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Pesanan Berhasil!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final int harga = int.parse(widget.menu['harga'].toString());
    final int jumlah = int.tryParse(_jumlah.text) ?? 1;
    final int total = harga * jumlah;

    return Scaffold(
      appBar: AppBar(title: Text('Pesan ${widget.menu['nama_menu']}')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              widget.menu['gambar_url'],
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 16),
            Text('Harga Satuan: Rp $harga', style: TextStyle(fontSize: 16)),
            TextField(
              controller: _jumlah,
              decoration: InputDecoration(labelText: 'Jumlah Porsi'),
              keyboardType: TextInputType.number,
              onChanged: (value) => setState(() {}),
            ),
            SizedBox(height: 10),
            Text(
              'Total Pembayaran: Rp $total',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Instruksi Pembayaran:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text('Silakan transfer ke rekening:'),
                  Text(
                    'Bank BCA: 123-456-7890',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Atas Nama: Pakde Markum'),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text('Upload Bukti Transfer:'),
            _buktiBayarBytes != null
                ? Image.memory(_buktiBayarBytes!, height: 100)
                : const SizedBox(),
            TextButton.icon(
              onPressed: _pickImage,
              icon: Icon(Icons.upload_file),
              label: Text('Pilih Bukti Bayar'),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _kirimPesanan,
                child: Text('Kirim Pesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
