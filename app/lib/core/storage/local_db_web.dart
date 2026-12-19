import 'package:sembast_web/sembast_web.dart';

Future<Database> openPlatformDb(String name) => databaseFactoryWeb.openDatabase(name);
