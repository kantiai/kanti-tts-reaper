# Kanti Tiny for REAPER

Type a line and it is on your track. A small English voice that speaks offline, 254 KB.

**[Hear it](https://kantiai.com/?utm_source=reapack&utm_medium=listing)**: type a sentence and listen in your browser.

Good for scratch narration, game dialogue, voice cues, and for timing a script before the actor comes. The voice runs on your computer. There is no account, no API key and no network request when it speaks.

## Quick start

1. In REAPER with [ReaPack](https://reapack.com), open **Extensions > ReaPack > Import repositories...** and paste:

   ```
   https://github.com/kantiai/kanti-tts-reaper/raw/main/index.xml
   ```

2. Open **Extensions > ReaPack > Browse packages...**, search for `Kanti`, right-click the package, choose **Install** and then **Apply**.
3. Open the action list, search for `Kanti Tiny` and run **Speak a line**.

## Two actions

| Action | What it does |
|---|---|
| Kanti Tiny - Speak a line | Asks for a sentence and puts the take at the edit cursor, on the selected track |
| Kanti Tiny - Voice the notes of selected items | Speaks the notes of every selected item, each at its own place, on a track named Kanti Tiny |

A whole script at once: make an empty item for each line, write the line in its notes, select them all and run the second action. One undo takes everything back.

You get 24 kHz mono WAV files in your project folder.

## What it needs

- REAPER 6.20 or newer.
- macOS (Apple silicon and Intel), Windows x64, or Linux (x64 and arm64).

English only.

## Tested

[Every change runs in the real REAPER 7.86](.github/workflows/test.yml) on Linux and Windows: 50 sentences are compared sample for sample, both actions make their items, and one undo takes them back. On Linux the package is also installed by the real ReaPack from the address above.

## A voice of your own

Want your own voice in this size, for a game or a product? See [kantiai.com/for-products](https://kantiai.com/for-products/?utm_source=reapack&utm_medium=listing).

## Licence

Code and voice are Apache-2.0. Keep `LICENSE`, `NOTICE` and `CMUDICT-LICENSE` with copies. The voice is built from [kanti-sdk](https://github.com/kantiai/kanti-sdk).
