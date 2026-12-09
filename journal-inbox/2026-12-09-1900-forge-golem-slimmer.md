# Forge Golem round 11: 20% slimmer (F1305)

**What the owner said** (with a drawing of red lines across the forearms, fists, waist and legs): slim him down
about 20%, width-wise, at the waist, arms and legs, without changing the shoulders much.

**What we did**
- A new step in the model script squeezes the finished stones sideways after they are carved and painted:
  - the body tapers smoothly from 80% wide at the waist to full width at the chest, so the shoulders stay as they were;
  - each forearm + fist is 80% as wide, round its own middle;
  - each leg (thigh, shin, foot) is 80% as wide and moves 5 cm in under the narrower waist, and its knee and ankle
    hinges move with it, so the walk still bends in the right places.
- SHIMMER_COUNT stayed 0.

**Hurdles**
- The stones are painted before they are joined into moving parts, so the squeeze had to happen after painting but
  before the size change to metres. The leg hinges are already in metres, so their 5 cm shift had to be scaled
  separately.
