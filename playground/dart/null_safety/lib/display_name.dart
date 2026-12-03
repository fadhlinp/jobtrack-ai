String displayName(String? fullname, String? nickname) {
  if (nickname != null && nickname.isNotEmpty) return nickname;
  if (fullname != null && fullname.isNotEmpty) return fullname;
  return 'Anonymous';
}
