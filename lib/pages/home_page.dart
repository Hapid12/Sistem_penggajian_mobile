import 'package:flutter/material.dart';
import '../models/karyawan.dart';
import '../db/database_helper.dart';
import 'form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Karyawan> _karyawanList = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  Future<void> _refreshList() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await DatabaseHelper().getKaryawanList();
      setState(() => _karyawanList = data);
    } catch (e, st) {
      debugPrint('Error saat mengambil data: $e\n$st');
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Data"),
        content: const Text("Yakin mau hapus data ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseHelper().deleteKaryawan(id);
              Navigator.pop(context);
              _refreshList();
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (_isLoading) {
      child = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height - kToolbarHeight - 24,
            child: const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    } else if (_error != null) {
      child = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height - kToolbarHeight - 24,
            child: Center(child: Text('Error: $_error')),
          ),
        ],
      );
    } else if (_karyawanList.isEmpty) {
      child = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height - kToolbarHeight - 24,
            child: const Center(child: Text("Belum ada data karyawan")),
          ),
        ],
      );
    } else {
      child = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _karyawanList.length,
        itemBuilder: (context, index) {
          final k = _karyawanList[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              title: Text(
                k.nama,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                "Jabatan: ${k.jabatan}\n"
                "Gaji Pokok: Rp${k.gajiPokok}\n"
                "Tunjangan: Rp${k.tunjangan}\n"
                "Potongan: Rp${k.potongan}\n"
                "Total Gaji: Rp${k.totalGaji}",
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FormPage(karyawan: k),
                        ),
                      );
                      if (result == true) _refreshList();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      if (k.id != null) {
                        _confirmDelete(k.id!);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sistem Penggajian Mobile"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: RefreshIndicator(onRefresh: _refreshList, child: child),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FormPage()),
          );
          if (result == true) _refreshList();
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add),
      ),
    );
  }
}
