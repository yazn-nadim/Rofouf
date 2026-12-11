class AppUser {
  String name;
  String phone;
  String password;
  bool isAdmin;

  AppUser({
    required this.name,
    required this.phone,
    required this.password,
    this.isAdmin = false,
  });
}

final List<AppUser> appUsers = [
  AppUser(name: 'yazn', phone: '0912345678', password: '1234', isAdmin: true),
  AppUser(name: 'obai', phone: '0987654321', password: '4321', isAdmin: true),
];
AppUser? currentUser;
