
class User {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String dob;
  final String semester;

  User({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.dob,
    required this.semester,
  });

  // Convert User object into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'dob': dob,
      'semester': semester,
    };
  }

  // Convert Firestore data into a User object.
  factory User.fromMap(
    String uid,
    Map<String, dynamic> map,
  ) {
    return User(
      uid: uid,
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      dob: map['dob']?.toString() ?? '',
      semester: map['semester']?.toString() ?? '',
    );
  }
}
