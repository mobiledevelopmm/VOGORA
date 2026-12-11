
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  getIt.init();
}

@module
abstract class RegisterModule {
  @lazySingleton
  FirebaseFirestore get firestore =>
      FirebaseFirestore.instance;
}
