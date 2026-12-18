class Sensor {
  final String id;
  final String nama;
  final String satuan;
  final double batasAman;
  final double batasWaspada;

  const Sensor({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.batasAman,
    required this.batasWaspada,
  });

  String status(double nilai) {
    if (nilai <= batasAman) {
      return 'Aman';
    } else if (nilai <= batasWaspada) {
      return 'Waspada';
    } else {
      return 'Siaga';
    }
  }

  static const daftarSensor = [
    Sensor(
      id: 'ketinggian_air',
      nama: 'Ketinggian Air',
      satuan: 'cm',
      batasAman: 50,
      batasWaspada: 100,
    ),
    Sensor(
      id: 'pergeseran_tanah',
      nama: 'Pergeseran Tanah',
      satuan: 'mm',
      batasAman: 2,
      batasWaspada: 5,
    ),
    Sensor(
      id: 'curah_hujan',
      nama: 'Curah Hujan',
      satuan: 'mm/jam',
      batasAman: 20,
      batasWaspada: 50,
    ),
  ];
}
