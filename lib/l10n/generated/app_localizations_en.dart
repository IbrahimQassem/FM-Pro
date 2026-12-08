// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get episodeProgress => 'Episode progress';

  @override
  String get episodeDurationUnknown => 'Duration unavailable';

  @override
  String get episodeSeekUnavailable =>
      'Seeking is unavailable for this episode';

  @override
  String get workingStreamsFilter => 'Working streams';

  @override
  String get workingStreamsHint =>
      'Last checked within 45 minutes. Playback on your device may differ.';

  @override
  String get workingStreamsEmptyTitle =>
      'No recently working streams match these filters';

  @override
  String get workingStreamsEmptyMessage =>
      'Unknown and archive stations remain available when you turn off this filter.';

  @override
  String get showAllStreamStates => 'Show all stream states';

  @override
  String get advertisementOpenLink => 'Visit sponsor — opens an external link';

  @override
  String get advertisementLinkFailed => 'Unable to open the sponsor link';

  @override
  String get appName => 'HudHud FM';

  @override
  String get splashTagline => 'Your stations, in one place';

  @override
  String get guestGreeting => 'Welcome, listener';

  @override
  String get onlineStatus => 'Connected';

  @override
  String get offlineStatus => 'Connection failed — try refreshing';

  @override
  String get notifications => 'Notifications';

  @override
  String get audioPlaybackNotificationChannelName => 'HudHud radio playback';

  @override
  String get audioPlaybackNotificationChannelDescription =>
      'Control the active radio stream from notifications and the lock screen';

  @override
  String get settings => 'Settings';

  @override
  String get comingSoon => 'Coming in a later step';

  @override
  String get account => 'Account';

  @override
  String get listenerInitial => 'L';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get createAccountTitle => 'Create a listener account';

  @override
  String get accountGuestNote =>
      'You can keep listening as a guest; an account is only required to interact.';

  @override
  String get displayName => 'Display name';

  @override
  String get displayNameValidation =>
      'Enter a name with at least two characters';

  @override
  String get email => 'Email';

  @override
  String get emailValidation => 'Enter a valid email address';

  @override
  String get password => 'Password';

  @override
  String get passwordValidation =>
      'Password must contain at least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get needAccount => 'No account? Create one';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get enterEmailFirst => 'Enter your email first';

  @override
  String get passwordResetSent =>
      'A password reset email was sent if the address is registered.';

  @override
  String get invalidCredentials => 'The sign-in details are incorrect';

  @override
  String get emailAlreadyInUse =>
      'This email is already used by another account';

  @override
  String get weakPassword => 'Choose a stronger password';

  @override
  String get accountNetworkError =>
      'The account service could not be reached. Try again.';

  @override
  String get accountUnavailable =>
      'This action cannot be completed now. Try later.';

  @override
  String get deleteAccountSectionTitle => 'Delete account and data';

  @override
  String get deleteAccountSectionMessage =>
      'You can permanently delete your account and its associated data from the app.';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountTitle => 'Permanently delete account?';

  @override
  String get deleteAccountWarning =>
      'This action is permanent and cannot be undone. You will not be able to recover the account after deletion completes.';

  @override
  String get deleteAccountDataScope =>
      'Your profile, comments, favorites, subscriptions, agreements, reports, and block list will be deleted.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get deleteAccountAcknowledgement =>
      'I understand that the account and data will be permanently deleted.';

  @override
  String get deleteAccountConfirm => 'Permanently delete account';

  @override
  String get accountDeleted => 'Your account and associated data were deleted.';

  @override
  String get accountReauthenticationFailed =>
      'The password is incorrect or you need to sign in again.';

  @override
  String get accountDeletionFailed =>
      'Account deletion could not be completed. The request was not considered complete; try again.';

  @override
  String episodeComments(Object title) {
    return 'Comments on $title';
  }

  @override
  String commentsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: 'One comment',
      zero: 'Comments',
    );
    return '$_temp0';
  }

  @override
  String get commentsLoadError =>
      'Comments could not be loaded. Check your connection and reopen the screen.';

  @override
  String get noCommentsYet =>
      'No comments yet. Be the first to share your thoughts.';

  @override
  String get signInToComment => 'Sign in to add a comment';

  @override
  String get writeComment => 'Write a respectful comment…';

  @override
  String get sendComment => 'Send comment';

  @override
  String get commentValidation =>
      'Write a comment between 1 and 1000 characters';

  @override
  String get commentSubmitError => 'The comment could not be sent. Try again.';

  @override
  String get editedComment => 'Edited';

  @override
  String get ugcTermsGateTitle => 'Participation terms required';

  @override
  String get ugcTermsGateMessage =>
      'Review and accept the participation terms before adding your first comment.';

  @override
  String get ugcReviewTerms => 'View participation terms';

  @override
  String get ugcTermsTitle => 'Participation and comment terms';

  @override
  String get ugcTermsIntro =>
      'By accepting, you agree to keep your contributions respectful, safe, and lawful.';

  @override
  String get ugcTermsRespectRule =>
      'Respect others. Do not post threats, harassment, or hateful content.';

  @override
  String get ugcTermsSafetyRule =>
      'Sexual, exploitative, or child-endangering content is prohibited.';

  @override
  String get ugcTermsPrivacyRule =>
      'Do not share personal information or impersonate another person.';

  @override
  String get ugcTermsSpamRule =>
      'Illegal content, spam, and deceptive promotion are prohibited.';

  @override
  String get ugcTermsModerationNotice =>
      'Violating contributions may be hidden or removed, and repeated violations may restrict the account.';

  @override
  String get ugcAcceptAndContinue => 'Accept and continue';

  @override
  String get ugcTermsSaveError =>
      'Your acceptance could not be saved. Check your connection and try again.';

  @override
  String get ugcTermsRequired =>
      'Accept the participation terms before sending a comment.';

  @override
  String get retryTerms => 'Check again';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get commentSafetyActions => 'Comment safety actions';

  @override
  String get reportComment => 'Report comment';

  @override
  String get reportUser => 'Report user';

  @override
  String get reportCommentTitle => 'Report a comment';

  @override
  String get reportCommentPrivacyNotice =>
      'The report will go to the moderation team. Your identity will not be shown to the comment author.';

  @override
  String get reportUserTitle => 'Report a user';

  @override
  String get reportUserPrivacyNotice =>
      'The moderation team will review this user\'s behavior and the related context. Your identity will not be shown to them.';

  @override
  String get reportReason => 'Report reason';

  @override
  String get reportReasonHarassment => 'Abuse or harassment';

  @override
  String get reportReasonHate => 'Hate or discrimination';

  @override
  String get reportReasonSexual => 'Sexual or exploitative content';

  @override
  String get reportReasonViolence => 'Threats or violence';

  @override
  String get reportReasonSpam => 'Spam or deception';

  @override
  String get reportReasonPrivacy => 'Privacy or impersonation';

  @override
  String get reportReasonOther => 'Other reason';

  @override
  String get reportDetailsOptional => 'Additional details (optional)';

  @override
  String get reportDetailsHint =>
      'Explain the issue without adding personal information.';

  @override
  String get submitReport => 'Submit report';

  @override
  String get commentReportSubmitted =>
      'The report was sent to the moderation team.';

  @override
  String get commentAlreadyReported =>
      'You have already reported this comment.';

  @override
  String get userReportSubmitted =>
      'The user report was sent to the moderation team.';

  @override
  String get userAlreadyReported =>
      'You have already reported this user from this comment.';

  @override
  String get blockUser => 'Block user';

  @override
  String get blockUserTitle => 'Block this comment author?';

  @override
  String blockUserConfirmation(Object name) {
    return 'All comments from $name will be hidden from your experience. Blocking does not remove them for others.';
  }

  @override
  String userBlocked(Object name) {
    return '$name was blocked and their comments were hidden.';
  }

  @override
  String get undo => 'Undo';

  @override
  String get signInForCommentSafetyActions =>
      'Sign in to report or block a user.';

  @override
  String get commentSafetyInvalid =>
      'This safety action cannot be applied to the comment.';

  @override
  String get commentSafetyError =>
      'The safety action could not be completed. Try again.';

  @override
  String get moderationPreferencesLoadError =>
      'Your block list could not be loaded safely. Check your connection and try again.';

  @override
  String get notificationAnnouncements => 'HudHud FM announcements';

  @override
  String get notificationsEnabled =>
      'Enabled; you will receive new HudHud FM announcements.';

  @override
  String get notificationsDisabled => 'Off; enable to opt into announcements.';

  @override
  String get notificationsDenied => 'Permission is denied in system settings.';

  @override
  String get notificationSetupError =>
      'Notification settings could not be updated now.';

  @override
  String get recentNotifications => 'Recently received';

  @override
  String get noRecentNotifications =>
      'No notifications were received in this session.';

  @override
  String get notificationSessionNote =>
      'This list only shows the current session; background notifications remain in the device notification center.';

  @override
  String get searchHint => 'Search by station, city, or frequency';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get allCities => 'All';

  @override
  String get availableStations => 'Available stations';

  @override
  String stationCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations',
      one: 'One station',
      zero: 'No stations',
    );
    return '$_temp0';
  }

  @override
  String get gridView => 'Grid view';

  @override
  String get listView => 'List view';

  @override
  String get live => 'LIVE';

  @override
  String get verifiedStation => 'Verified station';

  @override
  String subscribersCount(Object count) {
    return '$count subscribers';
  }

  @override
  String programsCount(Object count) {
    return '$count programs';
  }

  @override
  String get noStationsTitle => 'No stations available';

  @override
  String get noStationsMessage => 'Pull to refresh or try again later.';

  @override
  String get noSearchResultsTitle => 'No matching stations';

  @override
  String get noSearchResultsMessage =>
      'Try another station name, city, or frequency.';

  @override
  String get loadErrorTitle => 'Stations could not be loaded';

  @override
  String get loadErrorMessage => 'Check your connection and try again.';

  @override
  String get firebaseSetupTitle => 'Development Firebase is not configured';

  @override
  String get firebaseSetupMessage =>
      'Add the Android development Firebase configuration, then restart the app.';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get advertisement => 'Advertisement';

  @override
  String get profileImage => 'Profile image';

  @override
  String stationLogo(Object name) {
    return '$name logo';
  }

  @override
  String playStation(Object name) {
    return 'Play $name';
  }

  @override
  String get contentUpdated => 'Content updated';

  @override
  String get unknownFrequency => 'Online radio';

  @override
  String get stationDetails => 'Station details';

  @override
  String get aboutStation => 'About the station';

  @override
  String get stationDescriptionFallback =>
      'Listen to the live stream and follow this station\'s latest programs.';

  @override
  String get subscribers => 'Subscribers';

  @override
  String get programs => 'Programs';

  @override
  String get schedule => 'Schedule';

  @override
  String get featuredProgram => 'Featured program';

  @override
  String episodesCount(Object count) {
    return '$count episodes';
  }

  @override
  String get programsLoadErrorTitle => 'Programs could not be loaded';

  @override
  String get programsLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get noProgramsTitle => 'No programs available';

  @override
  String get noProgramsMessage =>
      'No programs have been published for this station yet.';

  @override
  String get cachedContentNotice =>
      'Showing saved content; reconnect to refresh.';

  @override
  String get scheduleLoadError => 'The broadcast schedule could not be loaded.';

  @override
  String get noScheduleForDay => 'No programs are scheduled for this day.';

  @override
  String get scheduleLive => 'NOW';

  @override
  String get scheduleNext => 'NEXT';

  @override
  String get scheduleUpcoming => 'UPCOMING';

  @override
  String get scheduleEnded => 'ENDED';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get aboutProgram => 'About the program';

  @override
  String presentedBy(Object name) {
    return 'Presented by $name';
  }

  @override
  String programTime(Object end, Object start) {
    return 'From $start to $end';
  }

  @override
  String programEpisodesTitle(Object count) {
    return 'Program episodes ($count)';
  }

  @override
  String get noEpisodesMessage =>
      'No episodes have been published for this program yet.';

  @override
  String minutesCount(Object count) {
    return '$count min';
  }

  @override
  String playEpisode(Object title) {
    return 'Play episode $title';
  }

  @override
  String get totalPlays => 'Plays';

  @override
  String get playNow => 'Listen now';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get stop => 'Stop';

  @override
  String get connecting => 'Connecting to the stream…';

  @override
  String nowPlaying(String stationName) {
    return 'On air now — $stationName';
  }

  @override
  String get playbackPaused => 'Playback paused';

  @override
  String get playbackErrorShort => 'Stream unavailable';

  @override
  String get playbackErrorMessage =>
      'The station stream could not be reached. Check your connection or try again.';

  @override
  String get retryPlayback => 'Retry playback';

  @override
  String get closePlayer => 'Close player';

  @override
  String get listenLive => 'Listen to the live stream';

  @override
  String get stationInformation => 'Station information and details';

  @override
  String get onlineStation => 'Online radio';

  @override
  String get terrestrialBroadcast => 'Terrestrial FM';

  @override
  String get terrestrialOnlyNotice =>
      'This station broadcasts on terrestrial FM only and is not currently available for online streaming.';

  @override
  String terrestrialFrequencyNotice(String frequency) {
    return 'This station currently broadcasts on terrestrial frequency $frequency only.';
  }

  @override
  String get streamAvailable => 'Stream available';

  @override
  String get streamAvailableBackup => 'Stream available via backup source';

  @override
  String get streamUnstable => 'Stream unstable';

  @override
  String get streamTemporarilyStopped => 'Stream temporarily stopped';

  @override
  String get streamNoticeTitle => 'Live Stream Notice:';

  @override
  String get streamNoticeDisclaimer =>
      'The live broadcast of this station is currently stopped by the radio source itself. HudHud FM is a relay platform and is not responsible for technical outages originating from station studios. You can try reconnecting or listen to the archive of recorded programs and episodes.';

  @override
  String get streamUnverifiedStatus => 'Unable to verify stream status';

  @override
  String get streamNoOnlineSource => 'No online stream available';

  @override
  String get streamDeviceConnectionError =>
      'Unable to connect from your device';

  @override
  String get tryListening => 'Try listening';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerOff => 'Turn off timer';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get liveBroadcast => 'Live broadcast';

  @override
  String get viewStationDetails => 'Station details & schedule';

  @override
  String get nextStation => 'Next station';

  @override
  String get previousStation => 'Previous station';

  @override
  String get streamQualityHq => 'HQ Digital Stream';

  @override
  String get emailVerificationTitle => 'Verify your email';

  @override
  String get emailVerificationMessage =>
      'Enter the six-digit code sent to your email. The code expires after 10 minutes.';

  @override
  String get emailVerificationMissingEmail =>
      'This provider did not return an email. Enter an email you can access before requesting a code.';

  @override
  String get verificationCode => 'Verification code';

  @override
  String get verificationCodeValidation => 'Enter the six-digit code.';

  @override
  String get verifyEmail => 'Verify email';

  @override
  String get sendVerificationCode => 'Send verification code';

  @override
  String get resendVerificationCode => 'Resend code';

  @override
  String get verificationCodeSent =>
      'A new verification code was sent. Check your inbox and spam folder.';

  @override
  String get emailVerifiedMessage => 'Your email was verified successfully.';

  @override
  String get socialSignInDivider => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithFacebook => 'Continue with Facebook';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get linkedSignInMethods => 'Linked sign-in methods';

  @override
  String get linkAnotherMethod => 'Link another sign-in method';

  @override
  String get providerLinked => 'The sign-in method was linked to your account.';

  @override
  String get socialDeleteReauthentication =>
      'You will confirm your identity using your linked sign-in provider before deletion.';

  @override
  String get invalidVerificationCode => 'The verification code is incorrect.';

  @override
  String get expiredVerificationCode =>
      'The verification code expired. Request a new one.';

  @override
  String get verificationRateLimited =>
      'Too many requests or attempts. Wait before trying again.';

  @override
  String get verificationSignInRequired =>
      'Your email is verified. Sign out, then sign in again to continue.';

  @override
  String get verificationDeliveryFailed =>
      'The verification email could not be sent. Try again later.';

  @override
  String get providerCancelled => 'Sign-in was cancelled.';

  @override
  String get providerFailed =>
      'The sign-in provider could not complete the request.';

  @override
  String get providerNotConfigured =>
      'This sign-in method is not configured yet.';

  @override
  String get providerAlreadyLinked => 'This sign-in method is already linked.';

  @override
  String get accountConflict =>
      'This email belongs to another sign-in method. Sign in with the existing method, then link this one from your account.';

  @override
  String get verifyEmailToComment =>
      'Verify your email to comment or use safety actions';

  @override
  String get mascotEmptyCommentsTitle => 'No comments yet';

  @override
  String get mascotEmptyCommentsSubtitle =>
      'Be the first to share your thoughts and start the conversation!';

  @override
  String get mascotEmptySearchTitle => 'No matching results found';

  @override
  String get mascotEmptySearchSubtitle =>
      'Try searching for a different station name or category.';

  @override
  String get mascotOfflineTitle => 'Stream connection lost';

  @override
  String get mascotOfflineSubtitle =>
      'Radio signal was interrupted. Check your internet connection and try again.';

  @override
  String get mascotEmptyFavoritesTitle => 'Your favorites list is empty';

  @override
  String get mascotEmptyFavoritesSubtitle =>
      'Add your favorite stations to access them anytime with one tap.';

  @override
  String get mascotUgcGuidelinesBadge =>
      'Hudhud Guidelines for a respectful community';

  @override
  String get favoritesFilter => 'Favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get signInToFavoritePrompt => 'Sign in to save stations to favorites';

  @override
  String get verifyEmailToFavoritePrompt =>
      'Verify your email to save stations to favorites';

  @override
  String get favoriteAddedMessage => 'Station added to favorites';

  @override
  String get favoriteRemovedMessage => 'Station removed from favorites';

  @override
  String get favoriteActionFailed => 'Could not update favorites. Try again.';

  @override
  String get ugcGuidelinesMenu => 'Community & Safety Guidelines';

  @override
  String get ugcGuidelinesSubtitle =>
      'Community standards and acceptable conduct';

  @override
  String get onboardingTitle1 => 'Welcome to Hudhud FM';

  @override
  String get onboardingSubtitle1 =>
      'Your premier gateway to Yemeni radio stations with crystal clear sound wherever you are.';

  @override
  String get onboardingTitle2 => 'Your Favorites at Hand';

  @override
  String get onboardingSubtitle2 =>
      'Save your favorite stations with one tap to access them quickly anytime with ease.';

  @override
  String get onboardingTitle3 => 'Shows, Episodes & Community';

  @override
  String get onboardingSubtitle3 =>
      'Listen to recorded episodes, join the discussion, and enjoy a safe radio community.';

  @override
  String get startListening => 'Start Listening Now';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get appTour => 'App Tour';

  @override
  String get appTourSubtitle => 'Explore the features of Hudhud FM';

  @override
  String get shareStation => 'Share Station';

  @override
  String get shareEpisode => 'Share Episode';

  @override
  String shareStationMessage(String stationName, String url) {
    return 'Listen now to $stationName on Hudhud FM 📻🇾🇪\n$url';
  }

  @override
  String shareEpisodeMessage(String episodeTitle, String programTitle,
      String stationName, String url) {
    return 'Listen to \"$episodeTitle\" from $programTitle - $stationName on Hudhud FM 🎙️\n$url';
  }

  @override
  String get mascotEmptyNotificationsTitle => 'No new notifications';

  @override
  String get mascotEmptyNotificationsSubtitle =>
      'We will notify you about live broadcasts and new shows as soon as they are available.';

  @override
  String get settingsTitle => 'Settings & Account';

  @override
  String get accountSectionTitle => 'Listener Account';

  @override
  String get appSectionTitle => 'App & Community';

  @override
  String get legalSectionTitle => 'About & Info';

  @override
  String get guestAccountTitle => 'Welcome to Hudhud FM';

  @override
  String get guestAccountSubtitle =>
      'Sign in to sync your favorite stations and join the radio community.';

  @override
  String get signInOrRegister => 'Sign In / Create Account';

  @override
  String get verifiedAccountBadge => 'Verified Account';

  @override
  String get manageAccount => 'Manage Account Details';

  @override
  String get shareAppTitle => 'Invite a Friend & Share App';

  @override
  String get shareAppSubtitle =>
      'Share Hudhud FM with your friends and radio lovers';

  @override
  String shareAppMessage(String storeUrl, String webUrl) {
    return '📻 HudHud FM — All of Yemen\'s Radios .. In One Place 🇾🇪✨\n\nStream all Yemeni radio stations and podcasts in one place with crystal-clear audio wherever you are.\n\n📱 Download the mobile app:\n$storeUrl\n\n🌐 Or listen live on the web:\n$webUrl';
  }

  @override
  String get rateAppTitle => 'Rate App';

  @override
  String get rateAppSubtitle =>
      'Your feedback helps us continue improving Hudhud FM';

  @override
  String get rateAppDialogTitle => 'How is your experience with Hudhud FM?';

  @override
  String get rateAppDialogPrompt =>
      'Select stars to rate your listening experience';

  @override
  String get rateAppSubmit => 'Submit Rating';

  @override
  String get rateAppThankYou =>
      'Thank you for your wonderful rating and support!';

  @override
  String get rateAppOnStore => 'Rate on App Store';

  @override
  String get rateAppSendFeedback => 'Send Feedback';

  @override
  String get rateAppFeedbackHint =>
      'Share your feedback or suggestions to improve the app...';

  @override
  String get rateAppAddComment => 'Add a comment or note';

  @override
  String get aboutAppTitle => 'About Hudhud FM';

  @override
  String get aboutAppSubtitle => 'Brand story, app version, and legal info';

  @override
  String get appVersionLabel => 'Version';

  @override
  String get aboutAppDescription =>
      'Hudhud FM is your premier guide to listening to Yemeni radio stations with crystal-clear digital streaming, program episodes, and engaging community discussions.';

  @override
  String allRightsReserved(String year) {
    return 'All rights reserved © $year Hudhud FM';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get takePhoto => 'Take Photo with Camera';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get chooseMascotAvatar => 'Hudhud Mascots';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get currentSignInMethod => 'Current Sign-In Method';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get registerNow => 'Register Now';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signInNow => 'Sign In';

  @override
  String get deleteAccountDiscrete => 'Permanently delete account and data';

  @override
  String get pickAvatarPrompt => 'Choose profile avatar';

  @override
  String get imagePickError =>
      'Unable to open or select image. Please check permissions.';

  @override
  String get takeProfilePhoto => 'Take a photo';

  @override
  String get chooseProfilePhoto => 'Choose from gallery';

  @override
  String get profileImagePickFailed =>
      'Could not open this image. Check photo or camera access and try again.';

  @override
  String get profileImageTooLarge =>
      'Choose a smaller photo. Profile images must be under 1 MB.';

  @override
  String get profileUpdateFailed =>
      'Could not save your profile. Check your connection and photo, then try again.';

  @override
  String get followStation => 'Follow station';

  @override
  String get unfollowStation => 'Following · Unfollow';

  @override
  String get followSaving => 'Saving…';

  @override
  String get stationEpisodeAlerts => 'New episode alerts';

  @override
  String get stationEpisodeAlertsDescription =>
      'Notify me when this station publishes an episode.';

  @override
  String get stationAlertsDenied =>
      'Notifications are not allowed on this device. You are still following the station.';

  @override
  String get signInToFollow => 'Sign in to follow stations';

  @override
  String get verifyToFollow => 'Verify your email to follow stations';

  @override
  String get followSaved => 'Station preference saved';

  @override
  String get followFailed => 'Could not save. Please try again.';

  @override
  String get followRetry => 'Retry';

  @override
  String get followOffline => 'Showing saved information. Connect to refresh.';

  @override
  String get myStations => 'My Stations';

  @override
  String get myStationsEmpty => 'Stations you follow will appear here.';

  @override
  String get followStationUnavailable =>
      'This station is currently unavailable.';

  @override
  String get alertContentUnavailable => 'This episode is no longer available.';

  @override
  String get shareFailed => 'Could not open sharing. Please try again.';

  @override
  String get preferencesSectionTitle => 'App Preferences';

  @override
  String get languageSettingTitle => 'Language';

  @override
  String get languageArabic => 'العربية (Arabic)';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSettingTitle => 'Appearance';

  @override
  String get themeSettingLight => 'Light';

  @override
  String get themeSettingDark => 'Dark';

  @override
  String get themeSettingSystem => 'System Default';

  @override
  String get chooseLanguage => 'Select Language';

  @override
  String get chooseTheme => 'Select Appearance';

  @override
  String get dataSaverTitle => 'Data Saver Mode';

  @override
  String get dataSaverSubtitle =>
      'Reduce mobile data usage for audio and images';

  @override
  String get contactUsTitle => 'Contact Us';

  @override
  String get contactUsSubtitle =>
      'Get in touch with support and our social channels';

  @override
  String get contactUsVia => 'Contact us via';

  @override
  String get appSlogan =>
      'The ideal destination for fans of radio and audio programs in Yemen';

  @override
  String get contactChannelWhatsapp => 'WhatsApp';

  @override
  String get contactChannelMobile => 'Call Us';

  @override
  String get contactChannelEmail => 'Email';

  @override
  String get contactChannelFacebook => 'Facebook';

  @override
  String get contactChannelTwitter => 'X (Twitter)';

  @override
  String get contactChannelInstagram => 'Instagram';

  @override
  String get contactChannelWebsite => 'HudHud Web';

  @override
  String get launchError => 'Could not open link. Please try again.';

  @override
  String get forceUpdateTitle => 'Update Required';

  @override
  String get forceUpdateMessage =>
      'Please update the app to the latest version to continue using all features and improvements.';

  @override
  String get optionalUpdateTitle => 'Update Available';

  @override
  String get optionalUpdateMessage =>
      'A new version of HudHud FM is available. Update now to enjoy the latest features and performance improvements.';

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateLater => 'Later';

  @override
  String get stationSocialLinks => 'Links & Social Media';

  @override
  String get stationWebsite => 'Website';

  @override
  String get stationFacebook => 'Facebook';

  @override
  String get stationInstagram => 'Instagram';

  @override
  String get stationYoutube => 'YouTube';

  @override
  String get stationTwitter => 'X (Twitter)';

  @override
  String get stationWhatsapp => 'WhatsApp';

  @override
  String get contentLoadMore => 'Load more';

  @override
  String get contentPageScope =>
      'Showing a limited window. Refresh to return to the beginning.';

  @override
  String get contentPageError => 'This page could not be loaded. Try again.';

  @override
  String get contentLoading => 'Loading content…';
}
