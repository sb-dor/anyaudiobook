# Changelog

Every release of the app has a section here: its version from `pubspec.yaml` (without the build
number) and its date. Changes are added under `[Unreleased]` in the pull request that makes them;
the release renames that section to the new version. Write for the people who use the app: what
changed for them, not which files changed. See `docs/rules/configuration.md`, "Changelog".

## [Unreleased]

### Added

- The app's own day and night colours, which follow the system, and the fonts Onest and Literata.
- Large system text enlarges the app's text up to one and a half times.
- On Android the app's colours run behind the status bar and the navigation bar.
- Three tabs, Library, Notes and Voices, which stand at the bottom or at a side edge as the
  window allows.
- On the folding iPhone the tabs at the side stand beside the clock and camera, no wider than
  elsewhere.
- The library: your books with how far each one is, the last opened on top, as a list on a phone
  and as covers on a wide window.
- Adding a book from a PDF, EPUB, FB2, DOCX or TXT file: its title, author, language and voice can
  be changed before it is added, and a file that cannot be read says why. A file that takes a
  while to fetch can be cancelled, and a full storage is said in words.
- Book details: change the title, author, language or voice of a book that is in the library.
- Delete a book, with its notes and saved places; the question says what goes, and your file is not
  touched.
- A long press or right click on a book (or Shift+F10, the Menu key, Control+Return, or a screen
  reader's actions) offers its details and deleting it.
- The app starts with the choice of a voice: ten voices, each with a sample in English and in
  Russian to hear before anything is downloaded. The terms of the voices can be read there too.
- The Voices tab: hear the voices, change the default one, see the space they take and remove them.
  Your books and notes stay. A book's own voice is chosen from the same list, with the samples.
- The terms of the voices can also be read in the Voices tab, and lead to the licences of all the app
  uses.
- The voices are downloaded in the background: the download goes on after a lost connection, can be
  paused, and says what to do when something is in its way.
- Books are read aloud, also with the screen off. The lock screen, the notification and headphones
  play, pause and move by a sentence; a call pauses the book, which goes on after it, and headphones
  pulled out pause it. The place is kept, sentence by sentence.
- A sample of a voice pauses the book, is heard on an iPhone set to silent, and lets the music of
  another app go on after it.
- The player: the text follows the voice, sentence by sentence, and a tap on a sentence reads from
  there. Move by sentence or paragraph, see the time left in the chapter, change the speed and the
  voice, set a sleep timer, and choose the size of the text and the day or night theme under "Aa".
- On an unfolded phone, a tablet and a computer the player shows the chapters beside the text, and
  a tap opens one. A phone folded halfway has the text on its upper half and large buttons on the
  lower one, and nothing stands on the fold.
- "Save place" marks the sentence that is read, and takes the mark away again. The button beside "Aa"
  opens the chapters and the saved places; with a pane beside the text the places stand under the
  notes. A tap on one goes there.
- On a Mac Space plays and pauses in the player, the left and right arrows move by a sentence, and
  with Shift by a paragraph.
- On Notes and Voices a small bar shows the book being read, and pauses it.
- On a phone folded halfway nothing stands on the fold on any page: the books and the voices are on
  the upper half with their buttons below, or each half has its own part.
- By a fold that runs down the tabs at the bottom stand on both sides of it, none on the fold; the list
  of voices keeps its place when a phone is folded or unfolded; and the Tab key and a screen reader go
  through one half of a page before the other.
- On a low screen with large text a voice can be seen and heard before the voices are downloaded.
- On a phone held sideways the pages reach the edges of the screen, also beside the camera, and lists
  scroll behind the bar at the bottom.
- In small windows with large text no button is cut off and no word of the app is broken.
- On a Mac the window can be made no smaller than the pages need.
- Notes: write what you think about the sentence you hear. The voice waits while you write, and goes
  on afterwards if it was reading. The sentence is marked blue in the book, and the Notes tab lists
  all notes by book, to change, to delete, or to listen on from there. What you type is not lost by
  turning or folding the device, nor when Android ends the app in the background.
- The app is called Anyaudiobook, with a capital letter, also under its icon and among the recent apps on
  Android, and in the window and the menus on a Mac.

## [1.0.0] - 2026-12-24

### Added

- Created the project with its architecture: initialization, dependencies, localization and the
  home screen.
