import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/sensor.dart';

class SensorCubit extends Cubit<List<Sensor>> {
  SensorCubit() : super(Sensor.daftarSensor);
}
