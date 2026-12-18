// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/sensor.dart';

class SensorCard extends StatelessWidget {
  final Sensor sensor;

  const SensorCard({super.key, required this.sensor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Icon(
          sensor.id == 'ketinggian_air'
              ? Icons.water
              : sensor.id == 'pergeseran_tanah'
              ? Icons.terrain
              : Icons.cloud,
          color: theme.colorScheme.primary,
          size: 32,
        ),
        title: Text(sensor.nama, style: theme.textTheme.titleMedium),
        subtitle: Text('Satuan: ${sensor.satuan}'),
        trailing: const Icon(Icons.sensors),
      ),
    );
  }
}
