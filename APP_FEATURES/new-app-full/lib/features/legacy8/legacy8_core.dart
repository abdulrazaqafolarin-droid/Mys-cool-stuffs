/// Shared constants for the recovered 8.2.2 feature set.
///
/// The live package inside the original APK is `package:my_school/`. These
/// route and endpoint names are taken from `NEW_APP_8.2.2_DART_AOT.md` and
/// `GENERATED/8.2.2-urls.txt`.
class Legacy8Endpoints {
  Legacy8Endpoints._();

  static const String baseUrl = 'https://myschool.ng/api';

  // Classroom / study
  static const String classroom = '/api/classroom';
  static const String subjects = '/api/classroom/subjects';
  static const String subjectsWithoutQuestions =
      '/api/classroom/subjects/without-questions';
  static const String novels = '/api/classroom/novels';
  static const String novelChapters = '/api/classroom/novels/chapters';
  static const String brochure = '/api/classroom/brochure';
  static const String topics = '/api/classroom/v2/topic';
  static const String topicQuestions = '/api/classroom/v2/topics-questions';
  static const String videoSubscriptions =
      '/api/classroom/v2/topics/video/subscriptions';
  static const String videos = '/api/classroom/videos';
  static const String videoFilter = '/api/classroom/video_filter';
  static const String topicVideoPageData =
      '/api/classroom/topics/video_page_data';

  // Home / dashboard
  static const String home = '/api/app/home';
  static const String desktopHomeFeeds = '/api/desktop-home-feeds';

  // Store / orders
  static const String shopStoreData = '/api/shop/store-data';
  static const String shopCheckout = '/api/shop/checkout';
  static const String shopVideoLessonsSubscription =
      '/api/shop/store-data/video-lessons-subscription';
  static const String memberOrders = '/api/orders/member/orders';
  static const String materials = '/api/materials';
  static const String materialDownloads = '/api/materials/downloads';
  static const String postUtmePastQuestions =
      '/api/materials/post-utme-past-questions';

  // Marketplace
  static const String marketplace = '/api/marketplace';
  static const String memberMarketplace = '/api/marketplace/member/marketplace';
  static const String memberMarketplaceCreate =
      '/api/marketplace/member/marketplace/create';

  // Connect / chat / members
  static const String members = '/api/members';
  static const String memberMessages = '/api/members/messages';
  static const String compose = '/api/members/v2/compose';
  static const String friends = '/api/members/friends';
  static const String friendRequests = '/api/members/friend-requests';
  static const String acceptRequest = '/api/members/accept-request';
  static const String ignoreRequest = '/api/members/ignore-request';
  static const String blockedUsers = '/api/members/v2/blocked-users';
  static const String block = '/api/members/v2/block';
  static const String unblock = '/api/members/v2/unblock';
  static const String isBlocked = '/api/members/v2/is-blocked';

  // Groups
  static const String groups = '/api/groups';
  static const String memberGroups = '/api/groups/member/groups';
}

class Legacy8Routes {
  Legacy8Routes._();

  // Study
  static const String novels = '/study/novels';
  static const String novelSummary = '/study/novels/summary';
  static const String novelChapterSummary = '/study/novels/chapter/summary';
  static const String jambBrochure = '/study/jamb-brochure';
  static const String brochureDetails =
      '/study/brochure/:id/:category_slug/:course_id';
  static const String brochureCourse =
      '/study/brochure/course/:id/:category_slug';
  static const String notesSubjects = '/study/notes/subjects';
  static const String notesSubjectDetails =
      '/study/notes/subjects-details/:subject_id';
  static const String notesContent = '/study/notes/content/:topic_id/:topic_title';
  static const String pastQuestions = '/study/past-questions';
  static const String videoLessons = '/study/video-lessons/:id';
  static const String videoLesson = '/study/video-lesson/:id';

  // Store
  static const String store = '/store';
  static const String storeCategory = '/store/:id/:category';
  static const String storeCart = '/store/cart';
  static const String storeCheckout = '/store/checkout';
  static const String storeCbtAccess = '/store/cbt-access';
  static const String storeVideoLessons = '/store/video-lessons';
  static const String storePastQuestions = '/store/past-questions';
  static const String storeProjectMaterials = '/store/project-materials';
  static const String storeReseller = '/store/reseller';
  static const String storeResellerDetails =
      '/store/reseller/:id/:type/:isMobile';
  static const String storePayment = '/store/payment/:orderId';

  // Marketplace
  static const String marketplace = '/marketplace';
  static const String marketplaceSlug = '/marketplace/:slug';
  static const String marketplaceAccount = '/account/marketplace';
  static const String marketplaceCreateAds = '/account/marketplace/create-ads';
  static const String marketplaceEdit =
      '/marketplace/member/marketplace/edit/';
  static const String marketplaceUpdateStock =
      '/marketplace/member/marketplace/update-stock/';
  static const String marketplaceDelete =
      '/marketplace/member/marketplace/delete/';

  // Connect / chat
  static const String connect = '/account/connect';
  static const String chatsTab = '/chats/:tab';
  static const String chatMessages = '/chats/messages/:friendId';
  static const String groupsChats = '/groups-chats';
  static const String connectChatsTab = '/connect/chats/:tab';

  // Groups
  static const String groups = '/groups';
  static const String groupDetail = '/groups/:slug/:id';
  static const String groupAdminProfile = '/groups/admin/profile/:id';
  static const String groupGallery = '/groups/gallery/:slug';
  static const String groupMemberProfile = '/groups/member/:slug';
  static const String groupProfile = '/groups/profile/:id/:slug';

  // Home / dashboard
  static const String home = '/home';
  static const String mainTab = '/main/:tab';
  static const String mainNovels = '/main/novels';
}

/// Convenience helper for the most common query parameters used by the live
/// MySchool API.
Map<String, String> legacyQuery({
  int? limit,
  int? offset,
  String? source,
  String? deviceType,
}) {
  return {
    if (limit != null) 'limit': '$limit',
    if (offset != null) 'offset': '$offset',
    if (source != null) 'source': source,
    if (deviceType != null) 'device_type': deviceType,
  };
}
