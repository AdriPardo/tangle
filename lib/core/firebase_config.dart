import 'package:firebase_core/firebase_core.dart';

/// Keys of the Firebase project, one app per platform.
///
/// Empty means "not configured": the game does not start Firebase and sends
/// nothing. Fill each block from the files the Firebase console gives:
///
/// * iOS, `GoogleService-Info.plist`: `API_KEY`, `GOOGLE_APP_ID`,
///   `GCM_SENDER_ID`, `PROJECT_ID`.
/// * Android, `google-services.json`: `client[0].api_key[0].current_key`,
///   `client[0].client_info.mobilesdk_app_id`, `project_info.project_number`,
///   `project_info.project_id`.
///
/// These values identify the app to Firebase. They are not secrets, and the
/// native config files are not needed because the options are passed here.
abstract final class FirebaseConfig {
  static const FirebaseKeys ios = FirebaseKeys(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    iosBundleId: 'com.tangleapp.game',
  );

  static const FirebaseKeys android = FirebaseKeys(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
  );
}

class FirebaseKeys {
  const FirebaseKeys({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    this.iosBundleId,
  });

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String? iosBundleId;

  bool get isComplete =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  /// Null until every key is filled in.
  FirebaseOptions? get options => isComplete
      ? FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: messagingSenderId,
          projectId: projectId,
          iosBundleId: iosBundleId,
        )
      : null;
}
