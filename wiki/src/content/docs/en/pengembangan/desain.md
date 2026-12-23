---
title: Game Design
description: A summary of the Si Ngacir Game Design Document. Concept, unique selling point, core loop, package system, ratings, and level design.
---

This page summarizes the Si Ngacir **Game Design Document (GDD)** written by Varmintz KW Studio (27 September 2026, revised 21 November 2026).

## Overview

| | |
| --- | --- |
| **Name** | Si Ngacir — *"Trobos Ajalah"* |
| **Genre** | 2D Arcade / Casual |
| **Elements** | Delivery, road crossing, obstacle avoidance, package management, time challenge, customer rating, level progression |
| **Players** | Single player |
| **Platforms** | Web, Windows, Android |
| **Target audience** | Casual players who enjoy simple, easy-to-grasp games with challenges based on reflexes and decision-making |
| **Inspiration** | *Varmintz Deluxe* (GameHouse), 2000s-era road-crossing and obstacle-avoidance games, combined with a courier game concept |

## What makes it unique

> Si Ngacir turns the lives system into **package condition**. Players aren't just trying to reach the destination; they have to make sure the item they carry stays in good shape. Each level brings a different kind of package, and that package's traits change how the player plays.

The capybara is the *visual hook*; **the package as the main resource** is the core of the gameplay.

## Core gameplay loop

```text
Pick Up Package → Cross → Avoid Vehicles/Hazards
     → Protect Package Condition → Reach Destination → Get Rating
```

```text
MAIN MENU → ACCEPT ORDER → PICK UP PACKAGE → DELIVERY
                                                │
                                         Collision? ── no ────┐
                                                │ yes         │
                                         Package damaged      │
                                                │             │
                                      Destroyed? ── no ───────┤
                                                │ yes         │
                                      DELIVERY FAILED         ▼
                                                   DESTINATION REACHED
                                                            │
                                                     CUSTOMER RATING
                                                            │
                                                      PAY / RESULTS
                                                            │
                                                        NEXT DAY
```

## Package & damage system

The package replaces the concept of health. Collisions don't kill the character; their main impact is reducing the package's condition.

| Damage | Package condition | Status |
| --- | --- | --- |
| 0 | Package safe | Good |
| 1 | Minor damage | Minor Damage |
| 2 | Moderate damage | Damaged |
| 3 | Package destroyed | Failed Delivery |

Sources of damage: hitting vehicles, falling into potholes, falling into the river, and other hazards in the level. Final values were tuned through playtesting: the fritters survive 4 damage, the Crystal Orange Statue only 2, and the heavy birthday cake & betta tank slows your steps.

## Rating system

On arrival, players don't just see a *LEVEL COMPLETED* message; they receive a **Customer Rating** based on package condition, delivery time, and number of collisions, complete with a funny customer comment.

| Rating | Condition | Sample comment |
| --- | --- | --- |
| ★★★★★ | Intact and fast | "Chill face, flawless package. Awesome!" |
| ★★★★ | Slightly damaged | "The package is a bit dented, but still fine." |
| ★★★ | Some damage | "Be more careful next time, Masbro." |
| ★★ | Fairly bad | "The package is a bit wrecked, but what's inside still works." |
| ★ | Almost totally ruined | "Is this a package or cargo from a shipwreck?!" |
| 💥 | Destroyed | "Masbro... where's my package?" |

## Level design

Difficulty rises through hazards **and** package traits. The GDD's sample packages were replaced to follow the Story Writer team's Kedai Chill script; each level keeps its role.

| Level | GDD focus | GDD sample package | Package in the game |
| --- | --- | --- | --- |
| 1 | Introduction: move, cross, collide, deliver | Pillow | Hot Fritters |
| 2 | Heavy Delivery: slower steps | Water gallon | Birthday Cake & Betta Tank |
| 3 | Fragile Delivery: easily damaged | Eggs | Ice Cream (tightest ETA) |
| 4 | Traffic Challenge: more and faster vehicles | Sensitive goods | VIP Laptop in a storm |
| 5 | Final Delivery: every mechanic combined | Final package | Crystal Orange Statue |

## Monetization & economy (GDD section 12)

A non-intrusive free-to-play model: every paid item is purely cosmetic, with no gacha and no forced ads, and the story can be finished without buying anything.

| GDD item | Status in the game |
| --- | --- |
| Ngacir Reward System: coins and awards for performance | Coins from the road, deliveries, and the Night Shift; achievement reward items |
| Masbro Shop: Free, Standard, Rare items | Available ([Masbro Shop](/en/fitur/toko/)) |
| Cosmetic IAP for Legend items | Can be previewed, not sold yet |
| Coin top-up packs | Not available |
| Optional rewarded ads: Second Chance or double coins | Not available |

## Audio & visuals

- **Visuals:** simple, colorful, easily readable 2D casual arcade. Players must quickly tell apart Masbro, the package, vehicles, hazards, the destination, and damage status.
- **Music:** light and playful, with special themes for sad and tense moments in cutscenes.
- **Sound effects:** footsteps, package pickup, vehicles, collisions, package damage, arrival, rating stars, and rewards. The package-damage and rating sounds are deliberately a bit over the top to boost the humor.

## From GDD to game

Some GDD ideas that have been realized and expanded on:

| Idea in the GDD | In the game |
| --- | --- |
| Capybara customization if scope allows | [Masbro Shop](/en/fitur/toko/) with 24 items across 5 slots (GDD section 12) |
| Side characters besides Masbro | Boss Koko, Nana, Kuro, Pak Buldog, the Landlord, Mr. Mayor, and the street folk |
| Enemies and hazards | Kuro and his banana peels, Pak Buldog, street cats, rain, potholes, rivers |
| Retry / Return to Menu options | Plus **Continue from Checkpoint** |
