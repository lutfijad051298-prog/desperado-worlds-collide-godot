# DESPERADO: WORLDS COLLIDE, Technical Generation Specification (v2, approved by the Master, Review 3)
Status: v2 approved by the Master (Review 3). Authoritative values: canvas margin 8 px; game_scale 0.405 per fighter (fighter.json); Yassin idle 14 frames at 12 FPS (the 8-frame idle was a technical test only). Any other value (48 px margin, 0.44 scale) is superseded.

## 1. Canvas and alignment (already approved, phonemsg-01M8Y2FVMY01XAES7MPJ3F93V0)
- Frame: 1024 x 768 px, transparent PNG (RGBA), no background, no shadow baked in, no ground plane.
- Ground line: y = 704. Default pivot (512, 704). Pivot can be set per fighter, and per clip only when needed.
- Figure height: standing head top to boot soles about 600 px (about 78% of frame height), then game_scale in fighter.json decides the in-game size. Attacks may extend past 600 px in height or width, but must stay inside the canvas with at least 8 px margin.
- Never stretch or squash a character to fit. Differences in height and build between fighters are kept, scale is per fighter.
- Facing: all art faces RIGHT. The engine mirrors it.

## 2. Frame rate and format
- 12 fps for normal animations. 24 fps for super and KO. Loops: idle, walk, crouch idle, block hold. Non-loops: everything else.
- One sprite sheet per animation, 4 columns, row-major, frame i at column i%4, row i/4. Sheet size = 4096 x (rows x 768).
- One fighter.json per fighter, one metadata.json per animation (schema in Fighter-Pipeline-Plan.md). Reader and validator already exist (anim_reader.gd, validate_sheet.py).

## 3. Animation list and frame budget (REVISED, arithmetic checked by script)
Corrections after the Master review: the earlier core total was wrong (it summed to 286, not 271), so the first total was off. Guard is now one value: 6 + 6 (Bible guard range 5-8; the old 4 was below the range). Idle 14 and super 32 stay within the Bible ranges. Super is a count placeholder only: no Super frames will be made until the moveset/Super is approved. fps: 12 for all, 24 for super and KO. Attack frame counts never change damage, hitboxes or timing; the engine maps existing move timing onto the clip.

| Group | Animation | Frames |
|---|---|---|
| Movement | idle (loop) | 14 |
|  | walk_forward | 8 |
|  | walk_backward | 8 |
|  | dash_forward | 6 |
|  | dash_backward | 6 |
|  | crouch_down | 3 |
|  | crouch_idle (loop) | 6 |
|  | jump_start | 3 |
|  | jump_up | 6 |
|  | jump_forward | 8 |
|  | jump_fall | 4 |
|  | land | 3 |
| | subtotal Movement | 75 |
| Defence and reactions | guard_stand | 6 |
|  | guard_crouch | 6 |
|  | hit_light | 4 |
|  | hit_heavy | 6 |
|  | hit_crouch | 4 |
|  | thrown | 6 |
|  | knockdown | 8 |
|  | getup | 8 |
| | subtotal Defence and reactions | 48 |
| Attacks | light (punch) | 7 |
|  | crouch_light | 7 |
|  | heavy (kick) | 10 |
|  | special (Street Rush, existing) | 14 |
|  | super (placeholder count only, NOT approved) | 32 |
|  | throw | 12 |
|  | grab | 10 |
|  | grabbed | 7 |
| | subtotal Attacks | 99 |
| Match | ko (24 fps) | 24 |
|  | defeat | 12 |
|  | win | 16 |
|  | intro | 16 |
| | subtotal Match | 68 |
| Reserve | light_chain_2 | 6 |
|  | light_chain_3 | 7 |
|  | hit_air | 6 |
|  | turn | 4 |
|  | special_whiff_recovery | 4 |
|  | grab_miss | 6 |
| | subtotal reserve | 33 |
| **TOTAL** | core 290 + reserve 33 | **323** |

The 330 figure was his rough estimate; this list totals 323. Reversal is not counted (deferred until grapple system is stable and approved). Finisher: none for Yassin.

## 4. Yassin identity lock (from the existing art)
Muscular athletic build; short faded dark hair; full trimmed beard; olive-tan skin; white ribbed tank top; olive cargo pants with thigh pockets; black belt; black lace-up combat boots; white hand wraps. Style: hand-painted Hybrid Realism, dark clean outline, key light from upper left. Keep the same colours, proportions and outline weight across every frame.

## 5. Generation workflow (image agent, free tier)
1. Phase A: one approved full-body reference (side view, neutral stance), plus optional front, back, 3/4 views. His approval first.
2. Each request includes: the approved reference, the exact animation and pose per frame, the frame range, canvas 1024x768, figure scale (600 px) and ground line y=704, transparent or flat key background, style, consistency rules ("do not change face, outfit, proportions, outline or lighting").
3. Small batches (4 frames), because of free-tier limits. Track generated and missing frames in a per-fighter tracking sheet. Do not regenerate approved frames.
4. Reference reuse: every batch carries the same approved reference.
5. Defects (identity drift, anatomy errors, extra limbs, lighting shifts, size jumps) are reported and the frames are rejected, never silently accepted.

## 6. Quality gates (automatic, then human)
Automatic (validate_sheet.py): sheet size matches; no empty frames; no clipping at the canvas edge; feet on y=704 (plus/minus 6 px) for ground animations; height change between neighbouring frames under 24 px; transparent background.
Human: identity match, anatomy, outfit and equipment match, smooth motion and loop closure, in-game comparison against the old Yassin (scale, ground contact, readability).

