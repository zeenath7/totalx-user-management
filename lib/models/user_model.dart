class UserModel {
  final String id;
  final String name;
  final String phone;
  final int age;
  final String image;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    required this.image,
  });

  // Convert Firestore data into UserModel
  factory UserModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      image: map['image'] ?? '',
    );
  }

  // Convert UserModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'age': age,
      'image': image,
    };
  }
}