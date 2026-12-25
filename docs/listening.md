# Listening

How a book is read aloud: who does what, and why it is done that way. Measured figures come from
[the voice test](voice-test.md), which says where and how; the others are constants in the files named here.
What the app should do is in [the design](superpowers/specs/2026-12-24-audiobook-v1-design.md).

## Who does what

| Part | File | Its job |
|---|---|---|
| Page | `lib/listening/widgets/listening_screen.dart` | Shows the state, sends events |
| Bloc | `lib/listening/bloc/listening_bloc.dart` | The open book, the place, calls, the sleep timer, the lock screen |
| Narrator | `lib/narration/data/book_narrator.dart` | Which sentence is made next, and which is heard |
| Speech maker | `lib/narration/data/speech_maker.dart` | Turns a text into a sound file, in an isolate of its own |
| Audio output | `lib/narration/data/audio_output.dart` | Plays the files one after another with `just_audio` |
| Sound session | `lib/narration/data/sound_session.dart` | Asks the system for the sound; tells of calls and pulled headphones |
| Media controls | `lib/narration/data/media_controls.dart` | Lock screen, notification, headphone buttons |

A tap goes down: page, bloc, narrator, output. News comes back as streams: the output tells which
sentence began, the narrator tells its new state, the bloc shows it.

They are put together in `lib/initialization/data/initialize_dependencies.dart`, in the step "Listening".
There is one bloc for the whole app, so the voice goes on when the page is left. The engine and the
player start with the first sentence that is asked for, by Play or by a jump, not with the app.

Settings and voices reach the bloc through `lib/home/widgets/home_config_widget.dart`: blocs do not know
each other here.

**The narrator is the one that knows where the voice is.** The bloc reads the narrator's `state` and never
what an event says about it: an event may have waited in the queue and be about the book before. All that
follows a move is done in one place, `_followed` in the bloc: save the place, look at the sleep timer,
change the lock screen, and tell the sound session when the book falls silent. That is `standBy`: other apps
stay as they are. Only `release` gives them the sound back, when a book was opened without playing or could
not be opened, when it is closed, and when the voices are removed.

## Why commands never wait for the voice

Making a sentence takes from a part of a second to several seconds, and the engine cannot be stopped
halfway. If a button waited for it, ten quick taps on "next" would be ten sentences of silence.

So every command of `IBookNarrator` returns at once. The new state is there when it returns, and the work
goes on behind it:

- A jump, another book, another voice or another language starts a new **run**. What an older run had asked
  for is thrown away when it comes.
- One piece is made at a time, also across runs.
- After a jump nothing sounds for 0.3 s (`quietAfterJump`). Of quick taps only the last target is
  heard. Play ends this wait.

The speech maker must have its own isolate: a call into the engine blocks the isolate it runs in. When it
does not answer for 60 s, the isolate is replaced and the sentence counts as failed.

## Sentences ahead, joined without stops

While the voice is wanted, the narrator keeps at least 3 sentences **and** 30 s of sound ready after the
current one. It keeps the files of 5 sentences behind and 20 ahead for steps and jumps, and deletes the
rest. The files are in a folder of their own under `narration/` in the temporary folder. What a crash
leaves there goes at the next start.

A long sentence would keep the listener waiting. When nothing is ready, `shortBeginning`
(`packages/book_reader/lib/src/sentences.dart`) cuts a sentence of more than 80 characters after its first
part. That part is made and heard first, the rest follows. Otherwise a sentence is made whole, because it
sounds better.

The output gives the player only the **next** file, and only when nothing else waits in it. On Apple
systems each change of the playlist while a file waits stops the voice in the middle of a word for about
0.1 s. The other traps of the player are told in the comments of `audio_output.dart` and measured in
[the voice test](voice-test.md). Read both before changing the order of its calls.

A sentence that cannot be made or played is skipped, and the error is reported without its text. One that
fails while the book is paused is not skipped: Play tries it again. The voice stops with the status `failed`:

