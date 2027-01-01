---
name: check-screens
description: Runs the app in its own simulator and looks at the screens in light and dark mode, with very large text and in every language. Use after any change to a screen, a text, a colour or the icon, and before taking store screenshots.
---

# Check the screens

## Start when

Something a person sees has changed.

## Steps

1. Run `scripts/look.sh`. It makes a simulator of its own and photographs the first screen in every language: light, dark, and with the largest text. The pictures are in `build/looks/`.
2. Open every picture. Look for cut or overlapping text, unreadable contrast, a wrong language, things under the notch, and controls that cannot be reached.
3. Open the other screens you changed. `KEEP=yes scripts/look.sh` leaves the simulator on. Use the simulator tools of the session, or launch arguments the app reads in debug builds only. Look at them in the same three ways, and also at: nothing there yet, an error, and a long text.
4. Turn the iPhone on its side.
5. Read the accessibility tree, or try VoiceOver's order: every button has a name, a picture that matters has a description, and nothing is told by colour alone.
6. When done, delete the simulator you kept, with the command `look.sh` printed. Never use, change or erase one of the user's.

## Checkpoint

- A list of the screens and ways you looked at, with what you saw. "The script ran" is not a check.
- The pictures of changed screens are sent to the user, or named in the report.

## Left to the user

Whether it looks right to them. Speed, camera, sound, heat and touch show only on a real iPhone.
