class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String dob;
  final String gender;
  final String country;
  final String state;
  final String city;
  final String location;  
  final String pinCode;
  final String qualification;
  final String occupation;
  final String interests;
  final String? referralCode;
  final String? profileUrl;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dob,
    required this.gender,
    required this.country,
    required this.state,
    required this.city,
    required this.location,  
    required this.pinCode,
    required this.qualification,
    required this.occupation,
    required this.interests,
    this.referralCode,
    this.profileUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'dob': dob,
      'gender': gender,
      'country': country,
      'state': state,
      'city': city,
      'location': location,  
      'pinCode': pinCode,
      'qualification': qualification,
      'occupation': occupation,
      'interests': interests,
      'referralCode': referralCode,
      'profileUrl': profileUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      dob: map['dob'] ?? '',
      gender: map['gender'] ?? '',
      country: map['country'] ?? '',
      state: map['state'] ?? '',
      city: map['city'] ?? '',
      location: map['location'] ?? '',  
      pinCode: map['pinCode'] ?? '',
      qualification: map['qualification'] ?? '',
      occupation: map['occupation'] ?? '',
      interests: map['interests'] ?? '',
      referralCode: map['referralCode'],
      profileUrl: map['profileUrl'],
    );
  }


  UserModel copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phone,
    String? dob,
    String? gender,
    String? country,
    String? state,
    String? city,
    String? location,
    String? pinCode,
    String? qualification,
    String? occupation,
    String? interests,
    String? referralCode,
    String? profileUrl,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      location: location ?? this.location,
      pinCode: pinCode ?? this.pinCode,
      qualification: qualification ?? this.qualification,
      occupation: occupation ?? this.occupation,
      interests: interests ?? this.interests,
      referralCode: referralCode ?? this.referralCode,
      profileUrl: profileUrl ?? this.profileUrl,
    );
  }
}