# The voice test

Can a phone make speech faster than it is heard? The goals are under "Proof that it works" in
[the design](superpowers/specs/2026-12-24-audiobook-v1-design.md).

**Not decided yet.** No real phone has been measured. A simulator and an emulator run on the Mac's
processor, so they show that the parts work together, not how fast a phone is. Still open: an iPhone and
a mid-range Android phone, 10 minutes each with the screen off, and the owner's choice of voices and names.

## Results, 24 December 2026

Supertonic 3 int8, sherpa_onnx 2.0.4, voice 0, 5 steps, 2 threads, English and Russian in turn. "Work" is
seconds of work for one second of sound: the average over sentences.

| | Goal, on a phone | Mac (M3 Pro) | iPhone Duo simulator, iOS 27.3 | Android 13 emulator, 4 cores, 2 GB |
|---|---|---|---|---|
| Build | release | release | debug | release |
| Work, en / ru | 0.4 at most | 0.15 / 0.14 | 0.19 / 0.18 | 0.40 / 0.31 |
| Work, slowest sentence | | 0.17 | 0.35 | 0.72 |
| First sound, short beginning, en / ru | 2 s at most | 0.5 / 0.7 s | 0.5 / 1.0 s | 1.7 / 1.3 s |
| First sound, whole long sentence, en / ru | | 2.1 / 2.2 s | 2.5 / 2.3 s | 6.6 / 3.8 s |
| Ran out of sound | 0 | 0 | 0 | 0 |
| Played | 10 min | 2 min | 3 min | 3 min |
| Screen off | all of it | no | most of it | nearly all of it |
| Peak memory of the app | | 509 MB | 777 MB (debug) | 405 MB |

The Android 13 emulator was still busy starting up during the first sentences, and drew its screen on the processor.
Its later sentences were faster.

A longer run the same day, on an Android 17 emulator with 16 KB memory pages (4 cores, 4 GB, release build): 12
minutes, all with the screen off, never out of sound; first sound 0.5 s (en) and 0.8 s (ru); work 0.63 on
average, slowest sentence 1.64; peak memory 597 MB.

That average is not Android's. Work was 0.12 to 0.20 until macOS lowered the priority of the emulator, which it
did after one to two minutes with the emulator's screen off; from then on it was 0.5 to 1.6. The whole emulator
became 4 to 5 times slower at that moment, a checksum outside the app too. Three minutes with the screen on
stayed at 0.12 to 0.19. Android kept the app in its foreground group with the screen off. So: for work on an
emulator, keep its screen on, or read only the first minute.

On the Mac, 3 steps took about 0.7 of the work of 5, and 4 threads were no clear gain over 2.

## What the app must respect

- The short beginning is needed: a whole long sentence misses 2 s even on the Mac.
- When the engine fails, `generateWithConfig` returns empty samples and does not throw. Check for that.
- The engine can print the sentence: to stderr, and on Android to the system log. It happens when it works
  out one of four exact lengths (0.139, 0.348, 5.921 and 95.09 s) and its two roundings of it disagree; the
  samples are then empty. Only 5.921 s is in reach at the normal speed, an estimated 1 sentence in 20
  million. No check before the call can tell: the length comes from the model
  (`offline-tts-supertonic-impl.cc:422` in 2.0.4).
- `OfflineTts.free()` must be called: ending the isolate does not release the engine's memory.
- Do not empty the player with `setAudioSources([])`: on macOS it kept and replayed the previous file.
- macOS slowed the app 5 to 7 times when it worked in the background without playing. Holding
  `ProcessInfo.beginActivity` while sentences are made ended that.
- A voice file that is cut short makes the engine end the whole app, not throw. Check the sizes before
  loading.
- For `ko` and `ja` the engine cuts a text above 120 characters itself (300 in the other languages) and
  joins the pieces with 0.3 s of silence. A language it does not know gives empty samples.
- Heard files must leave `just_audio`'s playlist: on macOS each one costs about 0.3 MB, and at 1000 of them
  adding one more holds up the app for 0.4 s. Take them out one at a time: with 0.10.6 on macOS the player
  loses its place when several before the current one go together.
- On macOS `just_audio` 0.10.6 can stand still for good, and call that playing, when a file is added in the
  last moments of the one before: 53 times in 202 tries made for it. `position` does not show it, because it
  is only worked out from the clock, nor do the player's events: the new file comes with the last position
  of the one before. Setting the speed it already has started the player again every time. The output asks
  that way 0.2 s after a file began: in 260 such tries the silence before the second file was 0.42 s at most.
- On macOS every change of the playlist while a file waits behind the current one, even an empty one, stops
  the one that sounds for 80 to 130 ms, in the middle of a word (0.10.6): the waiting file is taken out of
  the native queue and put back. Several changes in one file each cost that again. iOS runs the same code
  and did the same, measured on the iPhone 17 simulator (iOS 27.3), not on a phone: 10 stops of 84 to 130 ms
  in 6 files, and none since the output gives the player one file at a time. With nothing waiting a change
  costs nothing, nor does setting the speed the file already has. A new speed stops it once for about 110
  ms, pause and play for about 80 ms more than the pause. So the player gets only the next file, and only
  when nothing else waits in it.
- It announces the next file 1 to 2 ms before it comes to it. A file added in between makes the pause before
  the announced one about 120 ms longer, so the output waits 100 ms after the announcement.
- At any speed other than 1 the Apple player pauses about 0.1 s between two files by itself (107 to 131 ms
  at 0.8 and 1.5 on macOS), also between two pieces of one sentence.
- On Android `just_audio` 0.10.6 announces the next file with the state of the one before. A file that is
  missing or broken is therefore `ready` for a moment, only without a length, and fails up to 2 s later. A
  healthy one that was added in the last 10 ms of the one before looks the same until its length comes, 1 to
  15 ms later. A few of those (6 in 240) are passed over: `completed` without a length, and not heard. So
  `ready` without a length is not the start of a sentence, and a file passed over is loaded once more.
- On the 2 GB emulator Android closed another app to free memory while ours played. Phones with 2 to 3 GB
  are at risk of losing ours too.
