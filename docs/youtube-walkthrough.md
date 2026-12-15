# I Built a 3D Player Controller for Godot 4.8

**~4 minutes.** I’d open with the glider jump, then use the Guide’s little quest to tie the demo together. Brackets are edit notes, not narration.

## 0:00–0:20 | Cold open

*[Show the jump from Glider Tower. Cut on the glider opening, then match-cut from a splash to the underwater view. Flash two-player split screen just before the title.]*

“Somebody asked for a video going over my Godot character controller, so here it is. That’s the same player scene gliding off a tower, diving into a pool, and running in split screen. I’ll show you what’s in the demo, then drop the player into a blank level.”

## 0:20–1:15 | Run, climb, glide, swim

*[Start in the courtyard. Show a short run and slide, then switch from third person to first person in the same spot. Use the demo’s teleport buttons to cut straight to the climbing wall and tower.]*

“Here’s the basic movement. You can walk, sprint, jump, crouch, and slide. The player brings its own camera, and you can switch between third and first person without swapping out the character.”

*[At the wall, leave the contextual button hint visible. At the tower, let the glider shot breathe.]*

“Watch the button hints as I go up the wall and then into the water. The HUD tells you what the buttons do *right now*. In the pool, crouch dives and jump brings you back up. Underwater, that stamina bar is also your breath meter.”

## 1:15–2:00 | Give the movement a purpose

*[Cut back to the courtyard. Talk to the Guide, zoom in on the quest tracker, then cut to the swim objective completing. Open the inventory on the apples.]*

“Here’s a tiny example of how the pieces connect. Talk to the Guide and you get an errand: take a dip in the pool. Swimming checks off the objective, and the reward goes into your inventory. Two apples. Very reasonable pay for a swim.”

*[Optional five-second insert: equip a sword and shield, then show one clean block or parry in a scene you have set up. If you use the shot, read the next line.]*

“Equipment can change what the player can do, too. With a shield equipped, you can block a hit or time a parry.”

## 2:00–3:10 | Put it in your own project

*[Cut to GitHub Releases, then a clean Godot project. Show both folders in the FileSystem panel. Drag in `player.tscn` above a floor with collision and run the scene. Keep the first successful jump in the edit.]*

“For your own project, grab the release ZIP and bring over both folders: the player controller and Controls. Controls is what the player uses for its input hints, so don’t leave that one behind.”

“Here’s a test level with a floor and a light. Drag in `player.tscn`, put it above the floor, and hit Play. The camera and HUD come with it. You don’t need to enable the plugin just to use the scene. If you want the editor tools, that’s when you turn it on under Project Settings.”

*[Select Player in the Inspector. Point to the paraglider setting, then cut back to the character moving.]*

“If you’re building a small platformer, start with movement and the camera. Leave the glider off until you actually have somewhere to glide from.”

## 3:10–3:40 | Split screen

*[Run `split_screen_demo.tscn`. With two gamepads, move one player while the other stays still, then swap. Keep both HUDs visible.]*

“This is the local split-screen demo. Each controller drives its own player, and each player gets their own camera and HUD. This is two people on one machine. The Steam multiplayer setup is separate, and I’ve linked the instructions below.”

## 3:40–4:00 | Close

*[End on the browser demo, then show the wiki’s Getting Started page. On-screen text: PLAY THE DEMO · DOWNLOAD · SETUP GUIDE.]*

“If you just want to see how it feels, play the browser demo first. If you want to put it in your own project, the download and setup guide are below. And if there’s a part you want me to break down next, let me know in the comments.”

## YouTube description links

- [Play the demo](https://timothycope.com/godot-3d-player-controller-addon/)
- [Download v3.0.1](https://github.com/kirbycope/godot-3d-player-controller-addon/releases/tag/v3.0.1)
- [Setup guide](https://github.com/kirbycope/godot-3d-player-controller-addon/wiki/Getting-Started)
- [Multiplayer and split screen](https://github.com/kirbycope/godot-3d-player-controller-addon/wiki/Multiplayer-and-Split-Screen)
