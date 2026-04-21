import 'package:get/get.dart';

import '../../../../core/storage/token_storage.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(Get.find<DioClient>()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find(), Get.find<TokenStorage>()),
      fenix: true,
    );

    Get.lazyPut<LoginUseCase>(() => LoginUseCase(Get.find()), fenix: true);
    Get.lazyPut<GetProfileUseCase>(() => GetProfileUseCase(Get.find()),
        fenix: true);
    Get.lazyPut<LogoutUseCase>(() => LogoutUseCase(Get.find()), fenix: true);

    Get.lazyPut<AuthController>(
      () => AuthController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
  }
}
