import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @commonBack.
  ///
  /// In pl, this message translates to:
  /// **'Wstecz'**
  String get commonBack;

  /// No description provided for @a11yTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dostępność'**
  String get a11yTitle;

  /// No description provided for @a11yLanguage.
  ///
  /// In pl, this message translates to:
  /// **'Język'**
  String get a11yLanguage;

  /// No description provided for @a11yTheme.
  ///
  /// In pl, this message translates to:
  /// **'Motyw'**
  String get a11yTheme;

  /// No description provided for @a11yThemeSystem.
  ///
  /// In pl, this message translates to:
  /// **'Systemowy'**
  String get a11yThemeSystem;

  /// No description provided for @a11yThemeLight.
  ///
  /// In pl, this message translates to:
  /// **'Jasny'**
  String get a11yThemeLight;

  /// No description provided for @a11yThemeDark.
  ///
  /// In pl, this message translates to:
  /// **'Ciemny'**
  String get a11yThemeDark;

  /// No description provided for @a11yTextSize.
  ///
  /// In pl, this message translates to:
  /// **'Rozmiar tekstu'**
  String get a11yTextSize;

  /// No description provided for @a11yPreview.
  ///
  /// In pl, this message translates to:
  /// **'Podgląd: sztuka jest długa, życie krótkie. ({percent})'**
  String a11yPreview(String percent);

  /// No description provided for @a11yInvert.
  ///
  /// In pl, this message translates to:
  /// **'Odwróć kolory'**
  String get a11yInvert;

  /// No description provided for @a11yInvertHint.
  ///
  /// In pl, this message translates to:
  /// **'Prace zachowują swoje prawdziwe kolory.'**
  String get a11yInvertHint;

  /// No description provided for @a11yPlainProfiles.
  ///
  /// In pl, this message translates to:
  /// **'Proste profile'**
  String get a11yPlainProfiles;

  /// No description provided for @a11yPlainProfilesHint.
  ///
  /// In pl, this message translates to:
  /// **'Pokazuj każdy profil w wyglądzie aplikacji.'**
  String get a11yPlainProfilesHint;

  /// No description provided for @commonClose.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get commonRetry;

  /// No description provided for @commonDone.
  ///
  /// In pl, this message translates to:
  /// **'Gotowe'**
  String get commonDone;

  /// No description provided for @drawerMenu.
  ///
  /// In pl, this message translates to:
  /// **'Menu'**
  String get drawerMenu;

  /// No description provided for @drawerSignOutLocalFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć zapisanego logowania.'**
  String get drawerSignOutLocalFailed;

  /// No description provided for @drawerSignOutServerFailed.
  ///
  /// In pl, this message translates to:
  /// **'Wylogowano na tym urządzeniu, ale serwer nie potwierdził wylogowania.'**
  String get drawerSignOutServerFailed;

  /// No description provided for @drawerArtworks.
  ///
  /// In pl, this message translates to:
  /// **'Prace'**
  String get drawerArtworks;

  /// No description provided for @drawerChats.
  ///
  /// In pl, this message translates to:
  /// **'Czaty'**
  String get drawerChats;

  /// No description provided for @drawerAddArtwork.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pracę'**
  String get drawerAddArtwork;

  /// No description provided for @drawerFeedCity.
  ///
  /// In pl, this message translates to:
  /// **'Miasto feedu'**
  String get drawerFeedCity;

  /// No description provided for @drawerAllPoland.
  ///
  /// In pl, this message translates to:
  /// **'Cała Polska'**
  String get drawerAllPoland;

  /// No description provided for @drawerSearchPeople.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj ludzi'**
  String get drawerSearchPeople;

  /// No description provided for @drawerMyProfile.
  ///
  /// In pl, this message translates to:
  /// **'Mój profil'**
  String get drawerMyProfile;

  /// No description provided for @drawerWallpaper.
  ///
  /// In pl, this message translates to:
  /// **'Tapeta'**
  String get drawerWallpaper;

  /// No description provided for @drawerEditProfile.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj profil'**
  String get drawerEditProfile;

  /// No description provided for @drawerSigningOut.
  ///
  /// In pl, this message translates to:
  /// **'Wylogowywanie…'**
  String get drawerSigningOut;

  /// No description provided for @drawerSignOut.
  ///
  /// In pl, this message translates to:
  /// **'Wyloguj'**
  String get drawerSignOut;

  /// No description provided for @uiAsyncEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Jeszcze nic tu nie ma.'**
  String get uiAsyncEmpty;

  /// No description provided for @uiPageOf.
  ///
  /// In pl, this message translates to:
  /// **'{current} z {count}'**
  String uiPageOf(int current, int count);

  /// No description provided for @uploadSizeMissing.
  ///
  /// In pl, this message translates to:
  /// **'Podaj wymiary pracy w cm.'**
  String get uploadSizeMissing;

  /// No description provided for @uploadSendFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wysłać. Sprawdź internet; formularz zostaje.'**
  String get uploadSendFailed;

  /// No description provided for @uploadPublish.
  ///
  /// In pl, this message translates to:
  /// **'Opublikuj'**
  String get uploadPublish;

  /// No description provided for @uploadNewArtwork.
  ///
  /// In pl, this message translates to:
  /// **'nowa praca'**
  String get uploadNewArtwork;

  /// No description provided for @uploadRescan.
  ///
  /// In pl, this message translates to:
  /// **'skanuj ponownie'**
  String get uploadRescan;

  /// No description provided for @uploadDescriptionLabel.
  ///
  /// In pl, this message translates to:
  /// **'opis · pierwsza linia to tytuł, #tagi'**
  String get uploadDescriptionLabel;

  /// No description provided for @uploadWidthLabel.
  ///
  /// In pl, this message translates to:
  /// **'szerokość cm'**
  String get uploadWidthLabel;

  /// No description provided for @uploadHeightLabel.
  ///
  /// In pl, this message translates to:
  /// **'wysokość cm'**
  String get uploadHeightLabel;

  /// No description provided for @uploadHeightFromScan.
  ///
  /// In pl, this message translates to:
  /// **'wysokość z proporcji skanu · możesz zmienić'**
  String get uploadHeightFromScan;

  /// No description provided for @uploadForSale.
  ///
  /// In pl, this message translates to:
  /// **'na sprzedaż'**
  String get uploadForSale;

  /// No description provided for @uploadJustShowing.
  ///
  /// In pl, this message translates to:
  /// **'tylko pokazuję'**
  String get uploadJustShowing;

  /// No description provided for @uploadPriceLabel.
  ///
  /// In pl, this message translates to:
  /// **'cena zł · puste = do negocjacji'**
  String get uploadPriceLabel;

  /// No description provided for @uploadCityLabel.
  ///
  /// In pl, this message translates to:
  /// **'miasto'**
  String get uploadCityLabel;

  /// No description provided for @uploadSending.
  ///
  /// In pl, this message translates to:
  /// **'Wysyłam pracę…'**
  String get uploadSending;

  /// No description provided for @uploadPhotoFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać zdjęcia.'**
  String get uploadPhotoFailed;

  /// No description provided for @uploadTipsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Sfotografuj pracę'**
  String get uploadTipsTitle;

  /// No description provided for @uploadTipsSteps.
  ///
  /// In pl, this message translates to:
  /// **'1. Światło dzienne, bez lampy błyskowej.\n2. Połóż pracę na ciemnym, gładkim tle.\n3. Telefon równo nad pracą, cała praca w kadrze.'**
  String get uploadTipsSteps;

  /// No description provided for @uploadTipsNote.
  ///
  /// In pl, this message translates to:
  /// **'Potem zaznaczysz rogi pracy, a aplikacja wyprostuje zdjęcie.'**
  String get uploadTipsNote;

  /// No description provided for @uploadTakePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie'**
  String get uploadTakePhoto;

  /// No description provided for @uploadPickGallery.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz z galerii'**
  String get uploadPickGallery;

  /// No description provided for @uploadCornersHint.
  ///
  /// In pl, this message translates to:
  /// **'Przesuń rogi na rogi pracy'**
  String get uploadCornersHint;

  /// No description provided for @uploadStraighten.
  ///
  /// In pl, this message translates to:
  /// **'Wyprostuj'**
  String get uploadStraighten;

  /// No description provided for @commonCancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get commonCancel;

  /// No description provided for @chatSelfProfile.
  ///
  /// In pl, this message translates to:
  /// **'To twój profil. Nie możesz pisać do siebie.'**
  String get chatSelfProfile;

  /// No description provided for @chatEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Napisz pierwszą wiadomość.'**
  String get chatEmpty;

  /// No description provided for @chatLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać wiadomości. Spróbuj ponownie.'**
  String get chatLoadError;

  /// No description provided for @chatInputHint.
  ///
  /// In pl, this message translates to:
  /// **'Napisz wiadomość'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij'**
  String get chatSend;

  /// No description provided for @chatPinnedArtwork.
  ///
  /// In pl, this message translates to:
  /// **'Praca w wiadomości'**
  String get chatPinnedArtwork;

  /// No description provided for @chatUnpinArtwork.
  ///
  /// In pl, this message translates to:
  /// **'Odepnij pracę'**
  String get chatUnpinArtwork;

  /// No description provided for @chatInboxTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wiadomości'**
  String get chatInboxTitle;

  /// No description provided for @chatInboxEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze rozmów.'**
  String get chatInboxEmpty;

  /// No description provided for @chatInboxError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać rozmów. Spróbuj ponownie.'**
  String get chatInboxError;

  /// No description provided for @chatPurchaseInquiry.
  ///
  /// In pl, this message translates to:
  /// **'Zapytanie o zakup'**
  String get chatPurchaseInquiry;

  /// No description provided for @chatLikeHeader.
  ///
  /// In pl, this message translates to:
  /// **'{name} polubił'**
  String chatLikeHeader(String name);

  /// No description provided for @chatLikeMessage.
  ///
  /// In pl, this message translates to:
  /// **'Ta praca mi się podoba.'**
  String get chatLikeMessage;

  /// No description provided for @feedLike.
  ///
  /// In pl, this message translates to:
  /// **'Polub'**
  String get feedLike;

  /// No description provided for @feedLiked.
  ///
  /// In pl, this message translates to:
  /// **'Polubiono'**
  String get feedLiked;

  /// No description provided for @feedLikeAlreadySent.
  ///
  /// In pl, this message translates to:
  /// **'Ta praca jest już polubiona.'**
  String get feedLikeAlreadySent;

  /// No description provided for @feedLikeFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się polubić pracy. Spróbuj ponownie.'**
  String get feedLikeFailed;

  /// No description provided for @chatReserve.
  ///
  /// In pl, this message translates to:
  /// **'Zarezerwuj'**
  String get chatReserve;

  /// No description provided for @chatMarkSold.
  ///
  /// In pl, this message translates to:
  /// **'Oznacz jako sprzedaną'**
  String get chatMarkSold;

  /// No description provided for @chatNotSent.
  ///
  /// In pl, this message translates to:
  /// **'Nie wysłano. Dotknij, by ponowić.'**
  String get chatNotSent;

  /// No description provided for @chatSending.
  ///
  /// In pl, this message translates to:
  /// **'wysyłanie…'**
  String get chatSending;

  /// No description provided for @chatConfirmSoldTitle.
  ///
  /// In pl, this message translates to:
  /// **'Oznaczyć pracę jako sprzedaną?'**
  String get chatConfirmSoldTitle;

  /// No description provided for @chatConfirmReserveTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zarezerwować tę pracę?'**
  String get chatConfirmReserveTitle;

  /// No description provided for @chatConfirmSoldBody.
  ///
  /// In pl, this message translates to:
  /// **'Praca nie będzie już widoczna jako dostępna.'**
  String get chatConfirmSoldBody;

  /// No description provided for @chatConfirmReserveBody.
  ///
  /// In pl, this message translates to:
  /// **'Praca zostanie oznaczona jako zarezerwowana.'**
  String get chatConfirmReserveBody;

  /// No description provided for @chatMarkedSold.
  ///
  /// In pl, this message translates to:
  /// **'Praca oznaczona jako sprzedana.'**
  String get chatMarkedSold;

  /// No description provided for @chatReserved.
  ///
  /// In pl, this message translates to:
  /// **'Praca zarezerwowana.'**
  String get chatReserved;

  /// No description provided for @chatStatusForbidden.
  ///
  /// In pl, this message translates to:
  /// **'Status pracy może zmienić tylko jej właściciel.'**
  String get chatStatusForbidden;

  /// No description provided for @chatStatusGone.
  ///
  /// In pl, this message translates to:
  /// **'Ta praca już nie istnieje.'**
  String get chatStatusGone;

  /// No description provided for @chatStatusError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zmienić statusu pracy. Spróbuj ponownie.'**
  String get chatStatusError;

  /// No description provided for @chatToday.
  ///
  /// In pl, this message translates to:
  /// **'Dziś'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In pl, this message translates to:
  /// **'Wczoraj'**
  String get chatYesterday;

  /// No description provided for @chatYesterdayShort.
  ///
  /// In pl, this message translates to:
  /// **'wczoraj'**
  String get chatYesterdayShort;

  /// No description provided for @chatPreviewMine.
  ///
  /// In pl, this message translates to:
  /// **'Ty: {body}'**
  String chatPreviewMine(String body);

  /// No description provided for @searchHint.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj po @nazwie'**
  String get searchHint;

  /// No description provided for @searchPrompt.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz @nazwę lub imię.'**
  String get searchPrompt;

  /// No description provided for @searchEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Nikogo nie znaleziono.'**
  String get searchEmpty;

  /// No description provided for @searchError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wyszukać. Spróbuj ponownie.'**
  String get searchError;

  /// No description provided for @authTagline.
  ///
  /// In pl, this message translates to:
  /// **'Miejsce na sztukę, którą warto przekazać dalej.'**
  String get authTagline;

  /// No description provided for @authSignUpTitle.
  ///
  /// In pl, this message translates to:
  /// **'Załóż konto'**
  String get authSignUpTitle;

  /// No description provided for @authSignInTitle.
  ///
  /// In pl, this message translates to:
  /// **'Witaj ponownie'**
  String get authSignInTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Dołącz, by odkrywać i udostępniać prace.'**
  String get authSignUpSubtitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, by odkrywać i udostępniać prace.'**
  String get authSignInSubtitle;

  /// No description provided for @authUsername.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa użytkownika'**
  String get authUsername;

  /// No description provided for @authUsernameInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Użyj 3–30 liter, cyfr, podkreśleń lub kropek.'**
  String get authUsernameInvalid;

  /// No description provided for @authPassword.
  ///
  /// In pl, this message translates to:
  /// **'Hasło'**
  String get authPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż hasło'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In pl, this message translates to:
  /// **'Ukryj hasło'**
  String get authHidePassword;

  /// No description provided for @authPasswordInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Hasło musi mieć od 8 do 128 znaków.'**
  String get authPasswordInvalid;

  /// No description provided for @authPleaseWait.
  ///
  /// In pl, this message translates to:
  /// **'Chwileczkę…'**
  String get authPleaseWait;

  /// No description provided for @authSignUp.
  ///
  /// In pl, this message translates to:
  /// **'Załóż konto'**
  String get authSignUp;

  /// No description provided for @authSignIn.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się'**
  String get authSignIn;

  /// No description provided for @authHaveAccount.
  ///
  /// In pl, this message translates to:
  /// **'Masz już konto? Zaloguj się'**
  String get authHaveAccount;

  /// No description provided for @authNoAccount.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz konta? Załóż je'**
  String get authNoAccount;

  /// No description provided for @authWrongCredentials.
  ///
  /// In pl, this message translates to:
  /// **'Nieprawidłowa nazwa użytkownika lub hasło.'**
  String get authWrongCredentials;

  /// No description provided for @authUsernameTaken.
  ///
  /// In pl, this message translates to:
  /// **'Ta nazwa użytkownika jest już zajęta.'**
  String get authUsernameTaken;

  /// No description provided for @authInvalidInput.
  ///
  /// In pl, this message translates to:
  /// **'Podaj poprawną nazwę użytkownika i hasło od 8 do 128 znaków.'**
  String get authInvalidInput;

  /// No description provided for @authConnectTimeout.
  ///
  /// In pl, this message translates to:
  /// **'Przekroczono czas połączenia z {url}. Sprawdź adres API i backend.'**
  String authConnectTimeout(String url);

  /// No description provided for @authReceiveTimeout.
  ///
  /// In pl, this message translates to:
  /// **'API pod adresem {url} nie odpowiedziało na czas.'**
  String authReceiveTimeout(String url);

  /// No description provided for @authUnreachable.
  ///
  /// In pl, this message translates to:
  /// **'Brak połączenia z {url}. Na telefonie użyj adresu IP komputera w sieci LAN.'**
  String authUnreachable(String url);

  /// No description provided for @authSignUpFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się założyć konta. Spróbuj ponownie.'**
  String get authSignUpFailed;

  /// No description provided for @authSignInFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zalogować. Spróbuj ponownie.'**
  String get authSignInFailed;

  /// No description provided for @authSignUpSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się bezpiecznie zapisać konta. Spróbuj ponownie.'**
  String get authSignUpSaveFailed;

  /// No description provided for @authSignInSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się bezpiecznie zapisać logowania. Spróbuj ponownie.'**
  String get authSignInSaveFailed;

  /// No description provided for @feedUntitled.
  ///
  /// In pl, this message translates to:
  /// **'Bez tytułu'**
  String get feedUntitled;

  /// No description provided for @feedStatusAvailable.
  ///
  /// In pl, this message translates to:
  /// **'dostępna'**
  String get feedStatusAvailable;

  /// No description provided for @feedStatusReserved.
  ///
  /// In pl, this message translates to:
  /// **'zarezerwowana'**
  String get feedStatusReserved;

  /// No description provided for @feedStatusSold.
  ///
  /// In pl, this message translates to:
  /// **'sprzedana'**
  String get feedStatusSold;

  /// No description provided for @feedStatusNotForSale.
  ///
  /// In pl, this message translates to:
  /// **'nie na sprzedaż'**
  String get feedStatusNotForSale;

  /// No description provided for @feedPriceLine.
  ///
  /// In pl, this message translates to:
  /// **'{price} zł · {status}'**
  String feedPriceLine(String price, String status);

  /// No description provided for @feedViewOnWall.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz na ścianie'**
  String get feedViewOnWall;

  /// No description provided for @feedSetWallpaper.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw jako tapetę'**
  String get feedSetWallpaper;

  /// No description provided for @feedMessageArtist.
  ///
  /// In pl, this message translates to:
  /// **'Napisz o tej pracy'**
  String get feedMessageArtist;

  /// No description provided for @feedNoImage.
  ///
  /// In pl, this message translates to:
  /// **'Ta praca nie ma obrazu.'**
  String get feedNoImage;

  /// No description provided for @feedWallpaperSet.
  ///
  /// In pl, this message translates to:
  /// **'Tapeta ustawiona.'**
  String get feedWallpaperSet;

  /// No description provided for @feedWallpaperFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się ustawić tapety.'**
  String get feedWallpaperFailed;

  /// No description provided for @feedWallpaperAndroidOnly.
  ///
  /// In pl, this message translates to:
  /// **'Tapeta działa tylko na Androidzie.'**
  String get feedWallpaperAndroidOnly;

  /// No description provided for @feedDetailArtist.
  ///
  /// In pl, this message translates to:
  /// **'autor'**
  String get feedDetailArtist;

  /// No description provided for @feedDetailCity.
  ///
  /// In pl, this message translates to:
  /// **'miasto'**
  String get feedDetailCity;

  /// No description provided for @feedDetailSize.
  ///
  /// In pl, this message translates to:
  /// **'wymiary'**
  String get feedDetailSize;

  /// No description provided for @feedDetailPrice.
  ///
  /// In pl, this message translates to:
  /// **'cena'**
  String get feedDetailPrice;

  /// No description provided for @feedDetailTags.
  ///
  /// In pl, this message translates to:
  /// **'tagi'**
  String get feedDetailTags;

  /// No description provided for @feedDetailDescription.
  ///
  /// In pl, this message translates to:
  /// **'opis'**
  String get feedDetailDescription;

  /// No description provided for @feedOfferMessage.
  ///
  /// In pl, this message translates to:
  /// **'Czy rozważysz sprzedaż tej pracy?'**
  String get feedOfferMessage;

  /// No description provided for @feedOfferMessageWithPrice.
  ///
  /// In pl, this message translates to:
  /// **'Czy rozważysz sprzedaż tej pracy za {price} zł?'**
  String feedOfferMessageWithPrice(String price);

  /// No description provided for @feedOfferUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Ta praca nie jest już dostępna.'**
  String get feedOfferUnavailable;

  /// No description provided for @feedOfferAlreadySent.
  ///
  /// In pl, this message translates to:
  /// **'Oferta na tę pracę została już wysłana.'**
  String get feedOfferAlreadySent;

  /// No description provided for @feedOfferFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wysłać oferty. Spróbuj ponownie.'**
  String get feedOfferFailed;

  /// No description provided for @feedOfferSignIn.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby złożyć ofertę'**
  String get feedOfferSignIn;

  /// No description provided for @feedOfferSent.
  ///
  /// In pl, this message translates to:
  /// **'Oferta wysłana'**
  String get feedOfferSent;

  /// No description provided for @feedOfferToBuy.
  ///
  /// In pl, this message translates to:
  /// **'Zaproponuj zakup'**
  String get feedOfferToBuy;

  /// No description provided for @feedOfferChecking.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdzam status oferty…'**
  String get feedOfferChecking;

  /// No description provided for @feedOfferCheckFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się sprawdzić statusu oferty. Spróbuj ponownie.'**
  String get feedOfferCheckFailed;

  /// No description provided for @feedLoadFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać prac. Spróbuj ponownie.'**
  String get feedLoadFailed;

  /// No description provided for @feedCityTitle.
  ///
  /// In pl, this message translates to:
  /// **'Skąd pokazywać prace?'**
  String get feedCityTitle;

  /// No description provided for @feedCityHint.
  ///
  /// In pl, this message translates to:
  /// **'Najpierw to miasto, potem coraz dalej.'**
  String get feedCityHint;

  /// No description provided for @feedCityMine.
  ///
  /// In pl, this message translates to:
  /// **'Moje miasto'**
  String get feedCityMine;

  /// No description provided for @feedCityMineUnset.
  ///
  /// In pl, this message translates to:
  /// **'ustaw w edycji profilu'**
  String get feedCityMineUnset;

  /// No description provided for @wallIntroTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie ściany'**
  String get wallIntroTitle;

  /// No description provided for @wallIntroBody.
  ///
  /// In pl, this message translates to:
  /// **'Ten telefon nie obsługuje AR. Sfotografuj ścianę na wprost i ułóż na niej pracę.'**
  String get wallIntroBody;

  /// No description provided for @wallTakePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie'**
  String get wallTakePhoto;

  /// No description provided for @wallPickFromGallery.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz z galerii'**
  String get wallPickFromGallery;

  /// No description provided for @wallShare.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij'**
  String get wallShare;

  /// No description provided for @wallGestureHint.
  ///
  /// In pl, this message translates to:
  /// **'przeciągnij · dwa palce: rozmiar i obrót'**
  String get wallGestureHint;

  /// No description provided for @wallFrameNone.
  ///
  /// In pl, this message translates to:
  /// **'brak'**
  String get wallFrameNone;

  /// No description provided for @wallFrameBlack.
  ///
  /// In pl, this message translates to:
  /// **'czarna'**
  String get wallFrameBlack;

  /// No description provided for @wallFrameWhite.
  ///
  /// In pl, this message translates to:
  /// **'biała'**
  String get wallFrameWhite;

  /// No description provided for @wallFrameOak.
  ///
  /// In pl, this message translates to:
  /// **'dąb'**
  String get wallFrameOak;

  /// No description provided for @wallFrameWalnut.
  ///
  /// In pl, this message translates to:
  /// **'orzech'**
  String get wallFrameWalnut;

  /// No description provided for @wallFrameGold.
  ///
  /// In pl, this message translates to:
  /// **'złota'**
  String get wallFrameGold;

  /// No description provided for @wallFrameMetal.
  ///
  /// In pl, this message translates to:
  /// **'metal'**
  String get wallFrameMetal;

  /// No description provided for @wallFrameMat.
  ///
  /// In pl, this message translates to:
  /// **'passe-partout'**
  String get wallFrameMat;

  /// No description provided for @wallFrameWhiteMat.
  ///
  /// In pl, this message translates to:
  /// **'biała z passe-partout'**
  String get wallFrameWhiteMat;

  /// No description provided for @wallLoadFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać pracy. Spróbuj ponownie.'**
  String get wallLoadFailed;

  /// No description provided for @wallpaperSettingsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get wallpaperSettingsTitle;

  /// No description provided for @wallpaperTitle.
  ///
  /// In pl, this message translates to:
  /// **'Tapeta'**
  String get wallpaperTitle;

  /// No description provided for @wallpaperCurrent.
  ///
  /// In pl, this message translates to:
  /// **'Obecna tapeta'**
  String get wallpaperCurrent;

  /// No description provided for @wallpaperAutoTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zmieniaj tapetę automatycznie'**
  String get wallpaperAutoTitle;

  /// No description provided for @wallpaperAutoSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Losowa praca z feedu.'**
  String get wallpaperAutoSubtitle;

  /// No description provided for @wallpaperUnitMinutes.
  ///
  /// In pl, this message translates to:
  /// **'Minuty'**
  String get wallpaperUnitMinutes;

  /// No description provided for @wallpaperUnitHours.
  ///
  /// In pl, this message translates to:
  /// **'Godziny'**
  String get wallpaperUnitHours;

  /// No description provided for @wallpaperUnitDays.
  ///
  /// In pl, this message translates to:
  /// **'Dni'**
  String get wallpaperUnitDays;

  /// No description provided for @wallpaperInterval.
  ///
  /// In pl, this message translates to:
  /// **'Co ile'**
  String get wallpaperInterval;

  /// No description provided for @wallpaperIntervalDecrease.
  ///
  /// In pl, this message translates to:
  /// **'Krótszy odstęp'**
  String get wallpaperIntervalDecrease;

  /// No description provided for @wallpaperIntervalIncrease.
  ///
  /// In pl, this message translates to:
  /// **'Dłuższy odstęp'**
  String get wallpaperIntervalIncrease;

  /// No description provided for @wallpaperIntervalMinutes.
  ///
  /// In pl, this message translates to:
  /// **'{count} min'**
  String wallpaperIntervalMinutes(int count);

  /// No description provided for @wallpaperIntervalHours.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, one{{count} godzina} few{{count} godziny} many{{count} godzin} other{{count} godziny}}'**
  String wallpaperIntervalHours(int count);

  /// No description provided for @wallpaperIntervalDays.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, one{{count} dzień} few{{count} dni} many{{count} dni} other{{count} dnia}}'**
  String wallpaperIntervalDays(int count);

  /// No description provided for @wallpaperIntervalNote.
  ///
  /// In pl, this message translates to:
  /// **'Android może opóźniać zmiany. Najkrótszy odstęp to 15 minut.'**
  String get wallpaperIntervalNote;

  /// No description provided for @wallpaperLoadFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać ustawień tapety.'**
  String get wallpaperLoadFailed;

  /// No description provided for @wallpaperUpdateFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zmienić ustawień tapety.'**
  String get wallpaperUpdateFailed;

  /// No description provided for @wallpaperSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać ustawień tapety: {error}'**
  String wallpaperSaveFailed(String error);

  /// No description provided for @wallpaperAndroidOnly.
  ///
  /// In pl, this message translates to:
  /// **'Automatyczna tapeta działa tylko na Androidzie.'**
  String get wallpaperAndroidOnly;

  /// No description provided for @commonDelete.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get commonSave;

  /// No description provided for @profileEdit.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj profil'**
  String get profileEdit;

  /// No description provided for @profileMessage.
  ///
  /// In pl, this message translates to:
  /// **'Napisz'**
  String get profileMessage;

  /// No description provided for @profileMessageAboutWork.
  ///
  /// In pl, this message translates to:
  /// **'Napisz o tej pracy'**
  String get profileMessageAboutWork;

  /// No description provided for @profileLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać profilu. Spróbuj ponownie.'**
  String get profileLoadError;

  /// No description provided for @profileFollow.
  ///
  /// In pl, this message translates to:
  /// **'Obserwuj'**
  String get profileFollow;

  /// No description provided for @profileFollowing.
  ///
  /// In pl, this message translates to:
  /// **'Obserwujesz'**
  String get profileFollowing;

  /// No description provided for @profileFollowSignIn.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, żeby obserwować.'**
  String get profileFollowSignIn;

  /// No description provided for @profileFollowError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się. Sprawdź połączenie.'**
  String get profileFollowError;

  /// No description provided for @profileWorksCount.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, one{{count} praca} few{{count} prace} many{{count} prac} other{{count} pracy}}'**
  String profileWorksCount(int count);

  /// No description provided for @profileForSaleCount.
  ///
  /// In pl, this message translates to:
  /// **'{count} na sprzedaż'**
  String profileForSaleCount(int count);

  /// No description provided for @profileFollowersCount.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, one{{count} obserwujący} few{{count} obserwujących} many{{count} obserwujących} other{{count} obserwujących}}'**
  String profileFollowersCount(int count);

  /// No description provided for @profileOpenForCommissions.
  ///
  /// In pl, this message translates to:
  /// **'Przyjmuję zlecenia'**
  String get profileOpenForCommissions;

  /// No description provided for @profileSectionBio.
  ///
  /// In pl, this message translates to:
  /// **'O mnie'**
  String get profileSectionBio;

  /// No description provided for @profileSectionPinned.
  ///
  /// In pl, this message translates to:
  /// **'Wyróżnione'**
  String get profileSectionPinned;

  /// No description provided for @profileSectionGallery.
  ///
  /// In pl, this message translates to:
  /// **'Galeria'**
  String get profileSectionGallery;

  /// No description provided for @profileSectionForSale.
  ///
  /// In pl, this message translates to:
  /// **'Na sprzedaż'**
  String get profileSectionForSale;

  /// No description provided for @profileSectionLinks.
  ///
  /// In pl, this message translates to:
  /// **'Linki'**
  String get profileSectionLinks;

  /// No description provided for @profileReserved.
  ///
  /// In pl, this message translates to:
  /// **'rezerwacja'**
  String get profileReserved;

  /// No description provided for @profilePrice.
  ///
  /// In pl, this message translates to:
  /// **'{price} zł'**
  String profilePrice(String price);

  /// No description provided for @profileLinkCopied.
  ///
  /// In pl, this message translates to:
  /// **'Skopiowano: {link}'**
  String profileLinkCopied(String link);

  /// No description provided for @profileAvatar.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie profilowe'**
  String get profileAvatar;

  /// No description provided for @profileBanner.
  ///
  /// In pl, this message translates to:
  /// **'Baner'**
  String get profileBanner;

  /// No description provided for @profileBannerPickWork.
  ///
  /// In pl, this message translates to:
  /// **'Która praca na baner?'**
  String get profileBannerPickWork;

  /// No description provided for @profilePictureWrongType.
  ///
  /// In pl, this message translates to:
  /// **'To nie wygląda na zdjęcie JPEG, PNG ani WebP.'**
  String get profilePictureWrongType;

  /// No description provided for @profilePictureTooBig.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie jest za duże (max 15 MB).'**
  String get profilePictureTooBig;

  /// No description provided for @profilePictureUploadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wysłać zdjęcia.'**
  String get profilePictureUploadError;

  /// No description provided for @profilePictureFromPhone.
  ///
  /// In pl, this message translates to:
  /// **'Z galerii telefonu'**
  String get profilePictureFromPhone;

  /// No description provided for @profilePictureFromWork.
  ///
  /// In pl, this message translates to:
  /// **'Jedna z moich prac'**
  String get profilePictureFromWork;

  /// No description provided for @profileLayoutGrid.
  ///
  /// In pl, this message translates to:
  /// **'Siatka'**
  String get profileLayoutGrid;

  /// No description provided for @profileLayoutMasonry.
  ///
  /// In pl, this message translates to:
  /// **'Mozaika'**
  String get profileLayoutMasonry;

  /// No description provided for @profileLayoutColumn.
  ///
  /// In pl, this message translates to:
  /// **'Katalog'**
  String get profileLayoutColumn;

  /// No description provided for @profileLayoutStrip.
  ///
  /// In pl, this message translates to:
  /// **'Taśma'**
  String get profileLayoutStrip;

  /// No description provided for @profilePinnedWorks.
  ///
  /// In pl, this message translates to:
  /// **'Wyróżnione prace'**
  String get profilePinnedWorks;

  /// No description provided for @profilePinnedHint.
  ///
  /// In pl, this message translates to:
  /// **'Do {max} prac na górze profilu. Zapisuje się od razu.'**
  String profilePinnedHint(int max);

  /// No description provided for @profilePinnedEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Nic jeszcze nie wyróżniono.'**
  String get profilePinnedEmpty;

  /// No description provided for @profilePinnedChoose.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz'**
  String get profilePinnedChoose;

  /// No description provided for @profilePinnedSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać wyróżnionych prac.'**
  String get profilePinnedSaveError;

  /// No description provided for @profileGalleryLayout.
  ///
  /// In pl, this message translates to:
  /// **'Układ galerii'**
  String get profileGalleryLayout;

  /// No description provided for @profileGalleryColumns.
  ///
  /// In pl, this message translates to:
  /// **'Kolumny'**
  String get profileGalleryColumns;

  /// No description provided for @profileGalleryGap.
  ///
  /// In pl, this message translates to:
  /// **'Odstęp między pracami'**
  String get profileGalleryGap;

  /// No description provided for @profilePictures.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcia'**
  String get profilePictures;

  /// No description provided for @profilePicturesHint.
  ///
  /// In pl, this message translates to:
  /// **'Zmieniają się od razu, bez zapisywania.'**
  String get profilePicturesHint;

  /// No description provided for @profileAboutYou.
  ///
  /// In pl, this message translates to:
  /// **'O tobie'**
  String get profileAboutYou;

  /// No description provided for @profileName.
  ///
  /// In pl, this message translates to:
  /// **'Imię lub pseudonim'**
  String get profileName;

  /// No description provided for @profileUsername.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa użytkownika'**
  String get profileUsername;

  /// No description provided for @profileUsernameHint.
  ///
  /// In pl, this message translates to:
  /// **'litery, cyfry, _ i .'**
  String get profileUsernameHint;

  /// No description provided for @profileHeadline.
  ///
  /// In pl, this message translates to:
  /// **'Hasło przewodnie'**
  String get profileHeadline;

  /// No description provided for @profileHeadlineHint.
  ///
  /// In pl, this message translates to:
  /// **'np. Olej, kurz i powolne popołudnia'**
  String get profileHeadlineHint;

  /// No description provided for @profileAffiliation.
  ///
  /// In pl, this message translates to:
  /// **'Uczelnia, pracownia lub miasto'**
  String get profileAffiliation;

  /// No description provided for @profileAffiliationHint.
  ///
  /// In pl, this message translates to:
  /// **'np. ASP Kraków · II rok'**
  String get profileAffiliationHint;

  /// No description provided for @profileHomeCity.
  ///
  /// In pl, this message translates to:
  /// **'Twoje miasto'**
  String get profileHomeCity;

  /// No description provided for @profileHomeCityHint.
  ///
  /// In pl, this message translates to:
  /// **'Feed pokazuje najpierw prace z okolicy.'**
  String get profileHomeCityHint;

  /// No description provided for @profileCity.
  ///
  /// In pl, this message translates to:
  /// **'Miasto'**
  String get profileCity;

  /// No description provided for @profileCityHint.
  ///
  /// In pl, this message translates to:
  /// **'wybierz z listy'**
  String get profileCityHint;

  /// No description provided for @profileCommissions.
  ///
  /// In pl, this message translates to:
  /// **'Zlecenia'**
  String get profileCommissions;

  /// No description provided for @profileCommissionsHint.
  ///
  /// In pl, this message translates to:
  /// **'Pulsująca plakietka przy twoim zdjęciu'**
  String get profileCommissionsHint;

  /// No description provided for @profileLinksHint.
  ///
  /// In pl, this message translates to:
  /// **'Portfolio, Instagram, sklep. Do {max}.'**
  String profileLinksHint(int max);

  /// No description provided for @profileLinkField.
  ///
  /// In pl, this message translates to:
  /// **'Link {number}'**
  String profileLinkField(int number);

  /// No description provided for @profileSectionOrder.
  ///
  /// In pl, this message translates to:
  /// **'Kolejność sekcji'**
  String get profileSectionOrder;

  /// No description provided for @profileSectionOrderHint.
  ///
  /// In pl, this message translates to:
  /// **'Przytrzymaj i przeciągnij. Wyłączone sekcje znikają z profilu.'**
  String get profileSectionOrderHint;

  /// No description provided for @profileAvatarCircle.
  ///
  /// In pl, this message translates to:
  /// **'Koło'**
  String get profileAvatarCircle;

  /// No description provided for @profileAvatarRounded.
  ///
  /// In pl, this message translates to:
  /// **'Miękki'**
  String get profileAvatarRounded;

  /// No description provided for @profileAvatarSquare.
  ///
  /// In pl, this message translates to:
  /// **'Kwadrat'**
  String get profileAvatarSquare;

  /// No description provided for @profileAvatarArch.
  ///
  /// In pl, this message translates to:
  /// **'Łuk'**
  String get profileAvatarArch;

  /// No description provided for @profileAvatarHexagon.
  ///
  /// In pl, this message translates to:
  /// **'Plaster'**
  String get profileAvatarHexagon;

  /// No description provided for @profileAvatarBlob.
  ///
  /// In pl, this message translates to:
  /// **'Kleks'**
  String get profileAvatarBlob;

  /// No description provided for @profileArtworkShape.
  ///
  /// In pl, this message translates to:
  /// **'Kształt prac'**
  String get profileArtworkShape;

  /// No description provided for @profileArtworkShapeHint.
  ///
  /// In pl, this message translates to:
  /// **'Obowiązuje w galerii, wyróżnionych i na sprzedaż.'**
  String get profileArtworkShapeHint;

  /// No description provided for @profileArtworkSharp.
  ///
  /// In pl, this message translates to:
  /// **'Ostre rogi'**
  String get profileArtworkSharp;

  /// No description provided for @profileArtworkRounded.
  ///
  /// In pl, this message translates to:
  /// **'Zaokrąglone'**
  String get profileArtworkRounded;

  /// No description provided for @profileArtworkArch.
  ///
  /// In pl, this message translates to:
  /// **'Okno (łuk)'**
  String get profileArtworkArch;

  /// No description provided for @profilePresets.
  ///
  /// In pl, this message translates to:
  /// **'Gotowe motywy'**
  String get profilePresets;

  /// No description provided for @profileFont.
  ///
  /// In pl, this message translates to:
  /// **'Czcionka'**
  String get profileFont;

  /// No description provided for @profileColors.
  ///
  /// In pl, this message translates to:
  /// **'Kolory'**
  String get profileColors;

  /// No description provided for @profileColorsHint.
  ///
  /// In pl, this message translates to:
  /// **'Przeciągaj w próbniku: podgląd zmienia się na żywo.'**
  String get profileColorsHint;

  /// No description provided for @profileColorBackground.
  ///
  /// In pl, this message translates to:
  /// **'Tło'**
  String get profileColorBackground;

  /// No description provided for @profileColorText.
  ///
  /// In pl, this message translates to:
  /// **'Tekst'**
  String get profileColorText;

  /// No description provided for @profileColorAccent.
  ///
  /// In pl, this message translates to:
  /// **'Akcent'**
  String get profileColorAccent;

  /// No description provided for @profileColorPickerTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kolor: {color}'**
  String profileColorPickerTitle(String color);

  /// No description provided for @profileTexture.
  ///
  /// In pl, this message translates to:
  /// **'Faktura tła'**
  String get profileTexture;

  /// No description provided for @profileTextureNone.
  ///
  /// In pl, this message translates to:
  /// **'Gładkie'**
  String get profileTextureNone;

  /// No description provided for @profileTextureGrain.
  ///
  /// In pl, this message translates to:
  /// **'Ziarno'**
  String get profileTextureGrain;

  /// No description provided for @profileTextureDots.
  ///
  /// In pl, this message translates to:
  /// **'Kropki'**
  String get profileTextureDots;

  /// No description provided for @profileTextureGrid.
  ///
  /// In pl, this message translates to:
  /// **'Kratka'**
  String get profileTextureGrid;

  /// No description provided for @profileContrastWarning.
  ///
  /// In pl, this message translates to:
  /// **'Tekst może być słabo czytelny na tym tle.'**
  String get profileContrastWarning;

  /// No description provided for @profileContrastFix.
  ///
  /// In pl, this message translates to:
  /// **'Popraw'**
  String get profileContrastFix;

  /// No description provided for @profilePresetPaper.
  ///
  /// In pl, this message translates to:
  /// **'Papier'**
  String get profilePresetPaper;

  /// No description provided for @profilePresetTerracotta.
  ///
  /// In pl, this message translates to:
  /// **'Terakota'**
  String get profilePresetTerracotta;

  /// No description provided for @profilePresetNight.
  ///
  /// In pl, this message translates to:
  /// **'Noc'**
  String get profilePresetNight;

  /// No description provided for @profilePresetPink.
  ///
  /// In pl, this message translates to:
  /// **'Róż'**
  String get profilePresetPink;

  /// No description provided for @profilePresetArcade.
  ///
  /// In pl, this message translates to:
  /// **'Arcade'**
  String get profilePresetArcade;

  /// No description provided for @profilePresetSage.
  ///
  /// In pl, this message translates to:
  /// **'Szałwia'**
  String get profilePresetSage;

  /// No description provided for @profilePresetInk.
  ///
  /// In pl, this message translates to:
  /// **'Atrament'**
  String get profilePresetInk;

  /// No description provided for @profilePresetSketchbook.
  ///
  /// In pl, this message translates to:
  /// **'Szkicownik'**
  String get profilePresetSketchbook;

  /// No description provided for @profilePresetMustard.
  ///
  /// In pl, this message translates to:
  /// **'Musztarda'**
  String get profilePresetMustard;

  /// No description provided for @profilePresetLavender.
  ///
  /// In pl, this message translates to:
  /// **'Lawenda'**
  String get profilePresetLavender;

  /// No description provided for @profilePresetRed.
  ///
  /// In pl, this message translates to:
  /// **'Czerwień'**
  String get profilePresetRed;

  /// No description provided for @profilePresetGraphite.
  ///
  /// In pl, this message translates to:
  /// **'Grafit'**
  String get profilePresetGraphite;

  /// No description provided for @profileTabText.
  ///
  /// In pl, this message translates to:
  /// **'Tekst'**
  String get profileTabText;

  /// No description provided for @profileTabStyle.
  ///
  /// In pl, this message translates to:
  /// **'Styl'**
  String get profileTabStyle;

  /// No description provided for @profileTabShapes.
  ///
  /// In pl, this message translates to:
  /// **'Kształty'**
  String get profileTabShapes;

  /// No description provided for @profileTabGallery.
  ///
  /// In pl, this message translates to:
  /// **'Galeria'**
  String get profileTabGallery;

  /// No description provided for @profileTabSections.
  ///
  /// In pl, this message translates to:
  /// **'Sekcje'**
  String get profileTabSections;

  /// No description provided for @profileSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano. Wygląda świetnie!'**
  String get profileSaved;

  /// No description provided for @profileUsernameTaken.
  ///
  /// In pl, this message translates to:
  /// **'Ta nazwa użytkownika jest już zajęta.'**
  String get profileUsernameTaken;

  /// No description provided for @profileInvalidFields.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź pola: nazwa użytkownika to 3–30 liter, cyfr, _ lub ., a linki zaczynają się od https://'**
  String get profileInvalidFields;

  /// No description provided for @profileSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać. Sprawdź połączenie.'**
  String get profileSaveError;

  /// No description provided for @profileLeaveTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wyjść bez zapisywania?'**
  String get profileLeaveTitle;

  /// No description provided for @profileLeaveBody.
  ///
  /// In pl, this message translates to:
  /// **'Zmiany wyglądu i tekstów przepadną.'**
  String get profileLeaveBody;

  /// No description provided for @profileLeaveStay.
  ///
  /// In pl, this message translates to:
  /// **'Zostań'**
  String get profileLeaveStay;

  /// No description provided for @profileLeaveGo.
  ///
  /// In pl, this message translates to:
  /// **'Wyjdź'**
  String get profileLeaveGo;

  /// No description provided for @profileClosePreview.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij podgląd'**
  String get profileClosePreview;

  /// No description provided for @profileRandomLook.
  ///
  /// In pl, this message translates to:
  /// **'Losuj wygląd'**
  String get profileRandomLook;

  /// No description provided for @profileFullPreview.
  ///
  /// In pl, this message translates to:
  /// **'Pełny podgląd'**
  String get profileFullPreview;

  /// No description provided for @profileUndoChanges.
  ///
  /// In pl, this message translates to:
  /// **'Cofnij zmiany'**
  String get profileUndoChanges;

  /// No description provided for @profileYourProfile.
  ///
  /// In pl, this message translates to:
  /// **'Twój profil'**
  String get profileYourProfile;

  /// No description provided for @profileUnsaved.
  ///
  /// In pl, this message translates to:
  /// **'Niezapisane zmiany'**
  String get profileUnsaved;

  /// No description provided for @profileAllSaved.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko zapisane'**
  String get profileAllSaved;

  /// No description provided for @feedTipDetails.
  ///
  /// In pl, this message translates to:
  /// **'Kliknij opis pracy, aby zobaczyć szczegóły'**
  String get feedTipDetails;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
