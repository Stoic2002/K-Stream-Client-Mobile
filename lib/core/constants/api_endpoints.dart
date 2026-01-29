/// API endpoint constants
class ApiEndpoints {
  ApiEndpoints._();

  // ==================== AUTH ====================
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String profile = '/auth/profile';

  // ==================== DRAMAS ====================
  static const String dramas = '/dramas';
  static String dramaById(String id) => '/dramas/$id';
  static String dramaSeasonsById(String id) => '/dramas/$id/seasons';
  static String dramaReviewsById(String id) => '/dramas/$id/reviews';

  // ==================== SEASONS ====================
  static const String seasons = '/seasons';
  static String seasonById(String id) => '/seasons/$id';
  static String seasonEpisodes(String id) => '/seasons/$id/episodes';

  // ==================== EPISODES ====================
  static const String episodes = '/episodes';
  static String episodeById(String id) => '/episodes/$id';
  static String episodeComments(String id) => '/episodes/$id/comments';

  // ==================== GENRES ====================
  static const String genres = '/genres';

  // ==================== ACTORS ====================
  static const String actors = '/actors';
  static String actorById(String id) => '/actors/$id';

  // ==================== WATCHLIST ====================
  static const String watchlist = '/watchlist';
  static String watchlistByDrama(String dramaId) => '/watchlist/$dramaId';
  static String watchlistCheck(String dramaId) => '/watchlist/$dramaId/check';

  // ==================== HISTORY ====================
  static const String history = '/history';
  static String historyByEpisode(String episodeId) => '/history/$episodeId';

  // ==================== REVIEWS ====================
  static const String reviews = '/reviews';
  static String reviewById(String id) => '/reviews/$id';

  // ==================== COMMENTS ====================
  static const String comments = '/comments';
  static String commentById(String id) => '/comments/$id';
}
