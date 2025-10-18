import 'package:flutter/material.dart';
import '../models/karyawan.dart';
import '../db/database_helper.dart';

class FormPage extends StatefulWidget {
  final Karyawan? karyawan;
  final VoidCallback? refresh; // optional

  const FormPage({super.key, this.karyawan, this.refresh});

  @override
  _FormPageState createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _jabatanCtrl = TextEditingController();
  final _gajiCtrl = TextEditingController();
  final _tunjCtrl = TextEditingController();
  final _potCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.karyawan != null) {
      _namaCtrl.text = widget.karyawan!.nama;
      _jabatanCtrl.text = widget.karyawan!.jabatan;
      _gajiCtrl.text = widget.karyawan!.gajiPokok.toString();
      _tunjCtrl.text = widget.karyawan!.tunjangan.toString();
      _potCtrl.text = widget.karyawan!.potongan.toString();
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _jabatanCtrl.dispose();
    _gajiCtrl.dispose();
    _tunjCtrl.dispose();
    _potCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    final gajiPokok = int.parse(_gajiCtrl.text);
    final tunjangan = int.parse(_tunjCtrl.text);
    final potongan = int.parse(_potCtrl.text);
    final totalGaji = gajiPokok + tunjangan - potongan;

    final karyawan = Karyawan(
      id: widget.karyawan?.id,
      nama: _namaCtrl.text.trim(),
      jabatan: _jabatanCtrl.text.trim(),
      gajiPokok: gajiPokok,
      tunjangan: tunjangan,
      potongan: potongan,
      totalGaji: totalGaji,
    );

    if (widget.karyawan == null) {
      await DatabaseHelper().insertKaryawan(karyawan);
    } else {
      await DatabaseHelper().updateKaryawan(karyawan);
    }

    // beri tahu HomePage untuk refresh melalui return value
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.karyawan != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Karyawan' : 'Tambah Karyawan'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _jabatanCtrl,
                decoration: const InputDecoration(labelText: 'Jabatan'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Jabatan wajib' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _gajiCtrl,
                decoration: const InputDecoration(labelText: 'Gaji Pokok'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Gaji pokok wajib';
                  return int.tryParse(v) == null ? 'Masukkan angka' : null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tunjCtrl,
                decoration: const InputDecoration(labelText: 'Tunjangan'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Tunjangan wajib';
                  return int.tryParse(v) == null ? 'Masukkan angka' : null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _potCtrl,
                decoration: const InputDecoration(labelText: 'Potongan'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Potongan wajib';
                  return int.tryParse(v) == null ? 'Masukkan angka' : null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                ),
                child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
