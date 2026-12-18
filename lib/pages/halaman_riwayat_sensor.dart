// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor.dart';

class HalamanRiwayatSensor extends StatefulWidget {
  const HalamanRiwayatSensor({super.key});

  @override
  State<HalamanRiwayatSensor> createState() => _HalamanRiwayatSensorState();
}

class _HalamanRiwayatSensorState extends State<HalamanRiwayatSensor> {
  late Future<List<PembacaanSensor>> _daftarPembacaan;
  late Future<List<PembacaanSensor>> _dataTerbaru;

  @override
  void initState() {
    super.initState();
    _muatUlangData();
  }

  void _muatUlangData() {
    _daftarPembacaan = DatabaseHelper.instance.ambilSemuaPembacaan();

    _dataTerbaru = DatabaseHelper.instance.ambilPembacaanTerbaru();
  }

  String _namaSensor(String jenis) {
    final sensor = Sensor.daftarSensor.firstWhere((item) => item.id == jenis);

    return sensor.nama;
  }

  String _statusKeseluruhan(List<PembacaanSensor> data) {
    if (data.isEmpty) return 'Belum Ada Data';

    int tingkatTertinggi = 0;

    for (final pembacaan in data) {
      final sensor = Sensor.daftarSensor.firstWhere(
        (item) => item.id == pembacaan.jenisSensor,
      );

      final status = sensor.status(pembacaan.nilai);

      final tingkat = status == 'Siaga'
          ? 2
          : status == 'Waspada'
          ? 1
          : 0;

      if (tingkat > tingkatTertinggi) {
        tingkatTertinggi = tingkat;
      }
    }

    if (tingkatTertinggi == 2) return 'Siaga';
    if (tingkatTertinggi == 1) return 'Waspada';

    return 'Aman';
  }

  Color _warnaStatus(String status) {
    if (status == 'Siaga') return Colors.red;
    if (status == 'Waspada') return Colors.orange;
    if (status == 'Aman') return Colors.green;

    return Colors.grey;
  }

  Future<void> _ubahNilai(PembacaanSensor pembacaan) async {
    final controller = TextEditingController(text: pembacaan.nilai.toString());

    final nilaiBaru = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Koreksi Pembacaan Sensor'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Nilai baru'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final nilai = double.tryParse(controller.text);

                Navigator.pop(dialogContext, nilai);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || nilaiBaru == null || nilaiBaru < 0) {
      return;
    }

    await DatabaseHelper.instance.ubahPembacaan(
      PembacaanSensor(
        id: pembacaan.id,
        jenisSensor: pembacaan.jenisSensor,
        nilai: nilaiBaru,
        lokasiPos: pembacaan.lokasiPos,
        waktu: pembacaan.waktu,
      ),
    );

    if (!mounted) return;

    setState(_muatUlangData);
  }

  Future<void> _hapusPembacaan(int id) async {
    await DatabaseHelper.instance.hapusPembacaan(id);

    if (!mounted) return;

    setState(_muatUlangData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
        actions: [
          FutureBuilder<List<PembacaanSensor>>(
            future: _dataTerbaru,
            builder: (context, snapshot) {
              final data = snapshot.data ?? [];

              final status = _statusKeseluruhan(data);

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _warnaStatus(status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<List<PembacaanSensor>>(
        future: _daftarPembacaan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat pembacaan sensor.'),
            );
          }

          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final pembacaan = daftar[index];

              final sensor = Sensor.daftarSensor.firstWhere(
                (item) => item.id == pembacaan.jenisSensor,
              );

              final status = sensor.status(pembacaan.nilai);

              return Dismissible(
                key: ValueKey(pembacaan.id),
                direction: DismissDirection.endToStart,

                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),

                onDismissed: (direction) {
                  _hapusPembacaan(pembacaan.id!);
                },

                child: Card(
                  child: ListTile(
                    title: Text(
                      _namaSensor(pembacaan.jenisSensor),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Nilai: ${pembacaan.nilai} ${sensor.satuan}\n'
                      'Lokasi: ${pembacaan.lokasiPos}\n'
                      'Waktu: ${pembacaan.waktu}\n'
                      'Status: $status',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.edit),
                    onTap: () {
                      _ubahNilai(pembacaan);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
