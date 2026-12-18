import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:school_app/app/app.dart';
import '../../../device/device_constants.dart';
import '../../../device/repositories/device_repositories.dart';
import '../../../domain/models/version_check_response.dart';

class SplashController extends GetxController {
SplashController(this.presenter);

final SplashPresenter presenter;

  bool _navigated = false;
  final RxBool isLoading = false.obs;

  // pubspec.yaml का versionName (1.1.0+2 में से 1.1)
  static const String appVersion = "2.1";

  @override
  void onInit() {
    super.onInit();
    _startSplashFlow();
  }

  Future<void> _startSplashFlow() async {
    // Splash एनिमेशन के लिए 2 सेकंड रुकें
    await Future.delayed(const Duration(seconds: 2));
    if (_navigated) return;

    // 1. पहले Version Check करें
    bool canProceed = await checkAppVersion();
    if (!canProceed) return;

    // 2. अगर Version OK है तो Login Status चेक करें
    await checkLoginStatus();
  }

  Future<bool> checkAppVersion() async {
    try {
      isLoading.value = true;

      String platform = GetPlatform.isIOS ? 'ios' : 'android';

      debugPrint("════════════ VERSION CHECK START ════════════");
      debugPrint("👉 Platform: $platform | Version: $appVersion");

      var presenter = Get.find<SplashPresenter>();

      var res = await presenter.checkAppVersion(
        isLoading: false,
        platform: platform,
        version: appVersion,
      );

      debugPrint("📦 VERSION RESPONSE: ${res?.status} | ${res?.message}");
      debugPrint("📦 has data: ${res?.data != null}");

      if (res != null && res.status == true && res.data != null) {
        final data = res.data!;

        debugPrint("🟢 status: ${data.status}");
        debugPrint("🟢 update_available: ${data.updateAvailable}");
        debugPrint("🟢 force_update: ${data.forceUpdate}");
        debugPrint("🟢 latest_version: ${data.latestVersion}");
        debugPrint("🟢 isForceUpdate: ${data.isForceUpdate}");

        if (data.isForceUpdate) {
          _navigated = true;
          _showForceUpdateDialog(data);
          return false;
        }
      } else {
        debugPrint("⚠️ res is null or status false");
      }
      return true;
    } catch (e, stackTrace) {
      debugPrint("❌ VERSION CHECK EXCEPTION: $e");
      debugPrint("📍 STACK: $stackTrace");
      Get.snackbar(
        'Error',
        'Something went wrong while checking app version.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return true;
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // 🔴 FORCE UPDATE DIALOG
  // ============================================================
void _showForceUpdateDialog(VersionData data) {
  final String title = (data.title != null && data.title!.isNotEmpty)
      ? data.title!
      : "New Update Available";

  final String message = (data.message != null && data.message!.isNotEmpty)
      ? data.message!
      : "A new version of the Decent Group of School app is available. Please update now for a better experience and new features.";

  final String updateUrl = (data.updateUrl != null && data.updateUrl!.isNotEmpty)
      ? data.updateUrl!
      : "https://play.google.com/store/apps/details?id=com.decentgroupofschool.app";

  Get.dialog(
    WillPopScope(
      onWillPop: () async => false, // Back button disabled
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 10,
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.system_update_rounded,
                  color: Colors.blue,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    final Uri url = Uri.parse(updateUrl);
                    if (!await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    )) {
                      debugPrint('❌ Could not launch $url');
                    }
                  },
                  child: const Text(
                    "Update Now",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.75),
  );
}
  // ============================================================
  // 🔴 LOGIN STATUS (पहले जैसा)
  // ============================================================
  Future<void> checkLoginStatus() async {
    if (_navigated) return;

    try {
      var deviceRepository = Get.find<DeviceRepository>();

      String? token = await deviceRepository.getSecuredValue(DeviceConstants.token);
      debugPrint("🔍 Splash token: $token");

      if (token != null && token.isNotEmpty) {
        _navigated = true;

        String? role = await deviceRepository.getSecuredValue(DeviceConstants.userRole);
        debugPrint("🔍 Splash stored role: $role");

        String roleLower = (role ?? '').toLowerCase();

        if (roleLower == 'student') {
          RouteManagement.goToHome();
        } else if (roleLower == 'staff' || roleLower == 'teacher') {
          RouteManagement.goToTeacherDashboard();
        } else if (roleLower == 'parent') {
          RouteManagement.goToParentDashboard();
        } else {
          RouteManagement.goToVerifyBranchCode();
        }
      } else {
        _navigated = true;
        RouteManagement.goToVerifyBranchCode();
      }
    } catch (e) {
      debugPrint("❌ Splash error: $e");
      _navigated = true;
      RouteManagement.goToVerifyBranchCode();
    }
  }
}