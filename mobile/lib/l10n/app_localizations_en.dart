// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonBack => 'Back';

  @override
  String get a11yTitle => 'Accessibility';

  @override
  String get a11yLanguage => 'Language';

  @override
  String get a11yTheme => 'Theme';

  @override
  String get a11yThemeSystem => 'System';

  @override
  String get a11yThemeLight => 'Light';

  @override
  String get a11yThemeDark => 'Dark';

  @override
  String get a11yTextSize => 'Text size';

  @override
  String a11yPreview(String percent) {
    return 'Preview: art is long, life is short. ($percent)';
  }

  @override
  String get a11yInvert => 'Invert colors';

  @override
  String get a11yInvertHint => 'Artworks keep their true colors.';

  @override
  String get a11yPlainProfiles => 'Plain profiles';

  @override
  String get a11yPlainProfilesHint =>
      'Show every profile in the app\'s own look.';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDone => 'Done';

  @override
  String get drawerMenu => 'Menu';

  @override
  String get drawerSignOutLocalFailed => 'Couldn\'t remove the saved sign-in.';

  @override
  String get drawerSignOutServerFailed =>
      'Signed out on this device, but the server didn\'t confirm the sign-out.';

  @override
  String get drawerArtworks => 'Artworks';

  @override
  String get drawerChats => 'Chats';

  @override
  String get drawerAddArtwork => 'Add artwork';

  @override
  String get drawerFeedCity => 'Feed city';

  @override
  String get drawerAllPoland => 'All of Poland';

  @override
  String get drawerSearchPeople => 'Find people';

  @override
  String get drawerMyProfile => 'My profile';

  @override
  String get drawerWallpaper => 'Wallpaper';

  @override
  String get drawerEditProfile => 'Edit profile';

  @override
  String get drawerSigningOut => 'Signing out…';

  @override
  String get drawerSignOut => 'Sign out';

  @override
  String get uiAsyncEmpty => 'Nothing here yet.';

  @override
  String uiPageOf(int current, int count) {
    return '$current of $count';
  }

  @override
  String get uploadSizeMissing => 'Enter the artwork\'s size in cm.';

  @override
  String get uploadSendFailed =>
      'Couldn\'t send. Check your connection; your form is kept.';

  @override
  String get uploadPublish => 'Publish';

  @override
  String get uploadNewArtwork => 'new artwork';

  @override
  String get uploadRescan => 'scan again';

  @override
  String get uploadDescriptionLabel =>
      'description · first line is the title, #tags';

  @override
  String get uploadWidthLabel => 'width cm';

  @override
  String get uploadHeightLabel => 'height cm';

  @override
  String get uploadHeightFromScan =>
      'height from the scan\'s proportions · you can change it';

  @override
  String get uploadForSale => 'for sale';

  @override
  String get uploadJustShowing => 'just showing';

  @override
  String get uploadPriceLabel => 'price PLN · empty = negotiable';

  @override
  String get uploadCityLabel => 'city';

  @override
  String get uploadSending => 'Sending your artwork…';

  @override
  String get uploadPhotoFailed => 'Couldn\'t load the photo.';

  @override
  String get uploadTipsTitle => 'Photograph your artwork';

  @override
  String get uploadTipsSteps =>
      '1. Daylight, no flash.\n2. Lay the artwork on a dark, plain background.\n3. Hold the phone level above it, with the whole artwork in frame.';

  @override
  String get uploadTipsNote =>
      'Next you\'ll mark the artwork\'s corners and the app will straighten the photo.';

  @override
  String get uploadTakePhoto => 'Take a photo';

  @override
  String get uploadPickGallery => 'Choose from gallery';

  @override
  String get uploadCornersHint =>
      'Drag the corners onto the artwork\'s corners';

  @override
  String get uploadStraighten => 'Straighten';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get chatSelfProfile =>
      'This is your profile. You can\'t message yourself.';

  @override
  String get chatEmpty => 'Write the first message.';

  @override
  String get chatLoadError => 'Couldn\'t load the messages. Try again.';

  @override
  String get chatInputHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatPinnedArtwork => 'Artwork in message';

  @override
  String get chatUnpinArtwork => 'Unpin artwork';

  @override
  String get chatInboxTitle => 'Messages';

  @override
  String get chatInboxEmpty => 'No conversations yet.';

  @override
  String get chatInboxError => 'Couldn\'t load the conversations. Try again.';

  @override
  String get chatPurchaseInquiry => 'Purchase inquiry';

  @override
  String chatLikeHeader(String name) {
    return '$name liked';
  }

  @override
  String get chatLikeMessage => 'I like this piece.';

  @override
  String get feedLike => 'Like';

  @override
  String get feedLiked => 'Liked';

  @override
  String get feedLikeAlreadySent => 'You already liked this artwork.';

  @override
  String get feedLikeFailed => 'Couldn\'t like the artwork. Please try again.';

  @override
  String get chatReserve => 'Reserve';

  @override
  String get chatMarkSold => 'Mark as sold';

  @override
  String get chatNotSent => 'Not sent. Tap to retry.';

  @override
  String get chatSending => 'sending…';

  @override
  String get chatConfirmSoldTitle => 'Mark this artwork as sold?';

  @override
  String get chatConfirmReserveTitle => 'Reserve this artwork?';

  @override
  String get chatConfirmSoldBody =>
      'The artwork will no longer be shown as available.';

  @override
  String get chatConfirmReserveBody =>
      'The artwork will be marked as reserved.';

  @override
  String get chatMarkedSold => 'Artwork marked as sold.';

  @override
  String get chatReserved => 'Artwork reserved.';

  @override
  String get chatStatusForbidden =>
      'Only the artwork owner can change its status.';

  @override
  String get chatStatusGone => 'This artwork no longer exists.';

  @override
  String get chatStatusError =>
      'Couldn\'t update the artwork status. Try again.';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatYesterdayShort => 'yesterday';

  @override
  String chatPreviewMine(String body) {
    return 'You: $body';
  }

  @override
  String get searchHint => 'Search by @handle';

  @override
  String get searchPrompt => 'Type an @handle or a name.';

  @override
  String get searchEmpty => 'No one found.';

  @override
  String get searchError => 'Search failed. Try again.';

  @override
  String get authTagline => 'A place for art worth passing on.';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignUpSubtitle => 'Join to discover and share artwork.';

  @override
  String get authSignInSubtitle => 'Sign in to discover and share artwork.';

  @override
  String get authUsername => 'Username';

  @override
  String get authUsernameInvalid =>
      'Use 3–30 letters, numbers, underscores or periods.';

  @override
  String get authPassword => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authPasswordInvalid => 'Password must be 8–128 characters.';

  @override
  String get authPleaseWait => 'Please wait…';

  @override
  String get authSignUp => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authNoAccount => 'Don\'t have an account? Create one';

  @override
  String get authWrongCredentials => 'The username or password is incorrect.';

  @override
  String get authUsernameTaken => 'That username is already taken.';

  @override
  String get authInvalidInput =>
      'Enter a valid username and a password of 8–128 characters.';

  @override
  String authConnectTimeout(String url) {
    return 'Connection to $url timed out. Check the API address and backend.';
  }

  @override
  String authReceiveTimeout(String url) {
    return 'The API at $url did not respond in time.';
  }

  @override
  String authUnreachable(String url) {
    return 'Cannot reach $url. On a phone, use your computer\'s LAN IP.';
  }

  @override
  String get authSignUpFailed => 'Account creation failed. Try again.';

  @override
  String get authSignInFailed => 'Sign-in failed. Try again.';

  @override
  String get authSignUpSaveFailed =>
      'Your account could not be saved securely. Try again.';

  @override
  String get authSignInSaveFailed =>
      'Your sign-in could not be saved securely. Try again.';

  @override
  String get feedUntitled => 'Untitled';

  @override
  String get feedStatusAvailable => 'available';

  @override
  String get feedStatusReserved => 'reserved';

  @override
  String get feedStatusSold => 'sold';

  @override
  String get feedStatusNotForSale => 'not for sale';

  @override
  String feedPriceLine(String price, String status) {
    return '$price PLN · $status';
  }

  @override
  String get feedViewOnWall => 'View on your wall';

  @override
  String get feedSetWallpaper => 'Set as wallpaper';

  @override
  String get feedMessageArtist => 'Ask about this artwork';

  @override
  String get feedNoImage => 'This artwork has no image.';

  @override
  String get feedWallpaperSet => 'Wallpaper set.';

  @override
  String get feedWallpaperFailed => 'Couldn\'t set the wallpaper.';

  @override
  String get feedWallpaperAndroidOnly => 'Wallpapers work only on Android.';

  @override
  String get feedDetailArtist => 'artist';

  @override
  String get feedDetailCity => 'city';

  @override
  String get feedDetailSize => 'size';

  @override
  String get feedDetailPrice => 'price';

  @override
  String get feedDetailTags => 'tags';

  @override
  String get feedDetailDescription => 'description';

  @override
  String get feedOfferMessage => 'Would you consider selling this piece?';

  @override
  String feedOfferMessageWithPrice(String price) {
    return 'Would you consider selling this piece for $price PLN?';
  }

  @override
  String get feedOfferUnavailable => 'This artwork is no longer available.';

  @override
  String get feedOfferAlreadySent =>
      'You already sent an offer for this artwork.';

  @override
  String get feedOfferFailed => 'Couldn\'t send your offer. Please try again.';

  @override
  String get feedOfferSignIn => 'Sign in to make an offer';

  @override
  String get feedOfferSent => 'Offer sent';

  @override
  String get feedOfferToBuy => 'Offer to buy';

  @override
  String get feedOfferChecking => 'Checking offer status…';

  @override
  String get feedOfferCheckFailed =>
      'Couldn\'t check the offer status. Please try again.';

  @override
  String get feedLoadFailed => 'Couldn\'t load artworks. Please try again.';

  @override
  String get feedCityTitle => 'Where should artworks come from?';

  @override
  String get feedCityHint => 'This city first, then further away.';

  @override
  String get feedCityMine => 'My city';

  @override
  String get feedCityMineUnset => 'set it in profile settings';

  @override
  String get wallIntroTitle => 'Take a photo of your wall';

  @override
  String get wallIntroBody =>
      'This phone doesn\'t support AR. Take a straight-on photo of your wall and place the artwork on it.';

  @override
  String get wallTakePhoto => 'Take a photo';

  @override
  String get wallPickFromGallery => 'Choose from gallery';

  @override
  String get wallShare => 'Share';

  @override
  String get wallGestureHint => 'drag · two fingers: size and rotation';

  @override
  String get wallFrameNone => 'none';

  @override
  String get wallFrameBlack => 'black';

  @override
  String get wallFrameWhite => 'white';

  @override
  String get wallFrameOak => 'oak';

  @override
  String get wallFrameWalnut => 'walnut';

  @override
  String get wallFrameGold => 'gold';

  @override
  String get wallFrameMetal => 'metal';

  @override
  String get wallFrameMat => 'mat';

  @override
  String get wallFrameWhiteMat => 'white with mat';

  @override
  String get wallLoadFailed => 'Couldn\'t load the artwork. Please try again.';

  @override
  String get wallpaperSettingsTitle => 'Settings';

  @override
  String get wallpaperTitle => 'Wallpaper';

  @override
  String get wallpaperCurrent => 'Current wallpaper';

  @override
  String get wallpaperAutoTitle => 'Change wallpaper automatically';

  @override
  String get wallpaperAutoSubtitle => 'A random artwork from the feed.';

  @override
  String get wallpaperUnitMinutes => 'Minutes';

  @override
  String get wallpaperUnitHours => 'Hours';

  @override
  String get wallpaperUnitDays => 'Days';

  @override
  String get wallpaperInterval => 'Interval';

  @override
  String get wallpaperIntervalDecrease => 'Shorter interval';

  @override
  String get wallpaperIntervalIncrease => 'Longer interval';

  @override
  String wallpaperIntervalMinutes(int count) {
    return '$count min';
  }

  @override
  String wallpaperIntervalHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String wallpaperIntervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get wallpaperIntervalNote =>
      'Android may delay updates. The shortest interval is 15 minutes.';

  @override
  String get wallpaperLoadFailed => 'Couldn\'t load wallpaper settings.';

  @override
  String get wallpaperUpdateFailed => 'Couldn\'t update wallpaper settings.';

  @override
  String wallpaperSaveFailed(String error) {
    return 'Couldn\'t save wallpaper settings: $error';
  }

  @override
  String get wallpaperAndroidOnly =>
      'Automatic wallpapers are only available on Android.';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileMessage => 'Message';

  @override
  String get profileMessageAboutWork => 'Ask about this artwork';

  @override
  String get profileLoadError => 'Couldn\'t load the profile. Try again.';

  @override
  String get profileFollow => 'Follow';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileFollowSignIn => 'Sign in to follow.';

  @override
  String get profileFollowError =>
      'Something went wrong. Check your connection.';

  @override
  String profileWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artworks',
      one: '$count artwork',
    );
    return '$_temp0';
  }

  @override
  String profileForSaleCount(int count) {
    return '$count for sale';
  }

  @override
  String profileFollowersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '$count follower',
    );
    return '$_temp0';
  }

  @override
  String get profileOpenForCommissions => 'Open for commissions';

  @override
  String get profileSectionBio => 'About me';

  @override
  String get profileSectionPinned => 'Featured';

  @override
  String get profileSectionGallery => 'Gallery';

  @override
  String get profileSectionForSale => 'For sale';

  @override
  String get profileSectionLinks => 'Links';

  @override
  String get profileReserved => 'reserved';

  @override
  String profilePrice(String price) {
    return '$price PLN';
  }

  @override
  String profileLinkCopied(String link) {
    return 'Copied: $link';
  }

  @override
  String get profileAvatar => 'Profile picture';

  @override
  String get profileBanner => 'Banner';

  @override
  String get profileBannerPickWork => 'Which artwork for the banner?';

  @override
  String get profilePictureWrongType =>
      'This doesn\'t look like a JPEG, PNG or WebP image.';

  @override
  String get profilePictureTooBig => 'The image is too big (max 15 MB).';

  @override
  String get profilePictureUploadError => 'Couldn\'t upload the image.';

  @override
  String get profilePictureFromPhone => 'From your phone\'s gallery';

  @override
  String get profilePictureFromWork => 'One of my artworks';

  @override
  String get profileLayoutGrid => 'Grid';

  @override
  String get profileLayoutMasonry => 'Mosaic';

  @override
  String get profileLayoutColumn => 'Catalog';

  @override
  String get profileLayoutStrip => 'Strip';

  @override
  String get profilePinnedWorks => 'Featured artworks';

  @override
  String profilePinnedHint(int max) {
    return 'Up to $max artworks at the top of your profile. Saved right away.';
  }

  @override
  String get profilePinnedEmpty => 'Nothing featured yet.';

  @override
  String get profilePinnedChoose => 'Choose';

  @override
  String get profilePinnedSaveError => 'Couldn\'t save the featured artworks.';

  @override
  String get profileGalleryLayout => 'Gallery layout';

  @override
  String get profileGalleryColumns => 'Columns';

  @override
  String get profileGalleryGap => 'Space between artworks';

  @override
  String get profilePictures => 'Pictures';

  @override
  String get profilePicturesHint => 'They change right away, no saving needed.';

  @override
  String get profileAboutYou => 'About you';

  @override
  String get profileName => 'Name or nickname';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameHint => 'letters, digits, _ and .';

  @override
  String get profileHeadline => 'Headline';

  @override
  String get profileHeadlineHint => 'e.g. Oil, dust and slow afternoons';

  @override
  String get profileAffiliation => 'School, studio or city';

  @override
  String get profileAffiliationHint =>
      'e.g. Kraków Academy of Fine Arts · 2nd year';

  @override
  String get profileHomeCity => 'Your city';

  @override
  String get profileHomeCityHint =>
      'The feed shows artworks from nearby first.';

  @override
  String get profileCity => 'City';

  @override
  String get profileCityHint => 'pick from the list';

  @override
  String get profileCommissions => 'Commissions';

  @override
  String get profileCommissionsHint => 'A pulsing badge next to your picture';

  @override
  String profileLinksHint(int max) {
    return 'Portfolio, Instagram, shop. Up to $max.';
  }

  @override
  String profileLinkField(int number) {
    return 'Link $number';
  }

  @override
  String get profileSectionOrder => 'Section order';

  @override
  String get profileSectionOrderHint =>
      'Hold and drag. Sections you switch off disappear from your profile.';

  @override
  String get profileAvatarCircle => 'Circle';

  @override
  String get profileAvatarRounded => 'Soft';

  @override
  String get profileAvatarSquare => 'Square';

  @override
  String get profileAvatarArch => 'Arch';

  @override
  String get profileAvatarHexagon => 'Honeycomb';

  @override
  String get profileAvatarBlob => 'Blob';

  @override
  String get profileArtworkShape => 'Artwork shape';

  @override
  String get profileArtworkShapeHint =>
      'Applies to the gallery, featured and for sale.';

  @override
  String get profileArtworkSharp => 'Sharp corners';

  @override
  String get profileArtworkRounded => 'Rounded';

  @override
  String get profileArtworkArch => 'Window (arch)';

  @override
  String get profilePresets => 'Ready-made themes';

  @override
  String get profileFont => 'Font';

  @override
  String get profileColors => 'Colors';

  @override
  String get profileColorsHint =>
      'Drag in the picker: the preview changes live.';

  @override
  String get profileColorBackground => 'Background';

  @override
  String get profileColorText => 'Text';

  @override
  String get profileColorAccent => 'Accent';

  @override
  String profileColorPickerTitle(String color) {
    return 'Color: $color';
  }

  @override
  String get profileTexture => 'Background texture';

  @override
  String get profileTextureNone => 'Plain';

  @override
  String get profileTextureGrain => 'Grain';

  @override
  String get profileTextureDots => 'Dots';

  @override
  String get profileTextureGrid => 'Grid';

  @override
  String get profileContrastWarning =>
      'Text may be hard to read on this background.';

  @override
  String get profileContrastFix => 'Fix';

  @override
  String get profilePresetPaper => 'Paper';

  @override
  String get profilePresetTerracotta => 'Terracotta';

  @override
  String get profilePresetNight => 'Night';

  @override
  String get profilePresetPink => 'Pink';

  @override
  String get profilePresetArcade => 'Arcade';

  @override
  String get profilePresetSage => 'Sage';

  @override
  String get profilePresetInk => 'Ink';

  @override
  String get profilePresetSketchbook => 'Sketchbook';

  @override
  String get profilePresetMustard => 'Mustard';

  @override
  String get profilePresetLavender => 'Lavender';

  @override
  String get profilePresetRed => 'Red';

  @override
  String get profilePresetGraphite => 'Graphite';

  @override
  String get profileTabText => 'Text';

  @override
  String get profileTabStyle => 'Style';

  @override
  String get profileTabShapes => 'Shapes';

  @override
  String get profileTabGallery => 'Gallery';

  @override
  String get profileTabSections => 'Sections';

  @override
  String get profileSaved => 'Saved. Looks great!';

  @override
  String get profileUsernameTaken => 'This username is already taken.';

  @override
  String get profileInvalidFields =>
      'Check the fields: the username is 3–30 letters, digits, _ or ., and links start with https://';

  @override
  String get profileSaveError => 'Couldn\'t save. Check your connection.';

  @override
  String get profileLeaveTitle => 'Leave without saving?';

  @override
  String get profileLeaveBody =>
      'Your changes to the look and texts will be lost.';

  @override
  String get profileLeaveStay => 'Stay';

  @override
  String get profileLeaveGo => 'Leave';

  @override
  String get profileClosePreview => 'Close preview';

  @override
  String get profileRandomLook => 'Random look';

  @override
  String get profileFullPreview => 'Full preview';

  @override
  String get profileUndoChanges => 'Undo changes';

  @override
  String get profileYourProfile => 'Your profile';

  @override
  String get profileUnsaved => 'Unsaved changes';

  @override
  String get profileAllSaved => 'All saved';

  @override
  String get feedTipDetails => 'Tap the description to see the details';
}
