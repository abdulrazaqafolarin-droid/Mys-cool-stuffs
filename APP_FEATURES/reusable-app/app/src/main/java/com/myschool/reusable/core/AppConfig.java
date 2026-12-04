package com.myschool.reusable.core;

/**
 * All server endpoints and app-wide constants recovered from
 * com.myschool.config.AppConstants (MySchool 4.0.2).
 *
 * Change BASE_URL / API_BASE to point at your own backend; every feature
 * repository in this library builds its URLs from these constants.
 */
public final class AppConfig {

    private AppConfig() {}

    public static final String BASE_URL = "http://myschool.ng/";
    public static final String API_BASE = BASE_URL + "api/";
    public static final String CLASSROOM = API_BASE + "classroom/";
    public static final String MEMBERS = API_BASE + "members/";
    public static final String PM = MEMBERS + "pm/";
    public static final String QUESTIONS = API_BASE + "questions/";
    public static final String APP = API_BASE + "app/";

    public static final String DEVICE_TYPE = "mobile";
    public static final String SOURCE = "mobile";

    // ---------------------------------------------------------------- auth
    public static final String LOGIN = MEMBERS + "login/";
    public static final String REGISTER = MEMBERS + "register/";
    public static final String PROFILE = MEMBERS + "profile/";
    public static final String EDIT_PROFILE = MEMBERS + "edit_profile";
    public static final String VALIDATE_CODE = APP + "validate_code";

    // ------------------------------------------------------------- content
    public static final String NEWS = API_BASE + "blog";
    public static final String EVENTS = API_BASE + "events";
    public static final String BROCHURE = CLASSROOM + "brochure";
    public static final String SERVER_TIME = API_BASE + "server_time";
    public static final String APP_INFO = APP + "app_details";

    // -------------------------------------------------------------- exams
    public static final String EXAM_RESULT = CLASSROOM + "exam_result";
    public static final String EXAM_RANKING = CLASSROOM + "exam_ranking";

    // ------------------------------------------------------- question bank
    public static final String NEW_QUESTION = CLASSROOM + "new_question";
    public static final String UPDATED_QUESTION = CLASSROOM + "updated_question";
    public static final String DELETED_QUESTION = CLASSROOM + "deleted_question";
    public static final String UPDATED_QUESTION_REF = CLASSROOM + "updated_question_ref";

    // -------------------------------------------------------------- orders
    public static final String ORDER_INFO = APP + "order_info";
    public static final String PAYMENT_CONFIG = API_BASE + "orders/payment_config";

    // --------------------------------------------------------- private msg
    public static final String PM_NOTIFICATION_COUNT = PM + "notification_count/";
    public static final String PM_INBOX = PM + "inbox_messages/";
    public static final String PM_VIEW_INBOX = PM + "inbox_messages/view/";
    public static final String PM_REPLY = PM + "reply/";
    public static final String PM_COMPOSE = PM + "compose/";
    public static final String PM_SENT = PM + "sent_messages/";
    public static final String PM_VIEW_SENT = PM + "sent_messages/view/";
    public static final String PM_CONTACTS = PM + "get_contact_list/";
    public static final String PM_DELETE_INBOX = PM + "inbox_messages/delete/";
    public static final String PM_DELETE_SENT = PM + "sent_messages/delete/";
    public static final String PM_CHANGE_STATUS = PM + "change_message_status/";

    // ---------------------------------------------------------------- FAQ
    public static final String FAQ_CATEGORIES = QUESTIONS + "categories";
    public static final String FAQ_CATEGORY_ITEMS = QUESTIONS + "category_items";
    public static final String FAQ_QUESTION = QUESTIONS;              // + id
    public static final String FAQ_USER_QUESTIONS = QUESTIONS + "user_questions";
    public static final String FAQ_STORE = QUESTIONS + "store";
    public static final String FAQ_EDIT = QUESTIONS + "edit";
    public static final String FAQ_DELETE = QUESTIONS + "delete";
    public static final String FAQ_NOTIFICATION = QUESTIONS + "change_notification_status";

    // ------------------------------------------------------------ syllabus
    public static final String SYLLABUS_JAMB = BASE_URL + "classroom/jamb-syllabus/";
    public static final String SYLLABUS_WAEC = BASE_URL + "classroom/waec-syllabus/";

    // ------------------------------------------------------------- exam UI
    /** Exam mode: 60 English questions, 40 for every other subject, 2 hours. */
    public static final int EXAM_ENGLISH_QUESTIONS = 60;
    public static final int EXAM_OTHER_QUESTIONS = 40;
    public static final long EXAM_DURATION_MS = 2 * 60 * 60 * 1000L;

    /** Practice mode: 20 English, 10 others, 35 minutes. */
    public static final int PRACTICE_ENGLISH_QUESTIONS = 20;
    public static final int PRACTICE_OTHER_QUESTIONS = 10;
    public static final long PRACTICE_DURATION_MS = 35 * 60 * 1000L;

    public static final int REQUIRED_SUBJECTS = 4;
    public static final int JAMB_MAX_SCORE = 400;
    /** question_categories._id for "English Language" in the shipped bank. */
    public static final int ENGLISH_SUBJECT_ID = 2;

    // ------------------------------------------------------------ prefs
    public static final String PREF_SESSION = "myschool_session";
    public static final String PREF_USER = "user_json";
    public static final String PREF_CUSTOM_SETTINGS = "custom_settings";
    public static final String PREF_DEVICE = "myschool_device";
    public static final String PREF_DEVICE_ID = "device_id";
    public static final String PREF_SYNC = "synchronization_pref";
    public static final String PREF_LAST_SYNC = "last_synchronization_date_time_pref";
    public static final String PREF_ORDER = "order_code_pref";
    public static final String PREF_ORDER_ID = "order_ID";
    public static final String PREF_ORDER_CODE = "order_code";
    public static final String PREF_ACTIVATION_AMOUNT = "activation_amount";
    public static final String PREF_APP = "app_settings_pref";
    public static final String PREF_APP_SETTINGS = "app_settings";

    // ------------------------------------------------------------ result
    public static final String KEY_STATUS = "status";
    public static final String KEY_MESSAGE = "message";
    public static final String KEY_DATA = "data";
    public static final String KEY_USER = "user";
    public static final String KEY_USER_ID = "user_id";
    public static final String KEY_CUSTOM_SETTINGS = "custom_settings";

    public static final String JAMB = "jamb";
    public static final String OTHERS = "others";

    // ------------------------------------------------------ service links
    public static final String[][] SERVICES = {
            {"Become a CBT Mobile App Reseller", "http://myschool.ng/jamb-cbt-mobile-app-agent"},
            {"Become a CBT Software Agent/Reseller", "http://myschool.ng/jamb-cbt-software-agent"},
            {"Become a Post-UTME Past Questions Agent", "http://myschool.ng/post-utme-past-questions-agent"},
            {"Search & Download Your Project Topics", "http://myschool.ng/materials"},
            {"Download JAMB CBT Practice Software + Activation Code", "http://myschool.ng/store/view/jamb-cbt-practice-software-full-activation"},
            {"Download JAMB CBT App for Android + Lifetime Activation", "http://myschool.ng/store/view/past-questions-answers-for-android-on-jamb-waec-neco-nabteb"},
            {"JAMB CBT software + Admission 101 + Activation Code", "http://myschool.ng/store/view/admission-101"},
            {"List of CBT Training Centres", "http://myschool.ng/list-of-cbt-training-centres"},
            {"Advertise on Myschool", "http://myschool.ng/advertising"},
            {"Contact Myschool", "http://myschool.ng/contact-us"}
    };
}
