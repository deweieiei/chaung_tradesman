class Api {
  static const String baseUrl = 'http://110.171.128.44:9543/api';
  static const String wsUrl   = 'ws://110.171.128.44:9543/ws';

  // Auth
  static const String login        = '/auth/login';
  static const String register     = '/auth/register';
  static const String logout       = '/auth/logout';
  static const String refresh      = '/auth/refresh';
  static const String forgotPass   = '/auth/forgot-password';
  static const String verifyOtp    = '/auth/verify-otp';
  static const String resetPass    = '/auth/reset-password';
  static const String resendOtp    = '/auth/resend-otp';
  static const String me           = '/users/me';

  // Worker Profile
  static const String workerProfile = '/workers/me/profile';
  static const String workerSkills  = '/workers/me/skills';
  static const String workerAreas   = '/workers/me/areas';
  static const String workerLocation= '/workers/me/location';
  static const String workerStats   = '/workers/me/stats';
  static const String workerVerifyId= '/workers/me/verify-id';

  // Jobs
  static const String jobs          = '/jobs';
  static String jobDetail(int id)   => '/jobs/$id';
  static String applyJob(int id)    => '/jobs/$id/apply';

  // Matches
  static const String matches       = '/matches';
  static String matchDetail(int id) => '/matches/$id';
  static String startMatch(int id)  => '/matches/$id/start';
  static String cancelMatch(int id) => '/matches/$id/cancel';

  // Tickets
  static const String tickets         = '/tickets';
  static const String ticketPackages  = '/tickets/packages';
  static const String ticketPurchase  = '/tickets/purchase';
  static const String ticketPayments  = '/tickets/payments';

  // Skills & Provinces (lookup)
  static const String skills          = '/skills';
  static const String provinces       = '/provinces';
  static String districts(int pid)    => '/provinces/$pid/districts';

  // Chat
  static const String chatRooms          = '/chat/rooms';
  static String chatMessages(int rid)    => '/chat/rooms/$rid/messages';
  static String chatRoomRead(int rid)    => '/chat/rooms/$rid/read';

  // Notifications
  static const String notifications   = '/notifications';
  static const String notifReadAll    = '/notifications/read-all';
  static String notifRead(int id)     => '/notifications/$id/read';

  // Upload
  static const String uploadImage     = '/upload/image';
}
