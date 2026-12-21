class FactModel {
  final String fact;
  final int length;

  FactModel({required this.fact, required this.length});

  factory FactModel.fromJson(Map<String, dynamic> json) {
    return FactModel(fact: json['fact'], length: json['length']);
  }
}
