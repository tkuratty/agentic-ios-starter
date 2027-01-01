---
name: check-screens
description: Runs the app in its own simulator and looks at the screens in light and dark mode, with very large text and in every language, and presses what changed. Use after any change to a screen, a text, a colour, the icon or what happens when something is pressed, and before taking store screenshots.
---

# Check the screens

## Start when

Something a person sees or can do in the app has changed.

## Steps

1. Run `scripts/look.sh`. It makes a simulator of its own and photographs the first screen in every language: light, dark, and with the largest text. The pictures are in `build/looks/`.
2. Open every picture. Look for cut or overlapping text, unreadable contrast, a wrong language, things under the notch, and controls that cannot be reached.
3. Open the other screens you changed. `KEEP=yes scripts/look.sh` leaves the simulator on. Use the simulator tools of the session, or launch arguments the app reads in debug builds only. Look at them in the same three ways, and also at: nothing there yet, an error, and a long text.
4. Press every operation the change added or changed, in the app built from this commit, from the first tap to the saved result. Do it once as intended, and then the way people do: twice quickly, again while the screen is still moving, with more than one item, going back halfway, and after closing and opening the app. Look at what was saved, not only at the screen. For a bug, first see it happen in the old build under the same conditions.
   If you cannot press something, write "not pressed" with the reason. If the tool for it was refused, stop there (`AGENTS.md`, "When an action is refused") and do not press in another way.
5. Turn the iPhone on its side.
6. Read the accessibility tree, or try VoiceOver's order: every button has a name, a picture that matters has a description, and nothing is told by colour alone.
7. When done, delete the simulator you kept, with the command `look.sh` printed. Never use, change or erase one of the user's.

## Checkpoint

- A list of the screens and ways you looked at, with what you saw. "The script ran" is not a check.
- A list of the changed operations: what you pressed, what happened, what was saved, and on which commit. What was not pressed is in it too, with the reason.
- The pictures of changed screens are sent to the user, or named in the report.

## Left to the user

Whether it looks right to them. Speed, camera, sound, heat and touch show only on a real iPhone.
