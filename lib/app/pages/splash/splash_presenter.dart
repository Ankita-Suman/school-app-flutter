import 'package:school_app/domain/domain.dart';

import '../../../domain/models/version_check_response.dart';


class SplashPresenter {
  SplashPresenter(this.homeUseCases);

  final TeacherHomeUseCases homeUseCases;

  Future<VersionCheckResponse?> checkAppVersion({
    required bool isLoading,
    required String platform,
    required String version,
  }) async {
    return await homeUseCases.checkAppVersion(
      isLoading: isLoading,
      platform: platform,
      version: version,
    );
  }
}
