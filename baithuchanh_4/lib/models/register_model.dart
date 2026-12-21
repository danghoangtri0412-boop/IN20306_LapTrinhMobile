class RegisterModel {
  final int? id;
  final String? token;

  RegisterModel({this.id, this.token});
  factory RegisterModel.fromJson(Map<String, dynamic> json) {
    return RegisterModel(id: json['id'], token: json['token']);
  }
}
