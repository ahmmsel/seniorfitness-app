class Endpoint {
  Endpoint._();

  static const String baseUrl = 'https://seniorfitnes.com/api/';

  static const int receiveTimeout = 15000;
  static const int connectionTimeout = 15000;

  static const String register = 'auth/register';
  static const String login = 'auth/login';
  static const String googleSignIn = 'auth/google-signin';
  static const String appleSignIn = 'auth/apple-signin';
  static const String checkProfile = 'auth/check-profile';
  static const String forgotPassword = 'auth/forgot-password';
  static const String resetPassword = 'auth/reset-password';

  static const String meals = 'meals';
  static const String challenges = 'challenges';
  static const String workouts = 'workouts';
  static const String traineeProfile = 'trainee/profile';
  static const String traineePlans = 'trainee/plans';
  static String traineePlanById(String id) => 'trainee/plans/$id';
  static const String traineeLatestWorkoutProgress =
      'trainee/workouts/latest/progress';
  static const String traineeNotifications = 'trainee/notifications';

  static const String coachProfile = 'coach/profile';
  static const String coachAnalytics = 'coach/analytics';

  static const String coachTraineePlansPending = 'coach/trainee-plans/pending';
  static const String coachTraineePlansCompleted =
      'coach/trainee-plans/completed';

  // Coach-specific resources
  static const String coachMeals = 'coach/meals';
  static const String coachExercises = 'coach/exercises';
  static const String coachWorkouts = 'coach/workouts';

  static const String plans = 'plans';
  static String planById(String id) => 'plans/$id';
  static String planSyncItems(String id) => 'plans/$id/sync-items';

  static const String coachPurchases = 'coach/purchases';
  static const String coachNotifications = 'coach/notifications';
  static const String chats = 'chats';
  static const String latestChats = 'chats/latest';
  static const String startChat = 'chats/start';
  static String chatDetails(String id) => 'chats/$id';
  static String sendMessage(String id) => 'chats/$id/message';
  static String markChatRead(String id) => 'chats/$id/read';
  static String chatDetail(String id) => 'chats/$id';
  static String chatMessages(String id) => 'chats/$id/messages';
  static String coachPurchaseDetail(String id) => 'coach/purchases/$id';
  static String coachPurchaseComplete(String id) =>
      'coach/purchases/$id/complete';
  static const String coachPurchaseNotifications =
      'coach/purchases/notifications';
  static String coachPurchaseNotificationRead(String id) =>
      'coach/purchases/notifications/$id/read';

  // Discover
  static const String discoverCoaches = 'discover/coaches';
  static String discoverCoachDetail(int coachId) => 'discover/coaches/$coachId';

  // Coach portfolio
  static const String coachTransformations = 'transformations';
  static String coachTransformationById(String id) => 'transformations/$id';
  static const String coachCertificates = 'certificates';
  static String coachCertificateById(String id) => 'certificates/$id';

  // Purchases
  static const String purchases = 'purchases';
}
