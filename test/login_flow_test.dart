import 'package:flutter_test/flutter_test.dart';
import 'package:so_tay_y_te/core/security/biometric_service.dart';
import 'package:so_tay_y_te/domain/entities/user_account.dart';
import 'package:so_tay_y_te/domain/entities/user_profile.dart';
import 'package:so_tay_y_te/domain/repositories/auth_repository.dart';
import 'package:so_tay_y_te/presentation/features/auth/viewmodel/login_state.dart';
import 'package:so_tay_y_te/presentation/features/auth/viewmodel/login_viewmodel.dart';

class MockSuccessBiometricService implements BiometricService {
  @override
  Future<bool> isBiometricAvailable() async => true;

  @override
  Future<List<BiometricHardwareType>> getAvailableBiometrics() async => [BiometricHardwareType.face];

  @override
  Future<bool> authenticate({required String localizedReason}) async => true;
}

class MockFailingBiometricService implements BiometricService {
  @override
  Future<bool> isBiometricAvailable() async => false;

  @override
  Future<List<BiometricHardwareType>> getAvailableBiometrics() async => [BiometricHardwareType.none];

  @override
  Future<bool> authenticate({required String localizedReason}) async => false;
}

class MockLoginAuthRepository implements AuthRepository {
  final Map<String, String> _passwords = {
    'STYT-892410': '123456',
    'bacsitu@sotayyte.vn': '123456',
  };

  UserAccount? activeSession;
  UserAccount? biometricBoundAccount;

  @override
  Future<UserAccount> login({
    required String identifier,
    required String password,
    bool rememberMe = true,
  }) async {
    final expected = _passwords[identifier];
    if (expected == null) {
      throw Exception('Mã hồ sơ hoặc Email/SĐT chưa được đăng ký trong hệ thống.');
    }
    if (expected != password) {
      throw Exception('Mật khẩu không chính xác. Vui lòng kiểm tra lại.');
    }

    final user = UserAccount(
      id: 'usr-demo-01',
      patientCode: 'STYT-892410',
      fullName: 'Bác sĩ Trần Tuấn Tú',
      primaryContact: 'bacsitu@sotayyte.vn',
      passwordHash: 'hash',
      salt: 'salt',
      createdAt: DateTime.now(),
    );

    if (rememberMe) {
      activeSession = user;
    }
    biometricBoundAccount = user;
    return user;
  }

  @override
  Future<UserAccount?> getActiveSession() async => activeSession;

  @override
  Future<bool> checkAccountExists(String identifier) async =>
      _passwords.containsKey(identifier);

  @override
  Future<UserAccount?> getBiometricBoundAccount() async =>
      biometricBoundAccount;

  @override
  Future<String?> getLastLoginIdentifier() async => null;

  @override
  Future<bool> isDeviceAppLockEnabled() async => false;

  @override
  Future<void> resetPassword({
    required String identifier,
    required String newPassword,
  }) async {
    if (!_passwords.containsKey(identifier)) {
      throw Exception('Không tìm thấy tài khoản tương ứng.');
    }
    _passwords[identifier] = newPassword;
  }

  @override
  Future<PasswordRecoveryChallenge> sendPasswordRecoveryChallenge(
    String identifier,
  ) async {
    if (!_passwords.containsKey(identifier)) {
      throw Exception('Không tìm thấy hồ sơ y tế khớp với thông tin đã nhập.');
    }
    return PasswordRecoveryChallenge(
      verificationId: 'rec-test-01',
      maskedContact: 'bac***@sotayyte.vn',
      targetContact: identifier,
      sandboxOtpPreview: '654321',
    );
  }

  @override
  Future<void> verifyRecoveryAndResetPassword({
    required String identifier,
    required String verificationId,
    required String otpCode,
    required String newPassword,
  }) async {
    if (otpCode != '654321' && otpCode != '123456') {
      throw Exception('Mã xác minh danh tính không chính xác.');
    }
    _passwords[identifier] = newPassword;
  }

  @override
  Future<void> verifyPhoneOtpOnly({
    required String phoneNumber,
    required String verificationId,
    required String smsCode,
  }) async {}

