// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get commonBack => 'Wstecz';

  @override
  String get a11yTitle => 'Dostępność';

  @override
  String get a11yLanguage => 'Język';

  @override
  String get a11yTheme => 'Motyw';

  @override
  String get a11yThemeSystem => 'Systemowy';

  @override
  String get a11yThemeLight => 'Jasny';

  @override
  String get a11yThemeDark => 'Ciemny';

  @override
  String get a11yTextSize => 'Rozmiar tekstu';

  @override
  String a11yPreview(String percent) {
    return 'Podgląd: sztuka jest długa, życie krótkie. ($percent)';
  }

  @override
  String get a11yInvert => 'Odwróć kolory';

  @override
  String get a11yInvertHint => 'Prace zachowują swoje prawdziwe kolory.';

  @override
  String get a11yPlainProfiles => 'Proste profile';

  @override
  String get a11yPlainProfilesHint =>
      'Pokazuj każdy profil w wyglądzie aplikacji.';

  @override
  String get commonClose => 'Zamknij';

  @override
  String get commonRetry => 'Spróbuj ponownie';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get drawerMenu => 'Menu';

  @override
  String get drawerSignOutLocalFailed =>
      'Nie udało się usunąć zapisanego logowania.';

  @override
  String get drawerSignOutServerFailed =>
      'Wylogowano na tym urządzeniu, ale serwer nie potwierdził wylogowania.';

  @override
  String get drawerArtworks => 'Prace';

  @override
  String get drawerChats => 'Czaty';

  @override
  String get drawerAddArtwork => 'Dodaj pracę';

  @override
  String get drawerFeedCity => 'Miasto feedu';

  @override
  String get drawerAllPoland => 'Cała Polska';

  @override
  String get drawerSearchPeople => 'Szukaj ludzi';

  @override
  String get drawerMyProfile => 'Mój profil';

  @override
  String get drawerWallpaper => 'Tapeta';

  @override
  String get drawerEditProfile => 'Edytuj profil';

  @override
  String get drawerSigningOut => 'Wylogowywanie…';

  @override
  String get drawerSignOut => 'Wyloguj';

  @override
  String get uiAsyncEmpty => 'Jeszcze nic tu nie ma.';

  @override
  String uiPageOf(int current, int count) {
    return '$current z $count';
  }

  @override
  String get uploadSizeMissing => 'Podaj wymiary pracy w cm.';

  @override
  String get uploadSendFailed =>
      'Nie udało się wysłać. Sprawdź internet; formularz zostaje.';

  @override
  String get uploadPublish => 'Opublikuj';

  @override
  String get uploadNewArtwork => 'nowa praca';

  @override
  String get uploadRescan => 'skanuj ponownie';

  @override
  String get uploadDescriptionLabel => 'opis · pierwsza linia to tytuł, #tagi';

  @override
  String get uploadWidthLabel => 'szerokość cm';

  @override
  String get uploadHeightLabel => 'wysokość cm';

  @override
  String get uploadHeightFromScan =>
      'wysokość z proporcji skanu · możesz zmienić';

  @override
  String get uploadForSale => 'na sprzedaż';

  @override
  String get uploadJustShowing => 'tylko pokazuję';

  @override
  String get uploadPriceLabel => 'cena zł · puste = do negocjacji';

  @override
  String get uploadCityLabel => 'miasto';

  @override
  String get uploadSending => 'Wysyłam pracę…';

  @override
  String get uploadPhotoFailed => 'Nie udało się wczytać zdjęcia.';

  @override
  String get uploadTipsTitle => 'Sfotografuj pracę';

  @override
  String get uploadTipsSteps =>
      '1. Światło dzienne, bez lampy błyskowej.\n2. Połóż pracę na ciemnym, gładkim tle.\n3. Telefon równo nad pracą, cała praca w kadrze.';

  @override
  String get uploadTipsNote =>
      'Potem zaznaczysz rogi pracy, a aplikacja wyprostuje zdjęcie.';

  @override
  String get uploadTakePhoto => 'Zrób zdjęcie';

  @override
  String get uploadPickGallery => 'Wybierz z galerii';

  @override
  String get uploadCornersHint => 'Przesuń rogi na rogi pracy';

  @override
  String get uploadStraighten => 'Wyprostuj';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get chatSelfProfile => 'To twój profil. Nie możesz pisać do siebie.';

  @override
  String get chatEmpty => 'Napisz pierwszą wiadomość.';

  @override
  String get chatLoadError =>
      'Nie udało się pobrać wiadomości. Spróbuj ponownie.';

  @override
  String get chatInputHint => 'Napisz wiadomość';

  @override
  String get chatSend => 'Wyślij';

  @override
  String get chatPinnedArtwork => 'Praca w wiadomości';

  @override
  String get chatUnpinArtwork => 'Odepnij pracę';

  @override
  String get chatInboxTitle => 'Wiadomości';

  @override
  String get chatInboxEmpty => 'Nie masz jeszcze rozmów.';

  @override
  String get chatInboxError => 'Nie udało się pobrać rozmów. Spróbuj ponownie.';

  @override
  String get chatPurchaseInquiry => 'Zapytanie o zakup';

  @override
  String chatLikeHeader(String name) {
    return '$name polubił';
  }

  @override
  String get chatLikeMessage => 'Ta praca mi się podoba.';

  @override
  String get feedLike => 'Polub';

  @override
  String get feedLiked => 'Polubiono';

  @override
  String get feedLikeAlreadySent => 'Ta praca jest już polubiona.';

  @override
  String get feedLikeFailed => 'Nie udało się polubić pracy. Spróbuj ponownie.';

  @override
  String get chatReserve => 'Zarezerwuj';

  @override
  String get chatMarkSold => 'Oznacz jako sprzedaną';

  @override
  String get chatNotSent => 'Nie wysłano. Dotknij, by ponowić.';

  @override
  String get chatSending => 'wysyłanie…';

  @override
  String get chatConfirmSoldTitle => 'Oznaczyć pracę jako sprzedaną?';

  @override
  String get chatConfirmReserveTitle => 'Zarezerwować tę pracę?';

  @override
  String get chatConfirmSoldBody =>
      'Praca nie będzie już widoczna jako dostępna.';

  @override
  String get chatConfirmReserveBody =>
      'Praca zostanie oznaczona jako zarezerwowana.';

  @override
  String get chatMarkedSold => 'Praca oznaczona jako sprzedana.';

  @override
  String get chatReserved => 'Praca zarezerwowana.';

  @override
  String get chatStatusForbidden =>
      'Status pracy może zmienić tylko jej właściciel.';

  @override
  String get chatStatusGone => 'Ta praca już nie istnieje.';

  @override
  String get chatStatusError =>
      'Nie udało się zmienić statusu pracy. Spróbuj ponownie.';

  @override
  String get chatToday => 'Dziś';

  @override
  String get chatYesterday => 'Wczoraj';

  @override
  String get chatYesterdayShort => 'wczoraj';

  @override
  String chatPreviewMine(String body) {
    return 'Ty: $body';
  }

  @override
  String get searchHint => 'Szukaj po @nazwie';

  @override
  String get searchPrompt => 'Wpisz @nazwę lub imię.';

  @override
  String get searchEmpty => 'Nikogo nie znaleziono.';

  @override
  String get searchError => 'Nie udało się wyszukać. Spróbuj ponownie.';

  @override
  String get authTagline => 'Miejsce na sztukę, którą warto przekazać dalej.';

  @override
  String get authSignUpTitle => 'Załóż konto';

  @override
  String get authSignInTitle => 'Witaj ponownie';

  @override
  String get authSignUpSubtitle => 'Dołącz, by odkrywać i udostępniać prace.';

  @override
  String get authSignInSubtitle =>
      'Zaloguj się, by odkrywać i udostępniać prace.';

  @override
  String get authUsername => 'Nazwa użytkownika';

  @override
  String get authUsernameInvalid =>
      'Użyj 3–30 liter, cyfr, podkreśleń lub kropek.';

  @override
  String get authPassword => 'Hasło';

  @override
  String get authShowPassword => 'Pokaż hasło';

  @override
  String get authHidePassword => 'Ukryj hasło';

  @override
  String get authPasswordInvalid => 'Hasło musi mieć od 8 do 128 znaków.';

  @override
  String get authPleaseWait => 'Chwileczkę…';

  @override
  String get authSignUp => 'Załóż konto';

  @override
  String get authSignIn => 'Zaloguj się';

  @override
  String get authHaveAccount => 'Masz już konto? Zaloguj się';

  @override
  String get authNoAccount => 'Nie masz konta? Załóż je';

  @override
  String get authWrongCredentials =>
      'Nieprawidłowa nazwa użytkownika lub hasło.';

  @override
  String get authUsernameTaken => 'Ta nazwa użytkownika jest już zajęta.';

  @override
  String get authInvalidInput =>
      'Podaj poprawną nazwę użytkownika i hasło od 8 do 128 znaków.';

  @override
  String authConnectTimeout(String url) {
    return 'Przekroczono czas połączenia z $url. Sprawdź adres API i backend.';
  }

  @override
  String authReceiveTimeout(String url) {
    return 'API pod adresem $url nie odpowiedziało na czas.';
  }

  @override
  String authUnreachable(String url) {
    return 'Brak połączenia z $url. Na telefonie użyj adresu IP komputera w sieci LAN.';
  }

  @override
  String get authSignUpFailed =>
      'Nie udało się założyć konta. Spróbuj ponownie.';

  @override
  String get authSignInFailed => 'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get authSignUpSaveFailed =>
      'Nie udało się bezpiecznie zapisać konta. Spróbuj ponownie.';

  @override
  String get authSignInSaveFailed =>
      'Nie udało się bezpiecznie zapisać logowania. Spróbuj ponownie.';

  @override
  String get feedUntitled => 'Bez tytułu';

  @override
  String get feedStatusAvailable => 'dostępna';

  @override
  String get feedStatusReserved => 'zarezerwowana';

  @override
  String get feedStatusSold => 'sprzedana';

  @override
  String get feedStatusNotForSale => 'nie na sprzedaż';

  @override
  String feedPriceLine(String price, String status) {
    return '$price zł · $status';
  }

  @override
  String get feedViewOnWall => 'Zobacz na ścianie';

  @override
  String get feedSetWallpaper => 'Ustaw jako tapetę';

  @override
  String get feedMessageArtist => 'Napisz o tej pracy';

  @override
  String get feedNoImage => 'Ta praca nie ma obrazu.';

  @override
  String get feedWallpaperSet => 'Tapeta ustawiona.';

  @override
  String get feedWallpaperFailed => 'Nie udało się ustawić tapety.';

  @override
  String get feedWallpaperAndroidOnly => 'Tapeta działa tylko na Androidzie.';

  @override
  String get feedDetailArtist => 'autor';

  @override
  String get feedDetailCity => 'miasto';

  @override
  String get feedDetailSize => 'wymiary';

  @override
  String get feedDetailPrice => 'cena';

  @override
  String get feedDetailTags => 'tagi';

  @override
  String get feedDetailDescription => 'opis';

  @override
  String get feedOfferMessage => 'Czy rozważysz sprzedaż tej pracy?';

  @override
  String feedOfferMessageWithPrice(String price) {
    return 'Czy rozważysz sprzedaż tej pracy za $price zł?';
  }

  @override
  String get feedOfferUnavailable => 'Ta praca nie jest już dostępna.';

  @override
  String get feedOfferAlreadySent => 'Oferta na tę pracę została już wysłana.';

  @override
  String get feedOfferFailed =>
      'Nie udało się wysłać oferty. Spróbuj ponownie.';

  @override
  String get feedOfferSignIn => 'Zaloguj się, aby złożyć ofertę';

  @override
  String get feedOfferSent => 'Oferta wysłana';

  @override
  String get feedOfferToBuy => 'Zaproponuj zakup';

  @override
  String get feedOfferChecking => 'Sprawdzam status oferty…';

  @override
  String get feedOfferCheckFailed =>
      'Nie udało się sprawdzić statusu oferty. Spróbuj ponownie.';

  @override
  String get feedLoadFailed => 'Nie udało się pobrać prac. Spróbuj ponownie.';

  @override
  String get feedCityTitle => 'Skąd pokazywać prace?';

  @override
  String get feedCityHint => 'Najpierw to miasto, potem coraz dalej.';

  @override
  String get feedCityMine => 'Moje miasto';

  @override
  String get feedCityMineUnset => 'ustaw w edycji profilu';

  @override
  String get wallIntroTitle => 'Zrób zdjęcie ściany';

  @override
  String get wallIntroBody =>
      'Ten telefon nie obsługuje AR. Sfotografuj ścianę na wprost i ułóż na niej pracę.';

  @override
  String get wallTakePhoto => 'Zrób zdjęcie';

  @override
  String get wallPickFromGallery => 'Wybierz z galerii';

  @override
  String get wallShare => 'Udostępnij';

  @override
  String get wallGestureHint => 'przeciągnij · dwa palce: rozmiar i obrót';

  @override
  String get wallFrameNone => 'brak';

  @override
  String get wallFrameBlack => 'czarna';

  @override
  String get wallFrameWhite => 'biała';

  @override
  String get wallFrameOak => 'dąb';

  @override
  String get wallFrameWalnut => 'orzech';

  @override
  String get wallFrameGold => 'złota';

  @override
  String get wallFrameMetal => 'metal';

  @override
  String get wallFrameMat => 'passe-partout';

  @override
  String get wallFrameWhiteMat => 'biała z passe-partout';

  @override
  String get wallLoadFailed => 'Nie udało się pobrać pracy. Spróbuj ponownie.';

  @override
  String get wallpaperSettingsTitle => 'Ustawienia';

  @override
  String get wallpaperTitle => 'Tapeta';

  @override
  String get wallpaperCurrent => 'Obecna tapeta';

  @override
  String get wallpaperAutoTitle => 'Zmieniaj tapetę automatycznie';

  @override
  String get wallpaperAutoSubtitle => 'Losowa praca z feedu.';

  @override
  String get wallpaperUnitMinutes => 'Minuty';

  @override
  String get wallpaperUnitHours => 'Godziny';

  @override
  String get wallpaperUnitDays => 'Dni';

  @override
  String get wallpaperInterval => 'Co ile';

  @override
  String get wallpaperIntervalDecrease => 'Krótszy odstęp';

  @override
  String get wallpaperIntervalIncrease => 'Dłuższy odstęp';

  @override
  String wallpaperIntervalMinutes(int count) {
    return '$count min';
  }

  @override
  String wallpaperIntervalHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny',
      many: '$count godzin',
      few: '$count godziny',
      one: '$count godzina',
    );
    return '$_temp0';
  }

  @override
  String wallpaperIntervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String get wallpaperIntervalNote =>
      'Android może opóźniać zmiany. Najkrótszy odstęp to 15 minut.';

  @override
  String get wallpaperLoadFailed => 'Nie udało się wczytać ustawień tapety.';

  @override
  String get wallpaperUpdateFailed => 'Nie udało się zmienić ustawień tapety.';

  @override
  String wallpaperSaveFailed(String error) {
    return 'Nie udało się zapisać ustawień tapety: $error';
  }

  @override
  String get wallpaperAndroidOnly =>
      'Automatyczna tapeta działa tylko na Androidzie.';

  @override
  String get commonDelete => 'Usuń';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get profileEdit => 'Edytuj profil';

  @override
  String get profileMessage => 'Napisz';

  @override
  String get profileMessageAboutWork => 'Napisz o tej pracy';

  @override
  String get profileLoadError =>
      'Nie udało się wczytać profilu. Spróbuj ponownie.';

  @override
  String get profileFollow => 'Obserwuj';

  @override
  String get profileFollowing => 'Obserwujesz';

  @override
  String get profileFollowSignIn => 'Zaloguj się, żeby obserwować.';

  @override
  String get profileFollowError => 'Nie udało się. Sprawdź połączenie.';

  @override
  String profileWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pracy',
      many: '$count prac',
      few: '$count prace',
      one: '$count praca',
    );
    return '$_temp0';
  }

  @override
  String profileForSaleCount(int count) {
    return '$count na sprzedaż';
  }

  @override
  String profileFollowersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obserwujących',
      many: '$count obserwujących',
      few: '$count obserwujących',
      one: '$count obserwujący',
    );
    return '$_temp0';
  }

  @override
  String get profileOpenForCommissions => 'Przyjmuję zlecenia';

  @override
  String get profileSectionBio => 'O mnie';

  @override
  String get profileSectionPinned => 'Wyróżnione';

  @override
  String get profileSectionGallery => 'Galeria';

  @override
  String get profileSectionForSale => 'Na sprzedaż';

  @override
  String get profileSectionLinks => 'Linki';

  @override
  String get profileReserved => 'rezerwacja';

  @override
  String profilePrice(String price) {
    return '$price zł';
  }

  @override
  String profileLinkCopied(String link) {
    return 'Skopiowano: $link';
  }

  @override
  String get profileAvatar => 'Zdjęcie profilowe';

  @override
  String get profileBanner => 'Baner';

  @override
  String get profileBannerPickWork => 'Która praca na baner?';

  @override
  String get profilePictureWrongType =>
      'To nie wygląda na zdjęcie JPEG, PNG ani WebP.';

  @override
  String get profilePictureTooBig => 'Zdjęcie jest za duże (max 15 MB).';

  @override
  String get profilePictureUploadError => 'Nie udało się wysłać zdjęcia.';

  @override
  String get profilePictureFromPhone => 'Z galerii telefonu';

  @override
  String get profilePictureFromWork => 'Jedna z moich prac';

  @override
  String get profileLayoutGrid => 'Siatka';

  @override
  String get profileLayoutMasonry => 'Mozaika';

  @override
  String get profileLayoutColumn => 'Katalog';

  @override
  String get profileLayoutStrip => 'Taśma';

  @override
  String get profilePinnedWorks => 'Wyróżnione prace';

  @override
  String profilePinnedHint(int max) {
    return 'Do $max prac na górze profilu. Zapisuje się od razu.';
  }

  @override
  String get profilePinnedEmpty => 'Nic jeszcze nie wyróżniono.';

  @override
  String get profilePinnedChoose => 'Wybierz';

  @override
  String get profilePinnedSaveError =>
      'Nie udało się zapisać wyróżnionych prac.';

  @override
  String get profileGalleryLayout => 'Układ galerii';

  @override
  String get profileGalleryColumns => 'Kolumny';

  @override
  String get profileGalleryGap => 'Odstęp między pracami';

  @override
  String get profilePictures => 'Zdjęcia';

  @override
  String get profilePicturesHint => 'Zmieniają się od razu, bez zapisywania.';

  @override
  String get profileAboutYou => 'O tobie';

  @override
  String get profileName => 'Imię lub pseudonim';

  @override
  String get profileUsername => 'Nazwa użytkownika';

  @override
  String get profileUsernameHint => 'litery, cyfry, _ i .';

  @override
  String get profileHeadline => 'Hasło przewodnie';

  @override
  String get profileHeadlineHint => 'np. Olej, kurz i powolne popołudnia';

  @override
  String get profileAffiliation => 'Uczelnia, pracownia lub miasto';

  @override
  String get profileAffiliationHint => 'np. ASP Kraków · II rok';

  @override
  String get profileHomeCity => 'Twoje miasto';

  @override
  String get profileHomeCityHint => 'Feed pokazuje najpierw prace z okolicy.';

  @override
  String get profileCity => 'Miasto';

  @override
  String get profileCityHint => 'wybierz z listy';

  @override
  String get profileCommissions => 'Zlecenia';

  @override
  String get profileCommissionsHint => 'Pulsująca plakietka przy twoim zdjęciu';

  @override
  String profileLinksHint(int max) {
    return 'Portfolio, Instagram, sklep. Do $max.';
  }

  @override
  String profileLinkField(int number) {
    return 'Link $number';
  }

  @override
  String get profileSectionOrder => 'Kolejność sekcji';

  @override
  String get profileSectionOrderHint =>
      'Przytrzymaj i przeciągnij. Wyłączone sekcje znikają z profilu.';

  @override
  String get profileAvatarCircle => 'Koło';

  @override
  String get profileAvatarRounded => 'Miękki';

  @override
  String get profileAvatarSquare => 'Kwadrat';

  @override
  String get profileAvatarArch => 'Łuk';

  @override
  String get profileAvatarHexagon => 'Plaster';

  @override
  String get profileAvatarBlob => 'Kleks';

  @override
  String get profileArtworkShape => 'Kształt prac';

  @override
  String get profileArtworkShapeHint =>
      'Obowiązuje w galerii, wyróżnionych i na sprzedaż.';

  @override
  String get profileArtworkSharp => 'Ostre rogi';

  @override
  String get profileArtworkRounded => 'Zaokrąglone';

  @override
  String get profileArtworkArch => 'Okno (łuk)';

  @override
  String get profilePresets => 'Gotowe motywy';

  @override
  String get profileFont => 'Czcionka';

  @override
  String get profileColors => 'Kolory';

  @override
  String get profileColorsHint =>
      'Przeciągaj w próbniku: podgląd zmienia się na żywo.';

  @override
  String get profileColorBackground => 'Tło';

  @override
  String get profileColorText => 'Tekst';

  @override
  String get profileColorAccent => 'Akcent';

  @override
  String profileColorPickerTitle(String color) {
    return 'Kolor: $color';
  }

  @override
  String get profileTexture => 'Faktura tła';

  @override
  String get profileTextureNone => 'Gładkie';

  @override
  String get profileTextureGrain => 'Ziarno';

  @override
  String get profileTextureDots => 'Kropki';

  @override
  String get profileTextureGrid => 'Kratka';

  @override
  String get profileContrastWarning =>
      'Tekst może być słabo czytelny na tym tle.';

  @override
  String get profileContrastFix => 'Popraw';

  @override
  String get profilePresetPaper => 'Papier';

  @override
  String get profilePresetTerracotta => 'Terakota';

  @override
  String get profilePresetNight => 'Noc';

  @override
  String get profilePresetPink => 'Róż';

  @override
  String get profilePresetArcade => 'Arcade';

  @override
  String get profilePresetSage => 'Szałwia';

  @override
  String get profilePresetInk => 'Atrament';

  @override
  String get profilePresetSketchbook => 'Szkicownik';

  @override
  String get profilePresetMustard => 'Musztarda';

  @override
  String get profilePresetLavender => 'Lawenda';

  @override
  String get profilePresetRed => 'Czerwień';

  @override
  String get profilePresetGraphite => 'Grafit';

  @override
  String get profileTabText => 'Tekst';

  @override
  String get profileTabStyle => 'Styl';

  @override
  String get profileTabShapes => 'Kształty';

  @override
  String get profileTabGallery => 'Galeria';

  @override
  String get profileTabSections => 'Sekcje';

  @override
  String get profileSaved => 'Zapisano. Wygląda świetnie!';

  @override
  String get profileUsernameTaken => 'Ta nazwa użytkownika jest już zajęta.';

  @override
  String get profileInvalidFields =>
      'Sprawdź pola: nazwa użytkownika to 3–30 liter, cyfr, _ lub ., a linki zaczynają się od https://';

  @override
  String get profileSaveError => 'Nie udało się zapisać. Sprawdź połączenie.';

  @override
  String get profileLeaveTitle => 'Wyjść bez zapisywania?';

  @override
  String get profileLeaveBody => 'Zmiany wyglądu i tekstów przepadną.';

  @override
  String get profileLeaveStay => 'Zostań';

  @override
  String get profileLeaveGo => 'Wyjdź';

  @override
  String get profileClosePreview => 'Zamknij podgląd';

  @override
  String get profileRandomLook => 'Losuj wygląd';

  @override
  String get profileFullPreview => 'Pełny podgląd';

  @override
  String get profileUndoChanges => 'Cofnij zmiany';

  @override
  String get profileYourProfile => 'Twój profil';

  @override
  String get profileUnsaved => 'Niezapisane zmiany';

  @override
  String get profileAllSaved => 'Wszystko zapisane';

  @override
  String get feedTipDetails => 'Kliknij opis pracy, aby zobaczyć szczegóły';
}
