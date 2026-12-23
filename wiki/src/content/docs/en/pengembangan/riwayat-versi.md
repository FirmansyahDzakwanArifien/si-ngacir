---
title: Changelog
description: Si Ngacir's change notes, from the first playable version to the latest release.
---

All versions can be downloaded on [itch.io](https://cyphera-game.itch.io/si-ngacir).

## v0.17.1 — December 23, 2026

- **Endless Mode is locked** until Day 5 is finished. Players who already finished Day 5 keep access.
- **Web version:** if the download stalls for 20 seconds while loading, a **Reload** button appears.
- A [Report a Bug](/en/bermain/lapor-bug/) page and a GitHub bug form.

## v0.17.0 — November 29, 2026

- **Masbro Shop** (GDD section 12): 5 customization slots (Outfit, Head Orange, Hat, Glasses, Bag), **Free / Standard / Rare / Legend** tiers, and 12 new items: Chill Masbro, Meatball Vendor, Ride-Hailing, Kedai Chill CEO, City Hall Sultan, Fresh Mini Orange, Japanese Yuzu, Crystal Orange Crown, Ngacir Intern Cap, Roadwork Hard Hat, No-Melt Thermal Bag, and Cardboard Jetpack.
- **Try before you buy:** tap an item to try it on in the preview; coins are only spent when you press Buy.
- **Achievement rewards:** finish Day 1, deliver a package in 100% condition, or without any collision to unlock Free items. Rewards appear on the result card.
- **Legend** items can be tried on and will be sold as in-app purchases in the Play Store version.
- **In-game updates** (Android & Windows): when online, the main menu announces new versions. Content updates download right away and apply the next time you open the game, no reinstall. New settings: **Settings → Updates**.
- Existing players keep every item; the orange moves to its own Orange slot.

## v0.16.0 — November 25, 2026

- **Endless Mode (Overtime Shift):** a continuous 2D street scrolling upward. Pick up a package at the kiosk, deliver it to the customer, and earn score, streak coins, and extra ETA time with no scene break. The further you go the busier it gets: rivers and rafts, Kuro with banana peels, Pak Buldog, and rain. High score and best delivery count are saved permanently. Available from the Main Menu and the Ending screen.
- **Voice Artist recordings:** 8 real recordings for customers, senders, and pedestrians replace the placeholder voices.
- **New music and sound effects:** 5 theme tracks (menu, day gameplay, night gameplay, ending, endless) with seamless loops, plus 20 new/updated SFX (per-vehicle horns, cats, barking, splash, slip, crushed box, cutscene jingles). The meatball seller now calls "Ting-ting! So.. bakso!".
- **Gentler startup volume:** lower default music and SFX levels, with a fade-in when music first starts.
- **"II" pause button** now also shows on Web and Desktop, so you don't need Esc (which exits fullscreen).
- **Package pickup guide:** the kiosk row is clear of obstacles, with an "AMBIL PAKET!" sign, lane lines, and an arrow. Masbro can't reach the finish before picking up the package (Bos Koko reminds you over the radio).
- **Android APK updates without uninstalling** starting with this version (signed with a permanent key). Players on v0.15.0 or earlier need to uninstall one last time.

## v0.15.0 — November 2, 2026

- **New story: Kedai Chill.** Adapted from the Story Writer team's document. Masbro now owns Kedai Chill and must pay Rp350,000 of overdue rent within five days as a probationary on-foot courier at Ngacir Express. The nights after each day take place at Kedai Chill; the passing ending turns the stall into the city couriers' rest stop.
- **New cast and portraits:** Boss Koko (cockatoo head courier), Nana (VIP duck customer), Kuro "El Gato" (rival courier from CepatKilat Corp), Pak Buldog (neighborhood guard), the Landlord, and Mr. Mayor.
- **New packages:** Hot Fritters, Birthday Cake & Betta Tank, Ice Cream, VIP Laptop, and the Crystal Orange Statue, with new day titles.
- **Nana, the impatient customer** (Days 1 and 4): double late deductions, 3-star cap if late, a tip if perfect.
- **Kuro and banana peels** (from Day 2): he sometimes drops banana peels that make Masbro slide one tile.
- **Pak Buldog** (Days 3–5): barks when Masbro passes close, triggering **panic mode** (faster steps, but easy to slip).
- **Boss Koko's earpiece:** shouts just below the top bar when the package is nearly ruined or time is running out.
- **Head Orange:** a free starter hat accessory, worn from the start.
- Cutscene music renamed: `music/sedih` and `music/tegang` (plus `sfx/sting_tegang` and the `sfx/bark` bark).
- Merged from PR #69: NPC voices when Masbro gets close, music ducking, cheerful gameplay music, and the **M** key to mute all sound.
- Leaner CI: builds only for Pull Requests and release tags, docs changes don't trigger builds, and older runs are cancelled automatically.

## v0.14.0 — October 11, 2026

- **Rafts redrawn:** one wooden panel per tile, split by rope lashings, almost a full tile tall. A raft's length reads at a glance and its edges match where you can stand (the ring marker was removed).
- **New river platforms:** 2- and 3-tile wooden boats in several colors, one bench per tile.
- **New road vehicles:** bajaj (1 tile), angkot (2 tiles), and city bus (4 tiles, 2 package damage). The vehicle mix differs each day.
- 3D models updated too: paneled rafts, boats, bajaj, angkot, and bus.

## v0.13.0 — October 11, 2026

Playtest fixes:

- **Cutscenes on phones:** tap anywhere (text box, picture) to continue; Auto mode is faster.
- **Keyboard controls:** one press = one step; continuous walking only while a key is held, at the same pace as on phones.
- **Coins:** go straight into the wallet, the top-bar coin counter matches the shop, and coins are kept even if the package breaks.
- **Rivers:** dividers and alternating colors between lanes, more forgiving landings at raft ends.
- **Play Again** for every day after passing, to keep collecting coins.
- **Sound in the web version** works again.

## v0.12.0 — October 9, 2026

- 3D View (beta) is now also available in the browser.

## v0.11.0 — October 9, 2026

- **3D View (beta)** for Windows and Android: roads, vehicles, and Masbro in 3D with an angled camera, same rules as before.

## v0.10.1 — October 9, 2026

- Fix: the helmet no longer breaks if Masbro is hit before picking up the package.
- Longer maps.

## v0.10.0 — October 9, 2026

- **Pick up the package first:** Masbro sets off without a package, picks it up at the sender's stall midway along the route, then delivers it.
- Longer maps with more frequent checkpoints.

## v0.9.0 — October 9, 2026

- **Poster-style look:** gradient shading, sunlight, cloud shadows, power poles, LEVEL NEXT signboards, vehicle headlights in the rain, Masbro with a backpack and pixel glasses.
- **Comic-style impact effects:** BRAK!, BYUR!, GEDEBUK!, TENG!, KRAK!

## v0.8.2 — October 9, 2026

- **Story Album**, the **Previously…** recap on Continue, and **Auto** mode in cutscenes.

## v0.8.1 — October 9, 2026

- Fix: empty cutscenes in exported builds.
- Dedicated cutscene music: a sad theme for Nana and a tense theme for Bang Kilat.

## v0.8.0 — October 9, 2026

- Dialogue cutscenes with character portraits and nights at home with Nana.
- Accessibility: text size, color-blindness filters, reduce motion.
- Themed loading screen, auto-pause, phone vibration.

## v0.7.0 — October 8, 2026

- English language and language selection.
- A different location each day: housing complex, market, school, downtown, business district.

## v0.6.0 — October 8, 2026

- Responsive layout for portrait and landscape phones and widescreens; swipe controls; new menu.

## v0.5.0 / v0.5.1 — October 8, 2026

- Customers wait and react in front of their houses.
- Street folk: drivers, pedestrians, a meatball vendor, Bang Kilat.
- **Masbro's Shop** and accessories.
- Contextual tutorial tips.

## v0.4.0 — October 8, 2026

- Long **procedural maps** with a scrolling camera.
- Static hazards, coins, and power-ups.
- Rivers and rafts.
- Checkpoints.

## v0.3.0 — October 8, 2026

- Flat kawaii look for characters, world, menus, HUD, and cutscene illustrations.
- Hop animations, particles, and screen transitions.

## v0.2.0 — October 8, 2026

- First playable version: Days 1–5, savings, and endings.
- Street cats, rain, and Pak Ojan.
- Story cutscenes, music and sound effects, autosave.
- Touch controls, Web and Windows export.
