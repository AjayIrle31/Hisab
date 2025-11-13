import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../screens/home_screen.dart';
import '../screens/otp_screen.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  var verificationId = ''.obs;
  var isLoading = false.obs;

  void sendOTP(String phoneNumber) async {
    isLoading(true);
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        Get.offAll(() => const HomeScreen());
      },
      verificationFailed: (FirebaseAuthException e) {
        Get.snackbar("Error", e.message ?? "OTP verification failed");
      },
      codeSent: (String id, int? resendToken) {
        verificationId.value = id;
        Get.to(() => OTPScreen(phoneNumber: phoneNumber));
      },
      codeAutoRetrievalTimeout: (String id) {
        verificationId.value = id;
      },
    );
    isLoading(false);
  }

  void verifyOTP(String otp) async {
    try {
      isLoading(true);
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );
      await _auth.signInWithCredential(credential);
      Get.offAll(() => const HomeScreen());
    } catch (e) {
      Get.snackbar("Invalid OTP", "Please try again");
    } finally {
      isLoading(false);
    }
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }
}
