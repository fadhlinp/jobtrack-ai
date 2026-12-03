import 'package:null_safety/display_name.dart';
import 'package:null_safety/salary_label.dart';

void main(List<String> arguments) {
  String name;
  name = 'Fadhli';
  print('Hello $name ${name.length}');

  String? nullableName;
  print('Hello nullable ${nullableName ?? 'Tes'}');

  String? nullableNameAssigned;
  // print(nullableNameAssigned?.length ?? 0);
  nullableNameAssigned ??= 'AA';
  // print(nullableNameAssigned?.length ?? 0);
  
  print(displayName('Fadhli','Fad'));
  print(salaryLabel(currency: 'IDR', max: 100));
}
