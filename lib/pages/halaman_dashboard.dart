// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../db/database_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor.dart';
import '../widgets/sensor_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/theme_toggle_button.dart';
import 'halaman_riwayat_sensor.dart';

class HalamanDashboard extends StatefulWidget {
  const HalamanDashboard({super.key});

  @override
  State<HalamanDashboard> createState() => _HalamanDashboardState();
}

class _HalamanDashboardState extends State<HalamanDashboard> {
  final _formKey = GlobalKey<FormState>();
  final _nilaiController = TextEditingController();
  final _lokasiController = TextEditingController();

  String _jenisSensor = 'ketinggian_air';

  @override
  void dispose() {
    _nilaiController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  Future<void> _simpanPembacaan() async {
    if (!_formKey.currentState!.validate()) return;

    final pembacaan = PembacaanSensor(
      jenisSensor: _jenisSensor,
      nilai: double.parse(_nilaiController.text),
      lokasiPos: _lokasiController.text.trim(),
      waktu: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.tambahPembacaan(pembacaan);

    if (!mounted) return;

    _nilaiController.clear();
    _lokasiController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembacaan sensor berhasil disimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard AIoT BPBD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Sensor',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HalamanRiwayatSensor()),
              );
            },
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: BlocBuilder<SensorCubit, List<Sensor>>(
        builder: (context, daftarSensor) {
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sistem Pemantauan Bencana',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Masukkan pembacaan sensor untuk '
                        'menyimpan data pemantauan ke database.',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Jenis Sensor',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              ...daftarSensor.map((sensor) => SensorCard(sensor: sensor)),

              const SizedBox(height: 16),

              Text(
                'Input Pembacaan Sensor',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _jenisSensor,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Jenis Sensor',
                        border: OutlineInputBorder(),
                      ),
                      items: daftarSensor.map((sensor) {
                        return DropdownMenuItem(
                          value: sensor.id,
                          child: Text(sensor.nama),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _jenisSensor = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _nilaiController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Nilai Pembacaan',
                        hintText: 'Contoh: 75',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nilai wajib diisi';
                        }

                        final angka = double.tryParse(value);

                        if (angka == null || angka < 0) {
                          return 'Masukkan angka yang valid';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _lokasiController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi Pos Pemantauan',
                        hintText: 'Contoh: Pos Sungai A',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Lokasi wajib diisi';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: 'Simpan Pembacaan',
                        icon: Icons.save,
                        onPressed: _simpanPembacaan,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.history),
                  label: const Text('Lihat Riwayat Sensor'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HalamanRiwayatSensor(),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
