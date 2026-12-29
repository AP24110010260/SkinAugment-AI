import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Official Serverpod email identity provider endpoint supporting OTP sign-up,
/// sign-in, and verification. In development, codes print to server logs; on
/// Serverpod Cloud staging/production they are sent by the managed email service.
class EmailIdpEndpoint extends EmailOtpIdpBaseEndpoint {}
