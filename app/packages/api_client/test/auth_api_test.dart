import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for AuthApi
void main() {
  final instance = ApiClient().getAuthApi();

  group(AuthApi, () {
    //Future forgotPassword(ForgotPasswordRequest forgotPasswordRequest) async
    test('test forgotPassword', () async {
      // TODO
    });

    //Future<MeDto> getMe() async
    test('test getMe', () async {
      // TODO
    });

    //Future<TokenPair> googleSignIn(GoogleSignInRequest googleSignInRequest) async
    test('test googleSignIn', () async {
      // TODO
    });

    //Future<TokenPair> login(LoginRequest loginRequest) async
    test('test login', () async {
      // TODO
    });

    //Future logout(RefreshRequest refreshRequest) async
    test('test logout', () async {
      // TODO
    });

    //Future<TokenPair> refreshToken(RefreshRequest refreshRequest) async
    test('test refreshToken', () async {
      // TODO
    });

    //Future<TokenPair> register(RegisterRequest registerRequest) async
    test('test register', () async {
      // TODO
    });

    //Future requestEmailVerification() async
    test('test requestEmailVerification', () async {
      // TODO
    });

    //Future resetPassword(ResetPasswordRequest resetPasswordRequest) async
    test('test resetPassword', () async {
      // TODO
    });

    //Future verifyEmail(TokenRequest tokenRequest) async
    test('test verifyEmail', () async {
      // TODO
    });

  });
}
