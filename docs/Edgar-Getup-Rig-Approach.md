# Edgar get-up: how the nine poses will be built (approach note)

Master review 37 approved part-composition and rejected whole-drawing rotation. This note records
the method the nine poses are built with, so the build is not re-litigated frame by frame.

## Rejected (tried, measured, dropped)

Rotating the existing ko, crouch, hit and idle drawings about the planted foot. The lying body
pivots around its feet instead of rolling off its back, and a crouch drawing turned toward
horizontal reads as a small body on the floor, not a push-up. Numbers from the calibration pass:
the crouch renders 150 px tall at 960x540 against the idle's 242, so a rotated crouch also changes
the apparent body size between frames, which the Master's rules forbid.

## Adopted: a joint rig over Edgar's own parts

1. Split the approved drawings into parts at the calibrated scale (0.71 on the 600x400 canvas):
   head and face, chest and torso, upper arms, forearms and gloves, pelvis and shorts, thighs,
   shins, feet.
2. Define a skeleton on those parts with joints at neck, shoulders, elbows, wrists, spine, pelvis,
   hips, knees and ankles. Each part is bound to one bone, so a pose is a set of joint angles,
   never a rotated whole drawing.
3. Author the nine poses as joint angles, keeping joint continuity and anatomy: the head keeps one
   size in every frame, no squash or stretch, no recolouring.
4. Render each pose to the 600x400 canvas with the planted contact point on the ground row at 359.
   Contact points per stage: back and shoulders (g0-g1), hip and elbow (g2-g3), hands and knees
   (g4-g5), hand, knee and foot (g6), both feet (g7-g11).
5. Timing stays on the 24 fps grid at the approved slots, total 0.958 s.

## Verification before it goes to review

- g0 stays pixel-identical to the last knockdown frame.
- g10 and g11 stay identical to each other and land on the idle stance without a sideways jump.
- Head height and width measured per frame: must not change.
- Nothing below the ground row in any frame; every frame's lowest solid pixel measured.
- Contact sheet with frame numbers, ground line, contact points, start and end marked.
- In-game capture with the game's own audio: knockdown, roll, push-up, get-up, idle, corner reset,
  ROUND 2, player control.

## Master review 37: what is approved and what is forbidden

Approved: calibration 0.71, the composed-pose method (his own head, chest and torso, arms, legs,
clothes and details, each part moving with the new pose and joints and anatomy kept continuous),
pixel-identical start, idle endpoint, and the ground-contact approach with these clarifications.

Forbidden, and the rig is built so none of it can happen:
- rotating a whole character drawing to fake the fall
- rotating the crouch drawing so it becomes a lying character
- squashing or stretching the body
- changing the head size between frames
- recolouring the character with different filters

Timing: each key pose keeps its slot on the 24 fps grid, including the intervals between poses,
total about 0.95 s. The metadata and the reader must preserve each slot's time.

The in-game capture must keep the game's own audio.

## Master review 38: production method B, pilot first

The seam problem was put to the Master: parts cut from flat single drawings leave holes where an
arm used to cover the chest, and the joints show a cut line. Three routes were offered: composite
and accept seams (A), author the covered areas for each pose (B), or improve the existing rise
without new art (C).

Decision: method B, approved. The covered areas are authored for each pose so the chest, shoulder
and hip are painted for the new angle, instead of leaving seams or falling back to whole-drawing
rotation.

Pilot: g1, g2 and g3 only, reviewed before the remaining six are produced. No gameplay integration
is authorized until the pilot passes.

Standing rule from the Master for this work: quality before speed, and Edgar must read as Edgar in
every pose, with real weight transfer and believable anatomy.