  @override
  Future<UserAccount> verifyEmailSignupOtp({
    required String email,
    required String otpCode,
    required String password,
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    bool enableBiometric = false,
  }) async {
    return register(
      fullName: fullName,
      contact: email,
      password: password,
    );
  }

  @override
  Future<UserAccount> completePhoneProfileSetup({
    required String userId,
    required String fullName,
    String? bloodType,
    String? gender,
    String? dateOfBirth,
  }) async {
    return UserAccount(
      id: userId,
      patientCode: 'STYT-892410',
      fullName: fullName,
      primaryContact: '0912345678',
      passwordHash: '',
      salt: '',
      bloodType: bloodType,
      gender: gender,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserAccount> updateUserProfile({
    required String userId,
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    String? emergencyContact,
    String? allergies,
    String? chronicConditions,
    String? height,
    String? weight,
    String? organDonor,
    String? avatarUrl,
    String? region,
    String? cccdNumber,
    String? bhytNumber,
    String? bhytFacility,
  }) async {
    return (await getActiveSession())!;
  }

  @override
  Future<Map<String, dynamic>?> getUserProfileDetails(String userId) async {
    return null;
  }

  @override
  String? peekSandboxOtp(String verificationId) => '123456';

  @override
  Future<UserProfile> loginAnonymous() async {
    return const UserProfile(
      id: 'guest-123',
      fullName: 'Bệnh nhân Khách',
      isPro: false,
    );
  }

  @override
  Future<UserProfile?> getCurrentUser() async => null;

  @override
  Future<UserProfile> linkAccount({required String email, required String password}) async => const UserProfile(id: 'l', fullName: 'L');

  @override
  Future<bool> checkProStatus() async => false;

  @override
  Future<void> logout() async {
    activeSession = null;
  }

  @override
  Future<UserAccount> register({
    required String fullName,
    required String contact,
    required String password,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    bool enableBiometric = false,
  }) async {
    _passwords[contact] = password;
    return UserAccount(
      id: 'new-id',
      patientCode: 'STYT-999999',
      fullName: fullName,
      primaryContact: contact,
      passwordHash: 'hash',
      salt: 'salt',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<String> sendPhoneOtp(String phoneNumber) async => 'mock-ver-123';

  @override
  Future<UserAccount> verifyPhoneOtp({
    required String phoneNumber,
    required String verificationId,
    required String smsCode,
  }) async {
    final user = UserAccount(
      id: 'phone-mock',
      patientCode: 'STYT-892410',
      fullName: 'Bệnh nhân ($phoneNumber)',
      primaryContact: phoneNumber,
      passwordHash: '',
      salt: '',
      createdAt: DateTime.now(),
    );
    activeSession = user;
    return user;
  }

  @override
  Future<UserAccount> signInWithSocialProvider({
    required String provider,
    String? idToken,
    String? accessToken,
  }) async {
    final isApple = provider.toLowerCase() == 'apple';
    final user = UserAccount(
      id: isApple ? 'apple-mock' : 'google-mock',
      patientCode: 'STYT-892410',
      fullName: isApple ? 'Bệnh nhân Apple' : 'Bệnh nhân Google',
      primaryContact: isApple ? 'apple_user@icloud.com' : 'google_user@gmail.com',
      passwordHash: '',
      salt: '',
      createdAt: DateTime.now(),
    );
    activeSession = user;
    return user;
  }

  @override
  Future<UserAccount> syncSupabaseUserSession({
    required String userId,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? provider,
  }) async {
    final user = UserAccount(
      id: userId,
      patientCode: 'STYT-892410',
      fullName: fullName ?? 'Bệnh nhân Test',
      primaryContact: email ?? 'test@example.com',
      passwordHash: '',
      salt: '',
      createdAt: DateTime.now(),
    );
    activeSession = user;
    return user;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sub-module 1.3: Flexible Login & Session Tests', () {
    late LoginViewModel viewModel;
    late MockLoginAuthRepository mockRepo;

    setUp(() {
      mockRepo = MockLoginAuthRepository();
      viewModel = LoginViewModel(authRepository: mockRepo);
    });

    test('Login with valid Patient Code (STYT-892410) succeeds', () async {
      viewModel.identifierController.text = 'STYT-892410';
      viewModel.passwordController.text = '123456';

      final success = await viewModel.signInWithEmailOrId();

      expect(success, isTrue);
      expect(viewModel.state.status, equals(LoginStatus.success));
      expect(viewModel.state.loggedInUser, isNotNull);
      expect(viewModel.state.loggedInUser!.patientCode, equals('STYT-892410'));
    });

    test('Login with valid Email succeeds', () async {
      viewModel.identifierController.text = 'bacsitu@sotayyte.vn';
      viewModel.passwordController.text = '123456';

      final success = await viewModel.signInWithEmailOrId();

      expect(success, isTrue);
      expect(viewModel.state.status, equals(LoginStatus.success));
    });

    test('Login with incorrect password fails with error message', () async {
      viewModel.identifierController.text = 'STYT-892410';
      viewModel.passwordController.text = 'WrongPassword';

      final success = await viewModel.signInWithEmailOrId();

      expect(success, isFalse);
      expect(viewModel.state.status, equals(LoginStatus.error));
      expect(viewModel.state.errorMessage, contains('không chính xác'));
    });

    test('Login with unregistered account fails', () async {
      viewModel.identifierController.text = 'STYT-999000';
      viewModel.passwordController.text = '123456';

      final success = await viewModel.signInWithEmailOrId();

      expect(success, isFalse);
      expect(viewModel.state.status, equals(LoginStatus.error));
      expect(viewModel.state.errorMessage, contains('chưa được đăng ký'));
    });

    test('Guest Mode login creates guest session', () async {
      final success = await viewModel.continueAsGuestOffline();

      expect(success, isTrue);
      expect(viewModel.state.status, equals(LoginStatus.success));
      expect(viewModel.state.loggedInUser!.isGuest, isTrue);
    });

    test('Password reset and subsequent login with new password succeeds', () async {
      // 1. Reset password
      final resetOk = await viewModel.resetPassword(
        identifier: 'STYT-892410',
        newPassword: 'BrandNewPassword2026!',
      );
      expect(resetOk, isTrue);

      // 2. Old password should fail
      viewModel.identifierController.text = 'STYT-892410';
      viewModel.passwordController.text = '123456';
      final oldLoginSuccess = await viewModel.signInWithEmailOrId();
      expect(oldLoginSuccess, isFalse);

      // 3. New password should succeed
      viewModel.passwordController.text = 'BrandNewPassword2026!';
      final newLoginSuccess = await viewModel.signInWithEmailOrId();
      expect(newLoginSuccess, isTrue);
    });

    test('Auto-login check recognizes active session', () async {
      expect(await viewModel.checkAutoLogin(), isFalse);

      // Log in with rememberMe = true
      viewModel.identifierController.text = 'STYT-892410';
      viewModel.passwordController.text = '123456';
      await viewModel.signInWithEmailOrId();

      // Check auto-login now
      final autoLoginOk = await viewModel.checkAutoLogin();
      expect(autoLoginOk, isTrue);
    });

    test('Biometric sign in succeeds with active session or credentials', () async {
      final successBiometricService = MockSuccessBiometricService();
      final bioViewModel = LoginViewModel(
        authRepository: mockRepo,
        biometricService: successBiometricService,
      );

      bioViewModel.identifierController.text = 'STYT-892410';
      bioViewModel.passwordController.text = '123456';

      final success = await bioViewModel.signInWithBiometrics();
      expect(success, isTrue);
      expect(bioViewModel.state.status, equals(LoginStatus.success));
      expect(bioViewModel.state.loggedInUser?.patientCode, equals('STYT-892410'));
    });

    test('Biometric sign in fails when biometric hardware is unavailable or cancelled', () async {
      final failingBiometricService = MockFailingBiometricService();
      final bioViewModel = LoginViewModel(
        authRepository: mockRepo,
        biometricService: failingBiometricService,
      );

      final success = await bioViewModel.signInWithBiometrics();
      expect(success, isFalse);
      expect(bioViewModel.state.status, equals(LoginStatus.error));
      expect(bioViewModel.state.errorMessage, contains('Thiết bị không hỗ trợ'));
    });
  });
}

