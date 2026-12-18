import 'package:school_app/app/app.dart';
import 'package:get/get.dart';

import '../../../domain/repositories/repository.dart';
import '../../../domain/usecases/teacher_home_usecase.dart';

/// A list of bindings which will be used in the route of [SplashScreen].
class SplashBinding extends Bindings {


  @override
  void dependencies() {
    Get.put<SplashController>(
      SplashController(
        Get.put(
          SplashPresenter(
            TeacherHomeUseCases(
              Get.find<Repository>(),
            ),
          ),
        ),
      ),
    );
  }
}
