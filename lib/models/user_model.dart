class UserModel {
  final String uid;
  final String name;
  final String email;
  final int age;
  final double height;
  final double weight;
  final String gender;
  final String goal;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.age,
    required this.height,
    required this.weight,
    required this.gender,
    required this.goal,
  });

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "name": name,
      "email": email,
      "age": age,
      "height": height,
      "weight": weight,
      "gender": gender,
      "goal": goal,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",
      age: map["age"] ?? 0,
      height: (map["height"] ?? 0).toDouble(),
      weight: (map["weight"] ?? 0).toDouble(),
      gender: map["gender"] ?? "",
      goal: map["goal"] ?? "",
    );
  }
}