String loadName() {
  print('Loading....');
  return 'Fadhli';
}

class User {
  late String name;

  void initialize() {
    name = 'Intan';
  }
}

void main(List<String> args) {
  late String name = loadName();
  print('Mulai');
  print(name);
  print(name);

  final user = User();

  user.initialize();

  print(user.name);
}
