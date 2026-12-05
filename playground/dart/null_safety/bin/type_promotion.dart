class User {
  String? name;
}

void main(List<String> arguments) {
  String? nickName;
  nickName ??= 'AA';

  // if (nickName == null) return;
  print(nickName);

  User user1 = User();
  user1.name = 'Abas';

  if (user1.name == null) return;
  /**
   * ❌ compile error!
   * karena Field bisa berubah di antara baris if dan baris print, jadi Dart tidak percaya. Di TS, kode seperti ini lolos.
   */
  // print(user1.name.length);

  String? name = user1.name;
  if (name == null) return;
  print(name.length);
}
