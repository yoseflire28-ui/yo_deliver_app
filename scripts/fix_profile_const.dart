import 'dart:io';

void main() {
  final dir = Directory('lib/features/profile');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  // Notice earlier it replaced:
  // RegExp(r'const\s+(TextStyle|Text|BoxDecoration|BorderSide|Row|Column|Container|Icon|SizedBox|Padding|AlertDialog|Center)\s*\(')
  // with '$1('
  // Let's restore and properly strip 'const ' only:

  for (final file in files) {
    var content = file.readAsStringSync();
    content = content.replaceAll(r'$1(', '(');
    file.writeAsStringSync(content);
  }
}