- after three such sentences in a row, or at the end of the book when nothing was heard since the last
  jump, the last change of voice or language, or the opening of the book;
- at once when the player fails with more than a refused file;
- when the player stands still at three files in a row, though it calls that playing.

The page says so, and Play tries again.

## What happens when

| When | What the listener gets |
|---|---|
| Another speed | At once. Nothing is made anew: sentences are made at normal speed, and the player changes the speed and keeps the pitch |
| Another voice or language | The current sentence again from its start. All that was made is deleted |
| Another default voice | The same, but only for a book without a voice of its own |
| Another book | The place of the first is saved, then the second is read from the database. Minutes left on the sleep timer go on with it; "this chapter" does not |
| The same book again | It goes on as it was. Opened at a sentence, as from a note, it goes there; opened to play, it plays |
| A call | The voice pauses, and goes on after it. Pause during the call cancels that. The lock screen keeps saying "playing", since Android would not let the app back into the foreground afterwards |
| Headphones pulled out, or another player took the sound for good | The voice pauses and stays silent |
| The sleep timer's end | The sentence is read to its end, then the voice pauses and the timer is off |
| A note is written | The voice pauses while the note is open, and goes on afterwards if it was reading |
| A sample of a voice is played | The book pauses |
| The voices are removed | The voice stops, and the player offers the download |
| The end of the book | The status `finished`. Play begins at the top |

More about two of these:

- **Calls.** `just_audio` hears of a call only while something sounds. The session is therefore asked for
  the sound before the first sentence is ready, and the player's own handling is off
  (`handleInterruptions: false`).
- **Sleep timer.** The minutes run only while the book is being read, not during a pause
  (`lib/listening/models/sleep_watch.dart`, `lib/listening/models/sleep_countdown.dart`).

## The screen off, the app behind

- iOS: the background mode `audio` in `ios/Runner/Info.plist`.
- Android: `audio_service` runs a foreground service while a book is being read.
- macOS slows down an app that works in the background. `lib/narration/data/work_activity.dart` asks it not
  to while sentences are made for a voice that is wanted.

## The page

`lib/listening/widgets/book_text_view.dart` keeps the sentence that is read in the upper part of the page. A
scroll by hand stops that. "Back to the voice" brings the text back to the voice; a tap on a sentence, or the
choice of a chapter, a saved place or a note, brings the voice to the listener.

The ring around the button (`lib/listening/widgets/play_button.dart`) comes only after 0.3 s of waiting, or
0.6 s after a jump. Otherwise it would flash at every tap.

The time left is an estimate from the number of letters. The real length of every sentence corrects it.

Where things stand in a window is decided in `lib/_core/layout/listening_layout.dart`.

## Where the place is saved

In the database, table `Books` (`packages/database/lib/src/books_table.dart`): `currentSentence` and
`finished`. It is written whenever the voice comes to another sentence, so a crash loses one sentence at
most. `lib/listening/data/place_writer.dart` does one write at a time and skips places that are out of date.
A failed write is made good by the next sentence.

A finished book opens at its start.

## The voices

The engine is Supertonic 3 (int8) through `sherpa_onnx`. The seven files are not part of the app. Their
names, sizes and SHA-256 are in `lib/voice_download/models/voice_files.dart`, their address in
`Config.voiceBaseUrl` (`lib/_core/constant/config.dart`). They lie in `voices/supertonic-3/` in the
application support folder. On Android and iOS they are kept out of the system's backups.

How they are fetched (`lib/voice_download/data/background_file_downloader.dart`,
`lib/voice_download/data/pieced_file.dart`):

- In pieces of 2 MiB, so that a lost connection costs little. On Android and iOS the system fetches
  them, also with the app behind; on macOS the app does.
- 3 at once on Android and macOS, 6 on iOS. When the app leaves the front, iOS is given all pieces that are
  left, because it wakes the app for more only when it has fetched all it was given.
- The files on the disk are the only record of what has arrived. Pieces are joined in order and deleted, so
  the download needs little more room than the voices themselves.

