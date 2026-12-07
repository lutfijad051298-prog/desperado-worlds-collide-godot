# Edgar get-up: frame-by-frame plan (for Master review, before production)

Status: plan only. No art produced, no code changed.
Scope: DESPERADO 2D only. No gameplay timing, damage or hitbox change; round logic and corner reset untouched.

## What runs today (measured in main.gd, `_round_break_step`)

The round-break get-up is 0.95 s in four beats, with no get-up art at all:

| beat | time | what is drawn |
|---|---|---|
| 1 | 0.00-0.30 s | the ko drawing, rotated up around the feet from -0.62 rad to 0 |
| 2 | 0.30-0.55 s | the crouch drawing, plus a dust puff and a grab sound |
| 3 | 0.55-0.80 s | the hit drawing |
| 4 | 0.80-0.95 s | the idle stance |

That is the stitched rise: three unrelated drawings swapped under a rotation. It reads as a rise only because the rotation is continuous; the drawings themselves do not belong to one motion.

## What replaces it

12 key poses at 24 fps, held as shown, total 0.958 s. Same canvas and scale as the knockdown set: 600x400, ground row 360, ko pixel scale, pivot and scale unchanged.

| frame | time (s) | pose | ground contact | notes |
|---|---|---|---|---|
| g0 | 0.000 | knock7 (the ko drawing, at rest) | full back, legs | must be pixel-identical to the last knockdown frame |
| g1 | 0.042 | g0 + head lift (new drawing) | full back | first sign of life; head turns toward the opponent |
| g2 | 0.125 | roll to side (new drawing) | hip, shoulder, one elbow | body turns off its back |
| g3 | 0.208 | side plant (new drawing) | hip, elbow, one knee | near hand flat on the floor |
| g4 | 0.292 | push-up low (new drawing) | both hands, both knees | torso off the floor, hips still low |
| g5 | 0.375 | push-up high (new drawing) | hands, one knee, one foot | hips rise, head up |
| g6 | 0.458 | knee up (new drawing) | one knee, one foot, one hand | weight shifts back over the planted foot |
| g7 | 0.542 | rise (new drawing) | both feet, staggered | hands start to come up |
| g8 | 0.625 | rise, hands up (new drawing) | both feet | guard forming |
| g9 | 0.708 | settle (new drawing) | both feet | last in-between before the stance |
| g10 | 0.833 | guard stance, first frame | both feet | exact match to the approved standing pose |
| g11 | 0.958 | guard stance, held | both feet | end frame; engine hands over to idle |

Art needed: 9 new drawings (g1-g9). g0 is the existing ko art and g10-g11 are the existing standing art, so the start and the end are exact by construction rather than by eye.

## Rules the plan is built to

- Start frame is pixel-identical to the last knockdown frame, so the knockdown-to-get-up handover is invisible, the same rule the knockdown set used for its ko handover.
- End frame is the approved standing pose, so the handover to idle is invisible.
- Ground line, pivot and pixel scale stay exactly as approved; every frame is composed on the same 600x400 canvas with the ground row at 360.
- The dust puff stays a separate effect, not part of the drawing, as it is now.
- Total time stays 0.95 s. Round logic, corner reset and gameplay timing are not touched.

## One decision for the Master

Which pose is the end of the get-up: the idle fighting stance (what the round starts from and what the player controls from) or the block guard pose. I plan to end on the idle stance, because the player is not holding back at that moment and ending on the block pose would pop when the round starts. If you want the guard pose, say so and I will retarget g10-g11.

## Evidence that follows production

1. Contact sheet: every get-up pose in order, with frame number, foot position, ground line, and the start and end of the motion marked.
2. Short Godot capture from just after the knockdown through KO, get-up, corner reset, ROUND 2 and the return of player control, taken from the real match.
