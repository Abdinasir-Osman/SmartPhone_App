import 'dart:io';

void main() {
  // Root lib folder
  final root = Directory('lib');

  // Subfolders
  final pages = Directory('${root.path}/pages');
  final widgets = Directory('${root.path}/widgets');
  final services = Directory('${root.path}/services');
  final models = Directory('${root.path}/models');

  // List of files to create
  final files = {
    pages: [
      'home_page.dart',
      'login_page.dart',
      'signup_page.dart',
      'phone_details_page.dart',
      'cart_page.dart',
      'profile_page.dart'
    ],
    widgets: [
      'phone_card.dart',
      'app_bar.dart',
      'drawer_menu.dart'
    ],
    services: [
      'api_service.dart',
      'auth_service.dart'
    ],
    models: [
      'phone.dart',
      'user.dart',
      'order.dart'
    ],
  };

  // Create root folder if not exists
  if (!root.existsSync()) {
    root.createSync();
    print('Created lib/ folder');
  }

  // Loop through each folder and create files
  files.forEach((folder, fileList) {
    if (!folder.existsSync()) {
      folder.createSync(recursive: true);
      print('Created ${folder.path}');
    }
    for (var fileName in fileList) {
      final file = File('${folder.path}/$fileName');
      if (!file.existsSync()) {
        file.writeAsStringSync('// $fileName\n');
        print('Created ${file.path}');
      } else {
        print('${file.path} already exists, skipped.');
      }
    }
  });

  print('\nAll folders and files are created successfully!');
}
