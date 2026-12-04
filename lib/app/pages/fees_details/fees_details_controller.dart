// pages/login/new_otp_verification_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeesDetailsController extends GetxController {
  var selectedTab = 0.obs;

  // ✅ Loading state — default TRUE
  var isLoading = true.obs;

  // Text Controllers
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Focus Nodes
  FocusNode emailFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();

  // Focus States
  var isEmailFocused = false.obs;
  var isPasswordFocused = false.obs;
  var isPasswordVisible = false.obs;
  var totalDue = ''.obs;
  var paidAmount = ''.obs;
  var pendingAmount = ''.obs;
  var hasData = false.obs;

  @override
  void onInit() {
    super.onInit();

    emailFocusNode.addListener(() {
      isEmailFocused.value = emailFocusNode.hasFocus;
    });

    passwordFocusNode.addListener(() {
      isPasswordFocused.value = passwordFocusNode.hasFocus;
    });

    loadFeesData();
  }

  Future<void> loadFeesData() async {
    isLoading.value = true;
    hasData.value = false;

    totalDue.value = '';
    paidAmount.value = '';
    pendingAmount.value = '';

    try {

      await Future.delayed(const Duration(seconds: 2));

      totalDue.value = '₹22,560';
      paidAmount.value = '₹5,080';
      pendingAmount.value = '₹17,480';
      hasData.value = true;

    } catch (e) {
      debugPrint("❌ loadFeesData error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void login() {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter email address',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (password.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }
}