## 7. Background rule (approved by the Master, Report 2)
Final export: transparent RGBA PNG, mandatory. Transparent generation preferred. If unavailable, flat #00FF00 as an intermediate key background, removed programmatically; inspect edges for green contamination and verify real transparency. No baked shadows, scenery or ground planes.

## 8. Godot validation per animation
Load with the reader; play in a real match via newanim=yassin; check FPS, loop, pivot and ground contact, scale against the old art, transparency, and the fallback when the clip is missing. Evidence: a gameplay clip and screenshots, as for the idle test.

## 9. Preservation and rights
- Old animation system stays as the fallback; no existing asset is overwritten; backups via git. HTML5 untouched. No gameplay, hitbox, damage, timing or balance change.
- Real-person fighters: kept as they are, archived untouched. Redesign plans only after his approval. The count of 14 is NOT approved (my count of clear real-person names is 13).
- No recognizable likeness, protected branding or copied signature material in new commercial assets.

## 10. Status of decisions
Approved by the Master (Report 2): Phase A reference requirements (approval covers the requirements, not final art), 4-frame batches (same approved reference, every pose specified, accepted/rejected tracking, no regeneration of accepted frames without a reason), background rule. Revised in this version: frame budget. BLOCKED / open: Yassin moveset and unique Super (see section 12). Production gate stays closed.

### Original list of decisions (for history)
1. Approve or edit the frame budget in section 3, including the idle frame count (12 to 16; I propose 14).
2. Approve the Phase A reference requirements (side view, 600 px figure, soles on y=704).
3. Approve the 4-frame batch size and the transparent-or-green-key rule.
4. Confirm the "14 fighters" count and which fighters are affected.
After approval: Phase A reference, then Phase B idle (in batches), Phase C validation, Phase D review gate.

## 11. Reconciliation with the Master Project Bible (sections 2, 9, 12)
- Bible targets (Idle 12-16, Walk 8-12, basic attacks 6-14, jump 8-12, guard 5-8, grapple/throw 12-22, super 20-35, finisher 30-60+) are "initial targets, not mandatory identical counts". Section 3 is adjusted to them: guard 6, super 32. Jump parts sum to 24 across 5 clips (start/up/forward/fall/land), within the intent. Finisher: only the existing Austin Stunner exists, so no finisher frames for Yassin.
- Bible section 2 also asks for bounding boxes and safe margins: added as 8 px canvas margin (section 1) and a per-fighter bounding-box check in validate_sheet.py. Not part of the art: a stored per-animation hurt/hit-box reference is NOT part of art and stays in the existing gameplay data.
- Bible says animation image count stays separate from startup/active/recovery frames: matches the reader design.
- Missing from my first draft and now added: reversal (deferred), defeat.
- Final frame counts and sprite dimensions are no longer open: they are fixed by this v2 (canvas 1024 x 768, 8 px margin, game_scale 0.405, per-move counts in section 3, Yassin idle 14 frames at 12 FPS). Production gate stays explicit: no final art for a fighter or a move is generated or integrated without a written approval of that reference or batch.
- Edgar is second in the queue (Bible section 3); Gabriel, Akari, Adam follow. Yassin's exact moveset and unique Super are open items: Sphinx Fury is the current super.

## 12. Yassin current moveset (evidence from the game, nothing renamed or changed) and Sphinx Fury for explicit review
Source: gdata.json and main.gd in the Godot project; HTML5 untouched. Current state values (seconds, damage before scaling):
| Move | Game state | Startup / active / recovery | Damage | Notes |
|---|---|---|---|---|
| Light punch | punch | 0.07 / 0.07 / 0.12 | 34 | chains to heavy |
| Crouch light | low | 0.09 / 0.07 / 0.14 | 30 | low hit; art yassin_lowkick (6 frames) |
| Heavy kick | kick | 0.20 / 0.09 / 0.26 | 95 | knocks down; art kick_0..5 |
| Special "Street Rush" | spec | 0.10 / 0.25 / 0.30 | 95 (dash, reach 105) | dash-type; art yassin_upper (6 frames) |
| Super "Sphinx Fury" | sup | 0.30 / 0.05 / 0.34 | 190 | projectile super, meter cost, cut-in banner; art yassin_sphinx (8 frames) |
| Throw | grab | 0.05 / 0.05 / 0.4 | 120 (range 100) | art yassin_grab (4 used) + yassin_throw (6) |
Stats: HP 1100, speed 215, jump 760, damage multiplier 1.2.
Sphinx Fury today (for his review): an 8-frame pose set (gather, glowing fists, punch with blur, recovery, guard, hands raised overhead, ground slam with a green-yellow sphinx spirit, and return to guard), a dedicated cut-in banner image (ui/yassin_cutin_sphinx.png), and a projectile. Files: yassin_sphinx_fury_frames.png (the 8 frames) and yassin_super_current.mp4 (in-game). The name comes from gdata.json and from his earlier approval record (D1 to D4 decisions recorded as "his super is Sphinx Fury"), but the Bible lists the exact moveset and unique Super as OPEN. So it is NOT declared final. Needed from him or the Master: (1) keep Sphinx Fury as the production super concept: yes or no, (2) keep the current moveset list as the reference for production, (3) whether changes to the look (e.g. the slam and the spirit) are wanted. No Super frames will be produced before an explicit approval.
Note on art vs timing: the current sprites use 6 poses for several moves; the new clips can have more frames without changing any timing.
