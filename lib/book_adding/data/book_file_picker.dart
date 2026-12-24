import 'dart:io';

import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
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
/// The error of the platform may name the file, so only its type is kept.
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

Future<XFile?> _openFile(List<XTypeGroup> groups) => openFile(acceptedTypeGroups: groups);

/// [IBookFilePicker] over the system's file picker.
final class BookFilePicker implements IBookFilePicker {
  BookFilePicker({
    Future<XFile?> Function(List<XTypeGroup> groups) openFile = _openFile,
    bool? picksCopies,
    Future<Directory> Function()? copyFolder,
  }) : _open = openFile,
       _picksCopies =
           picksCopies ??
           (defaultTargetPlatform == TargetPlatform.android ||
               defaultTargetPlatform == TargetPlatform.iOS),
       _copyFolder = copyFolder ?? _platformCopyFolder;

  final Future<XFile?> Function(List<XTypeGroup> groups) _open;

  /// Android and iOS give a copy of the chosen file; macOS gives the file itself.
  final bool _picksCopies;

  /// The folder those copies are made in.
  final Future<Directory> Function() _copyFolder;

  /// The cache folder on Android, the temporary one on iOS.
  static Future<Directory> _platformCopyFolder() async =>
      defaultTargetPlatform == TargetPlatform.iOS ? Directory.systemTemp : getTemporaryDirectory();

  @override
  Future<PickedBook?> pick() async {
    try {
      final file = await _open(const <XTypeGroup>[_books]);
      return file == null ? null : PickedBook(path: file.path, name: file.name);
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(BookPickException('${error.runtimeType}'), stackTrace);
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
