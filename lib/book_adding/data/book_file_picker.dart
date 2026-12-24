import 'dart:io';

import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Lets the user choose a book file.
abstract interface class IBookFilePicker {
  /// The chosen file; `null` when the picker was closed.
  ///
  /// Throws [BookPickException] when the chosen file cannot be had.
  Future<PickedBook?> pick();

  /// Removes [book] when it is a copy the picker made for the app. The user's own file stays.
  Future<void> discard(PickedBook book);
}

/// The picker failed.
///
/// The error of the platform may name the file, so only its type is kept: the code of the app's
/// own Android picker (`no_space`, `read_failed`), or the class of any other error.
final class BookPickException implements Exception {
  const BookPickException(this.errorType);

  final String errorType;

  @override
  String toString() => 'BookPickException($errorType)';
}

/// The kinds of files offered. macOS goes by extension and type id, iOS by type id (the one for
/// FB2 is declared in Info.plist), Android by MIME type.
const XTypeGroup _books = XTypeGroup(
  label: 'PDF, EPUB, FB2, DOCX, TXT',
  extensions: <String>['pdf', 'epub', 'fb2', 'zip', 'docx', 'txt'],
  uniformTypeIdentifiers: <String>[
    'com.adobe.pdf',
    'org.idpf.epub-container',
    'org.fictionbook.fb2',
    'public.zip-archive',
    'org.openxmlformats.wordprocessingml.document',
    'public.plain-text',
  ],
  mimeTypes: <String>[
    'application/pdf',
    'application/epub+zip',
    'application/x-fictionbook+xml',
    'application/x-fictionbook',
    'text/xml',
    'application/xml',
    'application/zip',
    'application/x-zip-compressed',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'text/plain',
    // Most phones know no type for FB2: without this it could not be chosen.
    'application/octet-stream',
  ],
);

/// On iOS another app may name its own type for .fb2, which would leave such files grey: any
/// file may be chosen there, and its content is checked.
XTypeGroup get _offered => defaultTargetPlatform == TargetPlatform.iOS
    ? XTypeGroup(
        label: _books.label,
        extensions: _books.extensions,
        uniformTypeIdentifiers: <String>[..._books.uniformTypeIdentifiers!, 'public.data'],
        mimeTypes: _books.mimeTypes,
      )
    : _books;

/// A system picker that gives one of the files of the [groups].
typedef OpenBookFile = Future<XFile?> Function(List<XTypeGroup> groups);

Future<XFile?> _openFile(List<XTypeGroup> groups) => openFile(acceptedTypeGroups: groups);

/// The app's own picker on Android (`BookPickerPlugin.kt`). The one of `file_selector` reads the
/// whole file into memory and renames its ending after the MIME type.
const MethodChannel _androidPicker = MethodChannel('anyaudiobook/book_picker');

Future<PickedBook?> _pickOnAndroid() async {
  final answer = await _androidPicker.invokeMapMethod<String, Object?>('pick', <String, Object?>{
    'mimeTypes': _books.mimeTypes,
  });
  return switch (answer) {
    null => null,
    {'path': final String path, 'name': final String name} => PickedBook(path: path, name: name),
    _ => throw const FormatException('Unexpected answer of the picker'),
  };
}

/// [IBookFilePicker] over the system's file picker.
final class BookFilePicker implements IBookFilePicker {
  BookFilePicker({
    OpenBookFile? openFile,
    bool? picksCopies,
    Future<Directory> Function()? copyFolder,
  }) : _openFileOverride = openFile,
       _picksCopies =
           picksCopies ??
           (defaultTargetPlatform == TargetPlatform.android ||
               defaultTargetPlatform == TargetPlatform.iOS),
       _copyFolder = copyFolder ?? _platformCopyFolder;

  /// Stands in for the system's picker in tests.
  final OpenBookFile? _openFileOverride;

  /// Android and iOS give a copy of the chosen file; macOS gives the file itself.
  final bool _picksCopies;

  /// The folder those copies are made in, at any depth.
  final Future<Directory> Function() _copyFolder;

  /// Whether a picker is up.
  bool _picking = false;

  /// The cache folder on Android, the temporary one on iOS.
  static Future<Directory> _platformCopyFolder() async =>
      defaultTargetPlatform == TargetPlatform.iOS ? Directory.systemTemp : getTemporaryDirectory();

  /// One picker at a time: a pick asked for while one is up gives `null`.
  @override
  Future<PickedBook?> pick() async {
    if (_picking) return null;
    _picking = true;
    try {
      if (_openFileOverride == null && defaultTargetPlatform == TargetPlatform.android) {
        return await _pickOnAndroid();
      }
      final file = await (_openFileOverride ?? _openFile)(<XTypeGroup>[_offered]);
      return file == null ? null : PickedBook(path: file.path, name: file.name);
    } on PlatformException catch (error, stackTrace) {
      Error.throwWithStackTrace(BookPickException(error.code), stackTrace);
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(BookPickException('${error.runtimeType}'), stackTrace);
    } finally {
      _picking = false;
    }
  }

  @override
  Future<void> discard(PickedBook book) async {
    if (!_picksCopies) return;
    try {
      // Links resolved and ".." gone: iOS names one folder in two ways.
      final folder = await (await _copyFolder()).resolveSymbolicLinks();
      final path = await File(book.path).resolveSymbolicLinks();
      if (!path.startsWith('$folder${Platform.pathSeparator}')) return;
      final file = File(path);
      await file.delete();
      // Android puts each copy in a folder of its own.
      if (file.parent.path != folder && await file.parent.list().isEmpty) {
        await file.parent.delete();
      }
    } on FileSystemException {
      // Gone already, or not to be removed: the system clears these folders itself. The error
      // names the file, so it is not reported.
    }
  }
}
