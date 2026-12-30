class AppUser {
  String id;
  String name;
  String phone;
  String password;

  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
  });
}

final List<AppUser> appUsers = [
  AppUser(id: '1', name: 'yazn', phone: '0912345678', password: '1234'),
  AppUser(id: '2', name: 'obai', phone: '0987654321', password: '4321'),
];

AppUser? currentUser;
