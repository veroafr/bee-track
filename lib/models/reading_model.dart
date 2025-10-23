class ReadingModel {
  final int id;
  final double temperature;
  final double humidity;
  final int activity;
  final double weight;
  final String date;

  ReadingModel({
    required this.id,
    required this.temperature,
    required this.humidity,
    required this.activity,
    required this.weight,
    required this.date,
  });

  factory ReadingModel.fromJson(Map<String, dynamic> j) => ReadingModel(
    id: int.parse(j['id'].toString()),
    temperature: double.parse(j['temperature'].toString()),
    humidity: double.parse(j['humidity'].toString()),
    activity: int.parse(j['activity'].toString()),
    weight: double.parse(j['weight'].toString()),
    date: j['date']?.toString() ?? '',
  );
}