How they are checked (`lib/voice_download/data/voice_download_repository.dart`): a file counts only when its
size and its SHA-256 are right. A wrong one is deleted and fetched once more; if it is wrong again, the
listener is told. The SHA-256 checksum is worked out once; later starts compare the size and the date of the
file.

The speech maker looks at the sizes again before it loads the voices: **a file that is cut short makes the
engine end the whole app**, and no `catch` helps.

## Privacy

Book text never goes into a log or an error. `SpeechException` says only what kind of fault it was. The
engine's debug output stays off, because it prints the text. One rare message of the engine cannot be
switched off: see "What the app must respect" in [the voice test](voice-test.md).

The title of the book is another matter: the lock screen and the notification show it, so the system has it.
iOS writes it into its own log, from its media code in the app's process and in others.

## Known limits

- At a speed other than 1 the player pauses about 0.1 s between two files on Apple systems, also between the
  beginning and the rest of one sentence.
- A change of speed stops the voice once for about 0.1 s on macOS.
- Korean and Japanese sentences above 120 characters are cut by the engine itself, with 0.3 s of silence in
  between.
- Phones with 2 to 3 GB of memory may close the app in the background.
- No real phone has been measured yet.

## Checked on devices

`integration_test/first_book_test.dart` (see "Tests"), debug builds, 25 December 2026. No real phone was among
them:

| Device | System | Result |
|---|---|---|
| A Mac with an M3 Pro | macOS 26 | Passed, about 25 s |
| iPhone 17e, **simulator** | iOS 27.3 | Passed, 26 s |
| `anyaudiobook_phone_16k`, **emulator** with memory pages of 16 KB | Android 17 | Passed, 6 min 41 s |

On each, the voice chosen at the first launch read the book, also after the app was opened again. The button
went to the next paragraph, and the voice went on by itself after a note. The book opened again at the sentence
where it was left, which was neither that of the jump nor that of the note.

The complete log of each device, the system's lines too, was searched for the book's title, its sentences, the
text of the note and the name of the file. Nothing was found on macOS and Android. On iOS there was only the
title, in 62 lines of the system's media code (see "Privacy"), and in none that the app writes.

Still open, for a real phone. The results belong here, each with the device, the system and the date:

- a whole chapter with the screen off;
- a screen reader;
- airplane mode;
- ten minutes at double speed;
- a search of the logs for book text after these.

## Tests

The narrator, the output and the bloc are tested without sound in `test/narration/` and `test/listening/`,
with the fakes in `test/helpers/`. `integration_test/audio_output_test.dart` and
`integration_test/speech_maker_test.dart` run the real player and the real engine on a device. The second one
needs the voices downloaded there; without them the tests that speak are skipped. A change to
the output needs the first of them on Android **and** on an Apple system: the player behaves differently on
each.

`integration_test/first_book_test.dart` goes through the whole app with the real voices: the choice of a voice,
their download, a book from a file, listening, a note, and the same place after the app is opened again. It
gets the voices from a server you start, with the seven files in one folder; without an address it is skipped:

```bash
python3 -m http.server 8941 --bind 127.0.0.1 --directory <folder with the files>
flutter test integration_test/first_book_test.dart -d macos --no-uninstall \
  --dart-define=VOICE_BASE_URL=http://127.0.0.1:8941
```

- The iOS simulator uses the same address. For the Android emulator this computer is `http://10.0.2.2:8941`.
- **Without `--no-uninstall`, `flutter test` removes the app from a phone, a simulator or an emulator when it
  is done**, with the books and voices that were in it.
- The test keeps its files in a temporary folder of its own and its settings in memory, so the library of an
  app in use is not touched. It plays without sound.
- The display of a Mac must not go off during the test: no frame is drawn then, and the test stands still and
  fails. `caffeinate -d` in front of the command keeps it on.
- It fetches the voices with a plain download, as the system's download service writes only to the app's real
  folder. The download in the background is therefore not covered. The file picker is replaced too.
