import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'generated_localization_en.dart';
import 'generated_localization_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of GeneratedLocalization
/// returned by `GeneratedLocalization.of(context)`.
///
/// Applications need to include `GeneratedLocalization.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/generated_localization.dart';
///
/// return MaterialApp(
///   localizationsDelegates: GeneratedLocalization.localizationsDelegates,
///   supportedLocales: GeneratedLocalization.supportedLocales,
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
/// be consistent with the languages listed in the GeneratedLocalization.supportedLocales
/// property.
abstract class GeneratedLocalization {
  GeneratedLocalization(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static GeneratedLocalization of(BuildContext context) {
    return Localizations.of<GeneratedLocalization>(context, GeneratedLocalization)!;
  }

  static const LocalizationsDelegate<GeneratedLocalization> delegate =
      _GeneratedLocalizationDelegate();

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
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ru')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'anyaudiobook'**
  String get appTitle;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @voicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Voices'**
  String get voicesTitle;

  /// No description provided for @localeCode.
  ///
  /// In en, this message translates to:
  /// **'en_US'**
  String get localeCode;

  /// No description provided for @languageCode.
  ///
  /// In en, this message translates to:
  /// **'en'**
  String get languageCode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get language;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @routes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get routes;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @starred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get starred;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @exception.
  ///
  /// In en, this message translates to:
  /// **'Exception'**
  String get exception;

  /// No description provided for @anErrorHasOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error has occurred'**
  String get anErrorHasOccurred;

  /// No description provided for @anExceptionHasOccurred.
  ///
  /// In en, this message translates to:
  /// **'An exception has occurred'**
  String get anExceptionHasOccurred;

  /// No description provided for @tryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get tryAgainLater;

  /// No description provided for @invalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get invalidFormat;

  /// No description provided for @timeOutExceeded.
  ///
  /// In en, this message translates to:
  /// **'Time out exceeded'**
  String get timeOutExceeded;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @unimplemented.
  ///
  /// In en, this message translates to:
  /// **'Unimplemented'**
  String get unimplemented;

  /// No description provided for @notImplementedYet.
  ///
  /// In en, this message translates to:
  /// **'Not implemented yet'**
  String get notImplementedYet;

  /// No description provided for @unsupportedOperation.
  ///
  /// In en, this message translates to:
  /// **'Unsupported operation'**
  String get unsupportedOperation;

  /// No description provided for @fileSystemException.
  ///
  /// In en, this message translates to:
  /// **'File system error'**
  String get fileSystemException;

  /// No description provided for @assertionError.
  ///
  /// In en, this message translates to:
  /// **'Assertion error'**
  String get assertionError;

  /// No description provided for @badStateError.
  ///
  /// In en, this message translates to:
  /// **'Bad state error'**
  String get badStateError;

  /// No description provided for @badRequest.
  ///
  /// In en, this message translates to:
  /// **'Bad request'**
  String get badRequest;

  /// No description provided for @unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized'**
  String get unauthorized;

  /// No description provided for @forbidden.
  ///
  /// In en, this message translates to:
  /// **'Forbidden'**
  String get forbidden;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @notAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Not acceptable'**
  String get notAcceptable;

  /// No description provided for @requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timeout'**
  String get requestTimeout;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get tooManyRequests;

  /// No description provided for @internalServerError.
  ///
  /// In en, this message translates to:
  /// **'Internal server error'**
  String get internalServerError;

  /// No description provided for @badGateway.
  ///
  /// In en, this message translates to:
  /// **'Bad gateway'**
  String get badGateway;

  /// No description provided for @serviceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Service unavailable'**
  String get serviceUnavailable;

  /// No description provided for @gatewayTimeout.
  ///
  /// In en, this message translates to:
  /// **'Gateway timeout'**
  String get gatewayTimeout;

  /// No description provided for @unknownServerError.
  ///
  /// In en, this message translates to:
  /// **'Unknown server error'**
  String get unknownServerError;

  /// No description provided for @anUnknownErrorWasReceivedFromTheServer.
  ///
  /// In en, this message translates to:
  /// **'An unknown error was received from the server'**
  String get anUnknownErrorWasReceivedFromTheServer;

  /// No description provided for @logOutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOutButton;

  /// No description provided for @logInButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logInButton;

  /// No description provided for @exitButton.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitButton;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpButton;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @copyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyButton;

  /// No description provided for @moveButton.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveButton;

  /// No description provided for @renameButton.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameButton;

  /// No description provided for @uploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadButton;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @shareLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get shareLinkButton;

  /// No description provided for @removeFromStarredButton.
  ///
  /// In en, this message translates to:
  /// **'Remove from starred'**
  String get removeFromStarredButton;

  /// No description provided for @addToStarredButton.
  ///
  /// In en, this message translates to:
  /// **'Add to starred'**
  String get addToStarredButton;

  /// No description provided for @moveToTrashButton.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrashButton;

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreButton;

  /// No description provided for @profileButton.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileButton;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @surname.
  ///
  /// In en, this message translates to:
  /// **'Surname'**
  String get surname;

  /// No description provided for @languageSelection.
  ///
  /// In en, this message translates to:
  /// **'Language selection'**
  String get languageSelection;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @application.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get application;

  /// No description provided for @authenticate.
  ///
  /// In en, this message translates to:
  /// **'Authenticate'**
  String get authenticate;

  /// No description provided for @authenticated.
  ///
  /// In en, this message translates to:
  /// **'Authenticated'**
  String get authenticated;

  /// No description provided for @authentication.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get authentication;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get database;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @usefulLinks.
  ///
  /// In en, this message translates to:
  /// **'Useful links'**
  String get usefulLinks;

  /// No description provided for @logOutDescription.
  ///
  /// In en, this message translates to:
  /// **'You will be logged out from your account'**
  String get logOutDescription;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get currentVersion;

  /// No description provided for @latestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get latestVersion;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @currentUser.
  ///
  /// In en, this message translates to:
  /// **'Current user'**
  String get currentUser;

  /// No description provided for @applicationVersion.
  ///
  /// In en, this message translates to:
  /// **'Application version'**
  String get applicationVersion;

  /// No description provided for @applicationInformation.
  ///
  /// In en, this message translates to:
  /// **'Application information'**
  String get applicationInformation;

  /// No description provided for @conectedDevices.
  ///
  /// In en, this message translates to:
  /// **'Connected devices'**
  String get conectedDevices;

  /// No description provided for @renewalDate.
  ///
  /// In en, this message translates to:
  /// **'Renewal date'**
  String get renewalDate;

  /// No description provided for @apiDomain.
  ///
  /// In en, this message translates to:
  /// **'API domain'**
  String get apiDomain;

  /// No description provided for @noPlan.
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get noPlan;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @ofSeparator.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get ofSeparator;

  /// No description provided for @libraryAddBook.
  ///
  /// In en, this message translates to:
  /// **'Add a book'**
  String get libraryAddBook;

  /// No description provided for @libraryEmptyTitlePhone.
  ///
  /// In en, this message translates to:
  /// **'Open a book from this phone'**
  String get libraryEmptyTitlePhone;

  /// No description provided for @libraryEmptyTitleTablet.
  ///
  /// In en, this message translates to:
  /// **'Open a book from this tablet'**
  String get libraryEmptyTitleTablet;

  /// No description provided for @libraryEmptyTitleMac.
  ///
  /// In en, this message translates to:
  /// **'Open a book from this Mac'**
  String get libraryEmptyTitleMac;

  /// No description provided for @libraryEmptyTextPhone.
  ///
  /// In en, this message translates to:
  /// **'PDF, EPUB, FB2, DOCX or TXT. The book stays on this phone, and so do your notes and your place in it.'**
  String get libraryEmptyTextPhone;

  /// No description provided for @libraryEmptyTextTablet.
  ///
  /// In en, this message translates to:
  /// **'PDF, EPUB, FB2, DOCX or TXT. The book stays on this tablet, and so do your notes and your place in it.'**
  String get libraryEmptyTextTablet;

  /// No description provided for @libraryEmptyTextMac.
  ///
  /// In en, this message translates to:
  /// **'PDF, EPUB, FB2, DOCX or TXT. The book stays on this Mac, and so do your notes and your place in it.'**
  String get libraryEmptyTextMac;

  /// No description provided for @libraryChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get libraryChooseFile;

  /// No description provided for @libraryAllBooks.
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get libraryAllBooks;

  /// No description provided for @libraryOtherBooks.
  ///
  /// In en, this message translates to:
  /// **'Other books'**
  String get libraryOtherBooks;

  /// No description provided for @libraryChapterOf.
  ///
  /// In en, this message translates to:
  /// **'Chapter {chapter} of {count}'**
  String libraryChapterOf(int chapter, int count);

  /// No description provided for @libraryNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get libraryNotStarted;

  /// No description provided for @libraryFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get libraryFinished;

  /// No description provided for @tryAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgainButton;

  /// No description provided for @bookReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the book'**
  String get bookReading;

  /// No description provided for @bookReadingPage.
  ///
  /// In en, this message translates to:
  /// **'Page {done} of {total}'**
  String bookReadingPage(int done, int total);

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @bookAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This book is already in your library'**
  String get bookAlreadyAdded;

  /// No description provided for @bookLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get bookLanguage;

  /// No description provided for @bookChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get bookChapters;

  /// No description provided for @bookVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get bookVoice;

  /// No description provided for @bookChaptersFound.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String bookChaptersFound(int count);

  /// No description provided for @bookCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Something wrong? Tap it to change it before you start.'**
  String get bookCheckHint;

  /// No description provided for @bookStartListening.
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get bookStartListening;

  /// No description provided for @bookAddToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add to library'**
  String get bookAddToLibrary;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get bookTitle;

  /// No description provided for @bookAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get bookAuthor;

  /// No description provided for @bookAddAuthor.
  ///
  /// In en, this message translates to:
  /// **'Add an author'**
  String get bookAddAuthor;

  /// No description provided for @languageAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get languageAutomatic;

  /// No description provided for @voiceDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get voiceDefault;

  /// No description provided for @problemPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'This PDF is photos of pages'**
  String get problemPhotosTitle;

  /// No description provided for @problemPhotosText.
  ///
  /// In en, this message translates to:
  /// **'There is no text inside it for a voice to read. Look for the same book as an EPUB, or as a PDF where you can select the words.'**
  String get problemPhotosText;

  /// No description provided for @problemLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This book is locked'**
  String get problemLockedTitle;

  /// No description provided for @problemLockedText.
  ///
  /// In en, this message translates to:
  /// **'It is protected against copying or needs a password, so a voice can’t read it. Look for a copy without protection.'**
  String get problemLockedText;

  /// No description provided for @problemUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'This kind of file can’t be read yet'**
  String get problemUnknownTitle;

  /// No description provided for @problemUnknownText.
  ///
  /// In en, this message translates to:
  /// **'Books in PDF, EPUB, FB2, DOCX and TXT can be read. Look for the same book in one of these.'**
  String get problemUnknownText;

  /// No description provided for @problemDamagedTitle.
  ///
  /// In en, this message translates to:
  /// **'This file is damaged'**
  String get problemDamagedTitle;

  /// No description provided for @problemDamagedText.
  ///
  /// In en, this message translates to:
  /// **'It can’t be opened. Get the file again and try once more.'**
  String get problemDamagedText;

  /// No description provided for @problemNoTextTitle.
  ///
  /// In en, this message translates to:
  /// **'There is no text in this book'**
  String get problemNoTextTitle;

  /// No description provided for @problemNoTextText.
  ///
  /// In en, this message translates to:
  /// **'There is nothing in it for a voice to read. Look for another copy of the book.'**
  String get problemNoTextText;

  /// No description provided for @problemGeneralText.
  ///
  /// In en, this message translates to:
  /// **'The book could not be added.'**
  String get problemGeneralText;

  /// No description provided for @bookNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The book was not saved: something went wrong. Try again.'**
  String get bookNotSaved;

  /// No description provided for @noSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough space'**
  String get noSpaceTitle;

  /// No description provided for @noSpaceCopyPhone.
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this phone for a copy of the book.'**
  String get noSpaceCopyPhone;

  /// No description provided for @noSpaceCopyTablet.
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this tablet for a copy of the book.'**
  String get noSpaceCopyTablet;

  /// No description provided for @noSpaceCopyMac.
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this Mac for a copy of the book.'**
  String get noSpaceCopyMac;

  /// No description provided for @bookNotSavedNoSpacePhone.
  ///
  /// In en, this message translates to:
  /// **'The book was not saved: there is not enough space on this phone.'**
  String get bookNotSavedNoSpacePhone;

  /// No description provided for @bookNotSavedNoSpaceTablet.
  ///
  /// In en, this message translates to:
  /// **'The book was not saved: there is not enough space on this tablet.'**
  String get bookNotSavedNoSpaceTablet;

  /// No description provided for @bookNotSavedNoSpaceMac.
  ///
  /// In en, this message translates to:
  /// **'The book was not saved: there is not enough space on this Mac.'**
  String get bookNotSavedNoSpaceMac;

  /// No description provided for @chooseAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get chooseAnotherFile;

  /// No description provided for @listeningChannel.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listeningChannel;

  /// No description provided for @listeningPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get listeningPlay;

  /// No description provided for @listeningPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get listeningPause;

  /// No description provided for @listeningNextSentence.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get listeningNextSentence;

  /// No description provided for @listeningPreviousSentence.
  ///
  /// In en, this message translates to:
  /// **'Previous sentence'**
  String get listeningPreviousSentence;

  /// No description provided for @listeningNextParagraph.
  ///
  /// In en, this message translates to:
  /// **'Next paragraph'**
  String get listeningNextParagraph;

  /// No description provided for @listeningPreviousParagraph.
  ///
  /// In en, this message translates to:
  /// **'Previous paragraph'**
  String get listeningPreviousParagraph;

  /// No description provided for @listeningSentence.
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get listeningSentence;

  /// No description provided for @listeningParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get listeningParagraph;

  /// No description provided for @listeningPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the voice ready'**
  String get listeningPreparing;

  /// No description provided for @listeningSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get listeningSpeed;

  /// No description provided for @listeningSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get listeningSpeedLabel;

  /// No description provided for @listeningSpeedValue.
  ///
  /// In en, this message translates to:
  /// **'{speed}×'**
  String listeningSpeedValue(double speed);

  /// No description provided for @listeningTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get listeningTimer;

  /// No description provided for @listeningLook.
  ///
  /// In en, this message translates to:
  /// **'Text size and theme'**
  String get listeningLook;

  /// No description provided for @listeningMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String listeningMinutes(int minutes);

  /// No description provided for @listeningMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String listeningMinutesLeft(int minutes);

  /// No description provided for @listeningChapterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes in this chapter'**
  String get listeningChapterNotes;

  /// No description provided for @listeningNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes in this chapter yet'**
  String get listeningNoNotes;

  /// No description provided for @listeningBackToVoice.
  ///
  /// In en, this message translates to:
  /// **'Back to the voice'**
  String get listeningBackToVoice;

  /// What a screen reader says for the sentence the voice is at.
  ///
  /// In en, this message translates to:
  /// **'{sentence} (current sentence)'**
  String listeningCurrentSentence(String sentence);

  /// No description provided for @listeningFailed.
  ///
  /// In en, this message translates to:
  /// **'Several sentences in a row could not be read aloud, so the voice has paused. Press Play to try again.'**
  String get listeningFailed;

  /// No description provided for @listeningIsReading.
  ///
  /// In en, this message translates to:
  /// **'{voice} is reading'**
  String listeningIsReading(String voice);

  /// No description provided for @listeningOnPause.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get listeningOnPause;

  /// No description provided for @listeningContents.
  ///
  /// In en, this message translates to:
  /// **'Chapters and saved places'**
  String get listeningContents;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// No description provided for @savedPlacesInBook.
  ///
  /// In en, this message translates to:
  /// **'Saved places in this book'**
  String get savedPlacesInBook;

  /// No description provided for @savedPlaceSave.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savedPlaceSave;

  /// No description provided for @savedPlaceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedPlaceSaved;

  /// What a screen reader calls the button that marks the current sentence, before savedPlaceSaved or savedPlaceNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savedPlaceLabel;

  /// No description provided for @savedPlaceNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get savedPlaceNotSaved;

  /// No description provided for @savedPlaceChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String savedPlaceChapter(int number);

  /// No description provided for @savedPlacesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet. Press “Save place” while you listen to come back to that sentence later.'**
  String get savedPlacesEmpty;

  /// No description provided for @savedPlaceNotChanged.
  ///
  /// In en, this message translates to:
  /// **'Your saved places were not changed: something went wrong. Try again.'**
  String get savedPlaceNotChanged;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteNew;

  /// No description provided for @noteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEdit;

  /// No description provided for @noteText.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get noteText;

  /// No description provided for @noteVoiceWaits.
  ///
  /// In en, this message translates to:
  /// **'{voice} waits while you write.'**
  String noteVoiceWaits(String voice);

  /// No description provided for @noteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: {count} of {limit} characters.'**
  String noteTooLong(int count, int limit);

  /// No description provided for @noteSave.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get noteSave;

  /// No description provided for @noteNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The note was not saved: something went wrong. Try again.'**
  String get noteNotSaved;

  /// No description provided for @noteDiscardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard what you wrote?'**
  String get noteDiscardQuestion;

  /// No description provided for @noteKeepWriting.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get noteKeepWriting;

  /// No description provided for @noteDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteDeleteQuestion;

  /// No description provided for @noteDeleteText.
  ///
  /// In en, this message translates to:
  /// **'What you wrote will be gone. The book stays as it is.'**
  String get noteDeleteText;

  /// No description provided for @noteNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'The note was not deleted: something went wrong. Try again.'**
  String get noteNotDeleted;

  /// No description provided for @notePlay.
  ///
  /// In en, this message translates to:
  /// **'Play from here'**
  String get notePlay;

  /// No description provided for @noteChapterTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}, {title}'**
  String noteChapterTitle(int number, String title);

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Press “Note” while you listen to write about the sentence you hear.'**
  String get notesEmpty;

  /// No description provided for @sleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop reading after'**
  String get sleepTitle;

  /// No description provided for @sleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String sleepMinutes(int minutes);

  /// No description provided for @sleepHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get sleepHour;

  /// No description provided for @sleepChapter.
  ///
  /// In en, this message translates to:
  /// **'This chapter'**
  String get sleepChapter;

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @sleepNotSet.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepNotSet;

  /// No description provided for @sleepNote.
  ///
  /// In en, this message translates to:
  /// **'Your place is saved when it stops, so you can go back to where you dozed off.'**
  String get sleepNote;

  /// No description provided for @sleepShortHour.
  ///
  /// In en, this message translates to:
  /// **'1 h'**
  String get sleepShortHour;

  /// No description provided for @sleepShortChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get sleepShortChapter;

  /// No description provided for @lookTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get lookTheme;

  /// No description provided for @lookSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get lookSystem;

  /// No description provided for @lookDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get lookDay;

  /// No description provided for @lookNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get lookNight;

  /// No description provided for @lookSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get lookSize;

  /// No description provided for @lookSizeOf.
  ///
  /// In en, this message translates to:
  /// **'Size {step} of {count}'**
  String lookSizeOf(int step, int count);

  /// No description provided for @bookDetails.
  ///
  /// In en, this message translates to:
  /// **'Book details'**
  String get bookDetails;

  /// No description provided for @bookGone.
  ///
  /// In en, this message translates to:
  /// **'This book is no longer in the library.'**
  String get bookGone;

  /// No description provided for @bookChangesNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The changes were not saved: something went wrong. Try again.'**
  String get bookChangesNotSaved;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get discardTitle;

  /// No description provided for @discardKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get discardKeep;

  /// No description provided for @discardButton.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardButton;

  /// No description provided for @bookDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete book'**
  String get bookDelete;

  /// No description provided for @bookDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String bookDeleteQuestion(String title);

  /// No description provided for @bookDeleteOnly.
  ///
  /// In en, this message translates to:
  /// **'The book and your place in it will be removed from the library.'**
  String get bookDeleteOnly;

  /// No description provided for @bookDeletePlaces.
  ///
  /// In en, this message translates to:
  /// **'Your saved places in it will be deleted too.'**
  String get bookDeletePlaces;

  /// No description provided for @bookDeleteNotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} note in it will be deleted too.} other{{count} notes in it will be deleted too.}}'**
  String bookDeleteNotes(int count);

  /// No description provided for @bookDeleteNotesAndPlaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} note and your saved places in it will be deleted too.} other{{count} notes and your saved places in it will be deleted too.}}'**
  String bookDeleteNotesAndPlaces(int count);

  /// No description provided for @bookDeleteFileKept.
  ///
  /// In en, this message translates to:
  /// **'The file you added it from stays where it is.'**
  String get bookDeleteFileKept;

  /// No description provided for @bookNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'The book was not deleted: something went wrong. Try again.'**
  String get bookNotDeleted;

  /// No description provided for @voicesOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{voice} is on the way'**
  String voicesOnTheWay(String voice);

  /// No description provided for @voicesArrived.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} MB'**
  String voicesArrived(int done, int total);

  /// No description provided for @voicesArrivedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent, plural, one{{percent} percent downloaded} other{{percent} percent downloaded}}'**
  String voicesArrivedPercent(int percent);

  /// No description provided for @voicesPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get voicesPause;

  /// No description provided for @voicesResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get voicesResume;

  /// No description provided for @voicesCarryOn.
  ///
  /// In en, this message translates to:
  /// **'If the connection drops, the download carries on from here. After it finishes, listening needs no internet.'**
  String get voicesCarryOn;

  /// No description provided for @voicesPickBook.
  ///
  /// In en, this message translates to:
  /// **'You can pick a book while you wait.'**
  String get voicesPickBook;

  /// No description provided for @voicesNoSpacePhone.
  ///
  /// In en, this message translates to:
  /// **'The voices need {size} MB. Free up some space on this phone, then try again. What has already arrived is kept.'**
  String voicesNoSpacePhone(int size);

  /// No description provided for @voicesNoSpaceTablet.
  ///
  /// In en, this message translates to:
  /// **'The voices need {size} MB. Free up some space on this tablet, then try again. What has already arrived is kept.'**
  String voicesNoSpaceTablet(int size);

  /// No description provided for @voicesNoSpaceMac.
  ///
  /// In en, this message translates to:
  /// **'The voices need {size} MB. Free up some space on this Mac, then try again. What has already arrived is kept.'**
  String voicesNoSpaceMac(int size);

  /// No description provided for @voicesStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'The download has stopped'**
  String get voicesStoppedTitle;

  /// No description provided for @voicesStoppedText.
  ///
  /// In en, this message translates to:
  /// **'Check the internet connection, then try again. What has already arrived is kept.'**
  String get voicesStoppedText;

  /// No description provided for @voicesDamagedTitle.
  ///
  /// In en, this message translates to:
  /// **'The voices arrived damaged'**
  String get voicesDamagedTitle;

  /// No description provided for @voicesDamagedText.
  ///
  /// In en, this message translates to:
  /// **'A part of them came through wrong twice. Try again: only that part is downloaded anew.'**
  String get voicesDamagedText;

  /// No description provided for @voicesFailedText.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again. What has already arrived is kept.'**
  String get voicesFailedText;

  /// No description provided for @voiceNora.
  ///
  /// In en, this message translates to:
  /// **'Nora'**
  String get voiceNora;

  /// No description provided for @voiceAlice.
  ///
  /// In en, this message translates to:
  /// **'Alice'**
  String get voiceAlice;

  /// No description provided for @voiceVera.
  ///
  /// In en, this message translates to:
  /// **'Vera'**
  String get voiceVera;

  /// No description provided for @voiceJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get voiceJune;

  /// No description provided for @voiceMila.
  ///
  /// In en, this message translates to:
  /// **'Mila'**
  String get voiceMila;

  /// No description provided for @voiceOscar.
  ///
  /// In en, this message translates to:
  /// **'Oscar'**
  String get voiceOscar;

  /// No description provided for @voiceTheo.
  ///
  /// In en, this message translates to:
  /// **'Theo'**
  String get voiceTheo;

  /// No description provided for @voiceDaniel.
  ///
  /// In en, this message translates to:
  /// **'Daniel'**
  String get voiceDaniel;

  /// No description provided for @voiceMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get voiceMax;

  /// No description provided for @voiceLeo.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get voiceLeo;

  /// No description provided for @voiceFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get voiceFemale;

  /// No description provided for @voiceMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get voiceMale;

  /// No description provided for @voiceHear.
  ///
  /// In en, this message translates to:
  /// **'Hear {voice}'**
  String voiceHear(String voice);

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop {voice}'**
  String voiceStop(String voice);

  /// No description provided for @voiceSampleText.
  ///
  /// In en, this message translates to:
  /// **'Hello, I’m {voice}. Shall we open a book?'**
  String voiceSampleText(String voice);

  /// No description provided for @voiceSampleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the samples'**
  String get voiceSampleLanguage;

  /// No description provided for @voiceSampleFailed.
  ///
  /// In en, this message translates to:
  /// **'This sample could not be played.'**
  String get voiceSampleFailed;

  /// No description provided for @voiceChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Who should read to you?'**
  String get voiceChoiceTitle;

  /// No description provided for @voicesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download voices, {size} MB'**
  String voicesDownload(int size);

  /// No description provided for @voicesFree.
  ///
  /// In en, this message translates to:
  /// **'Free. All ten come together, so you can switch later.'**
  String get voicesFree;

  /// No description provided for @voicesTerms.
  ///
  /// In en, this message translates to:
  /// **'Computer-made voices. By downloading you accept <link>their terms of use</link>'**
  String get voicesTerms;

  /// No description provided for @voicesTermsAgain.
  ///
  /// In en, this message translates to:
  /// **'Computer-made voices. <link>Their terms of use</link>'**
  String get voicesTermsAgain;

  /// No description provided for @voicesTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get voicesTermsTitle;

  /// No description provided for @allLicences.
  ///
  /// In en, this message translates to:
  /// **'<link>All licences in this app</link>'**
  String get allLicences;

  /// No description provided for @voicesUse.
  ///
  /// In en, this message translates to:
  /// **'Voices use {size} MB'**
  String voicesUse(int size);

  /// No description provided for @voicesDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {done} of {total} MB'**
  String voicesDownloading(int done, int total);

  /// No description provided for @voicesPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused: {done} of {total} MB'**
  String voicesPaused(int done, int total);

  /// No description provided for @voicesShowDownload.
  ///
  /// In en, this message translates to:
  /// **'Show download'**
  String get voicesShowDownload;

  /// No description provided for @voicesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get voicesRemove;

  /// No description provided for @voicesRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove the voices?'**
  String get voicesRemoveQuestion;

  /// No description provided for @voicesRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Your books and notes stay. To listen again, you will need to download the voices again, {size} MB.'**
  String voicesRemoveText(int size);

  /// No description provided for @voicesNotRemoved.
  ///
  /// In en, this message translates to:
  /// **'The voices were not removed: something went wrong. Try again.'**
  String get voicesNotRemoved;
}

class _GeneratedLocalizationDelegate extends LocalizationsDelegate<GeneratedLocalization> {
  const _GeneratedLocalizationDelegate();

  @override
  Future<GeneratedLocalization> load(Locale locale) {
    return SynchronousFuture<GeneratedLocalization>(lookupGeneratedLocalization(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_GeneratedLocalizationDelegate old) => false;
}

GeneratedLocalization lookupGeneratedLocalization(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return GeneratedLocalizationEn();
    case 'ru':
      return GeneratedLocalizationRu();
  }

  throw FlutterError(
    'GeneratedLocalization.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
