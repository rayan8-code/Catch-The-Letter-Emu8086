# Catch the Letter - EMU8086 Game

A classic assembly language game built for the EMU8086 emulator. Test your reflexes by catching the falling letters before it's too late!

## 🎮 Gameplay
- Random letters fall from the top of the screen.
- **Your goal:** Press the corresponding key on your keyboard to "catch" the letter before it hits the bottom.
- **Winning:** Catch 10 letters to advance to the next level. Reach and complete Level 10 to win the game!
- **Game Over:** Pressing the wrong key will immediately end the game.

## 📊 Features
- **Levels:** 10 increasingly difficult levels. As you progress, the letters fall and blink faster.
- **Scoring System:** Track your current Score, Level, and Catches directly on the screen.
- **Randomization:** Uses a custom random number generator to spawn letters at different columns.
- **Blinking Effect:** Letters briefly disappear and reappear as they fall, adding an extra layer of challenge!

## 🚀 How to Run
1. Download and install [EMU8086](https://emu8086-microprocessor-emulator.en.softonic.com/).
2. Clone or download this repository.
3. Open `coalprojectfinal.asm` in the EMU8086 IDE.
4. Click the **Emulate** button.
5. In the emulator window, click **Run** to start the game!

## 🛠️ Technical Details
- **Language:** 8086 Assembly
- **Environment:** DOS / EMU8086 Emulator
- **Interrupts used:** 
  - `INT 10h` for Video/Screen manipulation (setting cursor, printing chars)
  - `INT 16h` for Keyboard input
  - `INT 1Ah` for System Time (used for delay and randomization seed)
  - `INT 21h` for DOS API (printing strings, numbers)
