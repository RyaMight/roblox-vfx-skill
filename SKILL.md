---
name: roblox-vfx
description: >-
  Builds detailed, clean, 3D multi-layered anime- and RNG-style Roblox VFX in
  Roblox Studio via MCP (depth-stacked ParticleEmitters, 3D curved Beam hoops
  & helix ribbons, animated Mesh/ForceField shells, Trails, rig-limb anchors,
  PointLight, Highlight, BillboardGui, and client-side Luau emission) — not
  flat 2D sticker images. Enforces strict texture-role matching, 1-hero focal
  budgets, 5.5-stud character scale grids, multi-beat choreography, automated
  validation, and multi-angle visual QA. Grounded in 4,368 ParticleEmitters,
  1,035 Beams, 41 Trails, 423 MeshPart anchors, and 34+267 setups from 200 VFX
  PACK HIGH QUALITY.rbxl. Use when creating, detailing, fixing flat/messy VFX,
  tuning, emitting, or debugging Roblox VFX, auras, impacts, Black Flash hits,
  slashes, lightning, beams, halos, or particle bursts ("buat vfx roblox",
  "vfx berlayer", "vfx 3d", "bukan hanya gambar", "vfx berantakan", "aura roblox").
---

# Roblox VFX Skill (Detailed & Clean Edition)

Build **crisp, richly layered, visually uncluttered** VFX in **Roblox Studio** — never blurry blobs, wrong-role textures, opaque square slabs, or chaotic prop soup.

> **Bundled Files**
> - Role-verified texture table, exact pack curves, 34-rig index & Black Flash recipe: [vfx-pack-analysis.md](./references/vfx-pack-analysis.md)
> - Fail-fast emitter builder, 3D hoop/helix/shell helpers, transparency presets, burst runner & `validate()` linter: [vfx_emit_runner.luau](./scripts/vfx_emit_runner.luau)
> - Before writing surrounding gameplay/audio code, call `get_best_practices` in Roblox Studio MCP (use `AudioPlayer` + `AudioEmitter`/`AudioDeviceOutput` + `Wire` instead of legacy `Sound`, and run VFX emission on clients).

---

## Non-Negotiable Anti-Mess Laws

Violating any of these is the #1 cause of messy, low-detail Roblox VFX:

1. **Focal Budget — 1 Hero Silhouette Only.**
   Every VFX effect gets **one** dominant focal shape + supporting layers. **Never** pile wings + rune halo + 3 hoops + sun shafts + orbiting orbs + polygon wedges onto the same character:
   - **1 Hero Silhouette** (e.g., ground mandala + aura flames *OR* behind-head arcane halo + rays *OR* feathered wings — pick **one**!)
   - **1 Ground Anchor** (`VelocityPerpendicular` seal/ring at `groundY + 0.05`)
   - **1 Dark Contrast Backing** (`LE = 0`, deep shadow hue, lower `ZOffset`)
   - **1 Micro-Detail Layer** (crisp `0.15–0.45` stud sparks or `Grid2x2` twinkling stars)
   - **Optional:** 1 subtle `Highlight` (`OutlineTransparency ≈ 0.4–0.65`, `FillTransparency ≥ 0.90`) + 1 short-range `PointLight`

2. **Strict Texture-Role & Flipbook Contract (Zero Guessing).**
   - **NEVER** guess what an `rbxassetid://` depicts from a raw list. Only use IDs from the **Verified Role-Bound Texture Table** in [vfx-pack-analysis.md](./references/vfx-pack-analysis.md) — or verify an unknown texture on a single isolated test emitter first.
   - **NEVER** put a ring/wind texture (`16034321024`, `16034329589`) on rising sparks or motes. Use dedicated spark/spec IDs (`16034686211`, `15639959039`, `14565296397`, `13251527241`).
   - **NEVER** set `FlipbookLayout = Grid4x4`/`Grid8x8` on a single-frame texture (slices 1/16th corner garbage!), and **NEVER** leave `FlipbookLayout = None` on a flipbook sprite sheet (renders an ugly tiled grid!).
   - **NEVER** use `rbxasset://textures/particles/sparkles_main.dds` in final hero VFX.
   - **NEVER** render a black-on-white / opaque-alpha texture at `LightEmission = 0` (produces a giant solid white slab on the floor).
   - **NEVER** replace detailed particle/beam textures with crude static floating `WedgePart` / `SmoothPlastic` / `Glass` polygon cutouts.

3. **Fail Fast — Never Swallow Missing Properties.**
   Always create emitters through `VFXRunner.makeEmitter()` (or `assert()` every `Texture` and `NumberSequence`). Never write `if props.trans then e.Transparency = props.trans end`: if a preset name is misspelled (`nil`), Roblox silently keeps `Transparency = 0` (solid opaque blob across the screen!).

4. **Color Triad Discipline (60 / 30 / 10).**
   `99.2%` (`4,335/4,368`) of pack emitters use **one solid color per emitter**. Build richness with a disciplined 3-value palette:
   - **60% Mid Primary Hue** (`LightEmission = 1`, `Brightness = 1.2–2.2`)
   - **30% White-Hot Core / Accent** (`LightEmission = 1`, `Brightness = 3.0–8.0` to cross `Bloom.Threshold = 2`)
   - **10% Dark Ink / Shadow Backing** (`LightEmission = 0`, deep desaturated tone of primary hue or `#050508`, lowest `ZOffset`)
   Do **not** mix 3 unrelated saturated hues on one effect unless the brief explicitly asks for dual-element VFX.

---

## 3D Multi-Layer Depth Architecture (Not Flat 2D Images)

Stacking 5 `FacingCamera` particles on one `Attachment` still looks like a **flat sticker/GIF** when you orbit the camera. **Real layered VFX ≠ messy clutter:** build **physical 3D depth layers** that ALL serve the **1 Hero Silhouette** and **1 Color Triad**:

| Depth Plane | Real 3D Placement | Primitive Used | Why It Feels 3D (Parallax) |
| :--- | :--- | :--- | :--- |
| **L1 — Ground Strata** | Stepped horizontal heights: `groundY + 0.04`, `+0.09`, `+0.15` | `VelocityPerpendicular` emitters (`LE=0` base, `LE=1` inner) + **flat 3D `Beam` hoop** (`FaceCamera = false`) | Separate Y planes + perspective hoop stay flat on the floor as you orbit |
| **L2 — Volumetric Shell / Helix** | Perimeter radius `R = 2.0–4.2` around torso/impact | `VFXRunner.makeHelixBeams()` (`3–6` curved vertical/spiraling `Beam` ribbons) OR `Shape = Cylinder` / `Sphere` (`ShapeStyle = Surface`) emitter | Particles/ribbons pass **both in front of and behind** the character! |
| **L3 — Body-Part Wrap** | Dedicated attachments on **actual rig limbs** (`Torso`/`UpperTorso`, `Left/Right Arm`, `Left/Right Leg`, `Head`) | Small tight emitters (`Size = 1.0–2.4`, `LockedToPart = true`) + optional subtle `Highlight` (`OutlineTransparency = 0.4–0.65`) | Energy hugs 3D silhouette & follows arm/leg motion instead of floating as one ball |
| **L4 — Tilted 3D Energy Rings / Motion** | Offset/tilted planes (`CFrame.Angles(±20°, yaw, ±15°)`) | `VFXRunner.makeCurvedHoop()` (paired opposite `Beam` semicircles) + `1–2` orbiting `Attachment` nodes emitting `Trail`s | True perspective rings & curving ribbons break any flat-card look |
| **L5 — Animated 3D Mesh Shell** *(optional, bursts/climax)* | Centered at impact/core, expanding fast then fading out | `VFXRunner.spawnExpandingShell()` (`Ball`/`Cylinder` `MeshPart`/`SpecialMesh`, `Material = ForceField` or low-opacity `Neon`, `Exponential Out` scale, `Transparency → 1`, auto-`Debris`) | Real 3D silhouette distortion/expansion — **never** static hovering `SmoothPlastic` cutouts! |
| **L6 — World-Space Parallax & Bounce** | `LockedToPart = false` (`Drag = 3–12`, `Acceleration`) | `VelocityParallel` crisp sparks (`0.15–0.45` studs), `Grid2x2` micro-stars, parabolic `Rocks`/`Debris`, pulsing `PointLight` | Particles lag behind movement and cast real colored light onto nearby 3D geometry |

> **Golden Rule:** At least **3 distinct physical depth mechanisms** (e.g., stepped Ground Plane + Volumetric Helix/Limb Wrap + 3D Curved Beam or Expanding Shell + World-Space Sparks) must appear on every hero aura or impact. Never deliver a VFX made solely of 1 `BillboardGui` or `FacingCamera` cards piled on one point.

---

## Exact Scale & `ZOffset` Grid (Relative to a 5.5-Stud Avatar)

Assign **dedicated named `Attachment`s** — never dump every emitter onto one center point:

| Attachment | Position Offset | Layer Role | Size (studs) | `ZOffset` | `Rate` Cap (Ambient) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `FloorAtt` | `(0, groundY + 0.05, 0)` | Dark contrast seal (`LE = 0`) | `8–13` | `-2.2` to `-1.2` | `1–4` |
| `FloorAtt` | `(0, groundY + 0.06, 0)` | Primary swirl / ring (`LE = 1`) | `7–12` | `0.2` to `1.3` | `2–4` |
| `BackAtt` | `(0, 1.0, +1.2)` (behind torso) | Smoke / silhouette backing (`LE = 0`) | `4.5–6.5` | `-3.0` to `-1.8` | `3–6` |
| `CoreAtt` | `(0, 0.2, 0)` | Flipbook flames / energy wisps | `2.8–5.0` | `-0.8` to `0.5` | `4–8` |
| `HaloAtt` | `(0, 2.3, +1.4)` (behind head) | Single rune circle + small flare | `3.5–5.5` | `1.0` to `2.0` | `BillboardGui` / `1–2` |
| `SparksAtt` | `(0, 0.0, 0)` | Crisp specs / embers (`VelocityParallel`) | `0.15–0.45` | `2.8` to `3.6` | `8–18` |
| `StarsAtt` | `(0, 0.4, 0)` | `Grid2x2` twinkling micro-stars | `0.35–0.85` | `3.0` to `3.8` | `6–12` |
| `BurstAtt` | Hit/root center | OneShot impact flash (`Rate = 0`) | `4–14` | `2.0` to `4.0` | `EmitCount` only |

> **Spacing Rule:** Every overlapping camera-facing layer must differ in `ZOffset` by **at least `0.4`**. Tied `ZOffset = 0` causes flickering and messy depth sorting.
> **Ground Axis Rule:** For `VelocityPerpendicular` rings, set `Speed = NumberRange.new(0.12, 0.18)` and `EmissionDirection = Enum.NormalId.Top` (with the parent `Attachment` upright) so rings stay flat on XZ instead of tilting unpredictably.

---

## Core Authoring Workflow (6 Steps)

### Step 1 — Set Up Clean Dual-Lighting Look-Dev
1. Author VFX first under **dim/night lighting** (`ClockTime = 1`, dark grey gridded baseplate, single `BloomEffect` with `Threshold = 2, Intensity = 1, Size = 24`) so glow, alpha falloff, and negative/zero `LightEmission` read accurately.
2. Delete any duplicate `Sky`, `Atmosphere`, `BloomEffect`, or `SunRaysEffect` inside `Lighting`.
3. Once clean at night, **re-test under daylight** (`ClockTime = 14.5`) to verify the `LE = 0` dark contrast backing still holds the silhouette sharply without turning into white mush.
4. Every carrier `BasePart` / anchor `MeshPart`: `Anchored = true` (or welded), `CanCollide = false`, `CanQuery = false`, `CanTouch = false`, `CastShadow = false`, `Transparency = 1`.

### Step 2 — Choose One Archetype Blueprint

| Archetype | Focused Layer Stack (4–7 layers total) | Key Details |
| :--- | :--- | :--- |
| **A. Ground Aura (like `VFX 6`)** | Dark floor seal (`LE=0`) + gold/elemental floor swirl (`LE=1`) + subtle wind ring (`SubtleWind`) + rising `FacingCameraWorldUp` flames + tiny sparks (`VelocityParallel`, `0.2–0.4` studs) + 1 soft `PointLight` | `LockedToPart = true` on body/floor; `false` on rising sparks; NO extra halo/wings/orbs |
| **B. Arcane Halo Rig (like `VFX 34`)** | `HaloAtt`: 1 crisp rune `BillboardGui` (`{4,0}`–`{6,0}`, `LI = 0.15`) + 1 subtle flare (`{4,0}`) + 1 vertical 3D curved `Beam` hoop behind head + subtle ground ring + sparse `Grid2x2` stars | Clean empty space around torso so avatar silhouette stays razor sharp |
| **C. Impact / Black Flash (like `BLACKFLASH_SMASH`)** | Multi-beat `Rate = 0` burst on `BurstAtt`: **`t=0.00`** white-hot flash (`EC=1`) + `Wind` ring (`SubtleWind`, `EC=5`) + `Rocks` (`Grid2x2`, `EC=20`) + `Specs` (`EC=20`) → **`t=0.09`** `Shockwave4x4` (`EC=4–8`, `LE=-10` or `0`) + `Lightning4x4` (`EC=1–2`) + dark `splat1` (`EC=1`, `RGB(0,0,0)`) → `PointLight` fade (`0.35s`) | Note: `LE < 0` (`-1` to `-10`) is an **undocumented shader quirk** seen in `10.3%` of pack emitters — test on PC & mobile graphics levels before shipping |
| **D. Weapon Slash / Trail** | Blade base/tip `Attachment`s + 1 `Trail` (`FaceCamera = true`, `TextureMode = Stretch`, `Lifetime = 0.35–0.55`, `WidthScale` `0.5 → 1.0 → 0.0`, `LE = 1`) + 1 thin dark backing `Trail` (`LE = 0`) + hit burst (Archetype C) on impact | Do **not** leave giant static crescent `MeshPart`s hovering in mid-air |

### Step 3 — Build with Exact Curves, `Beam` Math & `VFXRunner`
- Always set `LightInfluence = 0` on glowing emitters/beams (`1` only on natural dust/rocks/smoke).
- Use `FlipbookMode = OneShot` for lightning, shockwaves, impacts, and splats — Roblox divides `Lifetime` evenly across all frames (`0.15–0.40s` for snappy lightning, `0.45–0.75s` for shockwaves/smoke) and ignores `FlipbookFramerate`.
- Use `FlipbookMode = Loop` + explicit `FlipbookFramerate` (`10–24`) only for repeating textures (e.g., `16669702010` twinkling stars).
- **Exact 3D Curved `Beam` Hoop Math:**
  Attach `a0` at `(+R, 0, 0)` and `a1` at `(-R, 0, 0)` on one carrier `Part`, **set both `a0.Axis = (0,0,1)` and `a1.Axis = (0,0,1)`** (`SecondaryAxis = (0,1,0)`), use `FaceCamera = false`, `Segments = 48–64`, `TextureMode = Stretch`, `CurveSize0 = +(4/3)*R`, `CurveSize1 = -(4/3)*R` for half 1, and flip signs for half 2. Rotate the **carrier** `Part`, never just one attachment.
- **Avoid double-layer `FaceCamera = true` beam wings sharing `a0`/`a1`:** when the camera orbits, `ZOffset`-separated `FaceCamera` ribbons slide apart awkwardly. Keep curved beams single-layer per attachment pair or set `FaceCamera = false` with explicit orientation.
- **Valid `VFXRunner.Transparency` Keys:** `Pulse`, `SnapFade`, `SubtleWind`, `SoftMist`, `FlipbookHold`, `BeamSoftEdges`, `DarkBacking`.
- **Example Clean Layer Setup (copy & adapt palette):**
  ```luau
  local VFXRunner = require(game.ReplicatedStorage.VFXRunner)

  -- Dark floor contrast backing (LE = 0, negative ZOffset)
  VFXRunner.makeEmitter(floorAtt, {
      name = "Floor_DarkContrast",
      tex = "rbxassetid://14789777643", -- verified Grid4x4 shockwave
      color = Color3.fromHex("#211208"),
      le = 0, li = 0, br = 1.0, z = -2.0,
      orient = Enum.ParticleOrientation.VelocityPerpendicular,
      flip = Enum.ParticleFlipbookLayout.Grid4x4,
      flipMode = Enum.ParticleFlipbookMode.OneShot,
      speed = NumberRange.new(0.12, 0.14),
      life = NumberRange.new(0.85, 1.1),
      rate = 2,
      size = VFXRunner.easeOutSize(12.5),
      trans = VFXRunner.Transparency.DarkBacking,
  })

  -- Crisp sparks (NEVER use a WindRing texture here!)
  VFXRunner.makeEmitter(sparksAtt, {
      name = "Sparks_Gold",
      tex = "rbxassetid://16034686211", -- verified VelocityParallel Specs
      color = Color3.fromHex("#ffe896"),
      le = 1, li = 0, br = 4.0, z = 3.2,
      orient = Enum.ParticleOrientation.VelocityParallel,
      locked = false,
      speed = NumberRange.new(8, 22),
      spread = Vector2.new(60, 60),
      accel = Vector3.new(0, 8, 0),
      drag = 4,
      squash = NumberSequence.new(1.5),
      life = NumberRange.new(0.45, 0.75),
      rate = 12,
      size = NumberSequence.new({
          NumberSequenceKeypoint.new(0, 0.28),
          NumberSequenceKeypoint.new(1, 0),
      }),
      trans = VFXRunner.Transparency.FlipbookHold,
  })

  -- True 3D volumetric layers (parallax from every camera angle!)
  local hoop = VFXRunner.makeCurvedHoop(model, 4.4, 0.35, "rbxassetid://12788868051", "#ffca52", {
      brightness = 2.0,
      texSpeed = 0.8,
      segments = 48,
      zOffset = 0.3,
  })
  hoop.CFrame = baseCF * CFrame.new(0, 0.14, 0)

  local helix = VFXRunner.makeHelixBeams(model, {
      count = 4,
      radius = 2.6,
      height = 5.6,
      twistRad = math.pi * 0.65,
      width0 = 0.65,
      width1 = 0.08,
      tex = "rbxassetid://10816141940", -- VFX 34 tapered ray
      color = "#ffcf66",
      brightness = 1.9,
      texSpeed = 1.2,
  })
  helix.CFrame = baseCF

  -- Impact-only animated 3D shockwave shell (never static floating wedges!)
  VFXRunner.spawnExpandingShell(model, baseCF, {
      shape = Enum.PartType.Ball,
      startSize = Vector3.new(1, 1, 1),
      endSize = Vector3.new(16, 16, 16),
      color = "#ffbe47",
      material = Enum.Material.ForceField,
      duration = 0.42,
      startTrans = 0.25,
  })
  ```

### Step 4 — Wire Client-Side Emission & SFX
- For burst VFX: set `Enabled = false`, `Rate = 0`, attach `EmitCount`, `EmitDelay`, and optional `EmitDuration`, then call `VFXRunner.spawnOnce(...)` on the **client**.
- Never trigger high-count `:Emit()` or per-frame `RunService` beam/part tweens on the server.
- Pair SFX via Roblox's modern **Audio API** (`AudioPlayer` with `.Asset` → `Wire` → `AudioEmitter` in 3D, `SoundService.DefaultListenerLocation = Camera` or `Character`).

### Step 5 — Automated Validation + Console Check
Before taking screenshots, run BOTH:
1. `VFXRunner.validate(vfxContainer)` in `execute_luau` — fix every returned error/warning (`sparkles_main.dds`, tied `ZOffset = 0`, missing `Transparency`, `LightInfluence = 1` with `LE > 0.5`, excessive `Rate`, physical carrier flags).
2. `get_console_output` — confirm **zero** script errors, **zero** `nil` property assignments, and **zero** texture `403` / asset-load failures.

### Step 6 — Multi-Angle Visual QA Gate (Reject & Fix!)
Capture **at least 3 views** via `screen_capture` (for bursts, trigger during playtest and capture at **`t ≈ 0.05s`**, **`0.25s`**, **`0.70s`**):
1. **Front 3/4** (`~14–22` studs out) — overall focal silhouette & avatar readability.
2. **Side / Rear Orbit 3/4** — **mandatory 3D depth check:** confirm curved hoops, helix ribbons, rig-limb wraps, and expanding shells show true **front/back occlusion and parallax** (does NOT collapse into a flat 2D sticker!).
3. **Low ground-seam close-up** — verify stepped floor planes sit flat at `groundY + 0.04..0.15` (no clipping, no floating).

Inspect every image with `read_file` and **REJECT & FIX IMMEDIATELY** if you see any of these 7 defects:
- [ ] **Flat 2D sticker look** (everything stuck on 1 `FacingCamera` center point with no hoops/helix/limb-wrap/shell parallax across orbit angles).
- [ ] **Opaque square slab or hard rectangular corners** (wrong alpha texture, `LE = 0` on white-background PNG, or silently defaulted `Transparency = 0`).
- [ ] **Sliced 1/16th corner or visible 4×4 sprite grid** (`FlipbookLayout` mismatched to the actual image).
- [ ] **Wrong-role stretched texture** (e.g., hollow ring stretched into sparks/motes).
- [ ] **Washed-out whiteout blob** (lower `Brightness`, raise `Transparency`, add `LE = 0` dark contrast backing, reduce `Rate`).
- [ ] **Floating / disconnected static polygons or messy overlapping silhouettes** (cut back to 1 Hero Silhouette!).
- [ ] **Flat / generic look** (add missing dark ink backing, tune `ZOffset` depth ladder, add micro-sparks/stars `0.15–0.45` studs, verify multi-beat `EmitDelay` cascade).

---

## Archetype E — JJK Hands-Only Cursed Energy Shroud (Learned Preference & Lock-Step Technique)

Empirical recipe verified live in Roblox Studio (daylight + night, `VFXRunner.validate() == {}`, zero console errors) matching the user's preferred *Jujutsu Kaisen* cursed energy look:

- **Preferred Visual Style (Soft Undulating Ink — NOT Spiky/Crack-Web Flames):**
  - Rounded, organic, smoothly undulating liquid-energy contour (built with smooth-minimum `smin` silhouette blending + low-frequency circular-time FBM waves — avoid sharp jagged spikes or noisy internal crack webs).
  - **Thick smooth jet-black outer ink outline** (`RGB(4, 8, 20)`) tightly hugging a **radiant electric-cyan inner rim** (`#00F0FF`) and **clean translucent cerulean interior** (`alpha ≈ 0.24–0.34`, no cloudy blotches so sleeves/hands stay crisp).
- **Preferred Placement (Hands/Fists Only):**
  - Mount **exclusively on both hands/wrists** (`LeftHand`/`RightHand` on R15 at `(0, 0.02, 0)`; fallback `Left Arm`/`Right Arm` on R6 at `(0, -0.55, 0)`), sized snugly per fist (`2.0 × 2.35` studs, `StudsOffset = (0, 0.14, -0.04)`).
  - Keep **head, face, torso, legs, and floor completely clean** — no full-body shroud, no floor ripple ring, no torso helix beams, and no body `Highlight`.
- **Zero-Ghosting Lock-Step Flipbook Technique (`BillboardGui` > `ParticleEmitter`):**
  - **Do NOT use multi-particle `ParticleEmitter` (`Rate ≥ 2`) for layered ink+glow cel flipbooks:** overlapping particles desync frame phases so Copy #2's black ink outline slices across Copy #1's cyan core.
  - Instead, split into **2 synchronized `4×4` looping `1024×1024` RGBA sprite sheets** (`256×256` cells, circular `cos/sin` time phase so frame `15 → 0` loops seamlessly):
    - `InkLayer` (`ZIndex = 1`, `ImageTransparency = 0.02`) — pitch-black outer contour
    - `CoreLayer` (`ZIndex = 2`, `ImageTransparency = 0.10`) — glowing translucent cyan energy
  - Step **both** `ImageLabel`s inside one `BillboardGui` (`LightInfluence = 0`, `Brightness = 1.45`, `AlwaysOnTop = false`) in lock-step via `ImageRectOffset` at `14 fps` in `RunService.Heartbeat`, offsetting the right hand by `+5` frames for natural asymmetry.
  - **Ultra-Smooth 60+ FPS Upgrade (Dual-Buffer Adjacent-Frame Cross-Fade):** To eliminate discrete flipbook stepping without ghosting, render paired adjacent frames (`fA`, `fB`) with cosine cross-fade weights (`wB = 0.5 - 0.5 * cos(pi * frac)`) and strict `ZIndex` layering (`OuterHaloA/B < InkA/B < CoreA/B < CrestA/B`), coupled with a critically-damped 2nd-order spring velocity lag/rotation for organic fluid follow-through.
  - Reference IDs uploaded to `userId 3582753404`: `90102450884251` (`JJK_CursedShroud_Ink_4x4`), `77288597992913` (`JJK_CursedShroud_Glow_4x4`).
- **Light Supporting Hand-Level Polish (Minimal Budget):**
  - Per-hand `Attachment` emits sparse cyan sparks (`16034686211`, `VelocityParallel`, `Rate = 9`, `Size 0.15 → 0`), tiny dark ink wisps (`15639959039`, `LE = 0`, `Rate = 7`, `Size 0.22 → 0.04`), and one short-range cyan `PointLight` (`Range = 6.5`, `Brightness = 0.85 ± 0.18`).
- **Gotchas Verified Live in Studio:**
  - **Never stack a heavy `Highlight` (`OutlineTransparency ≈ 0.05`) over hand/arm `BillboardGui`s:** Roblox renders the `Highlight` wireframe straight over intersecting `AlwaysOnTop = false` billboards, slicing black lines across the energy.
  - **GLB alpha meshes:** If an imported `MeshPart` already carries an embedded `MeshPart.TextureID`, do **not** overwrite it with a new `SurfaceAppearance` — Studio triggers `429 TexturePack upload` rate-limit errors. Use `TextureID` + `DoubleSided = true` + `Transparency = 0.02`.
  - **Mutual-off across aura toggles:** Server scripts for all equippable auras (`[G]`, `[H]`, `[J]`, `[K]`) must clear each other's active attribute and fire `Broadcast(player, false)` on equip, and cleanly destroy hand `Attachment`s on toggle-off/death.

---

## Archetype F — MAPPA-Grade JJK Black Flash (*Kokusen* / 黒閃) Organic Calligraphic Lightning & Choreography

Empirical blueprint verified live in Roblox Studio across daylight, night, close-up (`8` studs), wide 3/4, and side 90° orbit (`VFXRunner.validate() == {}`, zero console errors, zero Baseplate clipping):

- **Organic Calligraphic Lightning (`LE = 0, BR = 4.2–4.8`) Beats Untextured Straight `Beam` Polylines:**
  - **Avoid straight untextured `Beam` segments** for JJK lightning bolts: even with miter overlaps, they look like rigid mechanical pipes with boxy corners up close.
  - Instead, leverage verified black-core / white-rim `Grid4x4` anime lightning sprite sheets (`11492870634`, `16177351066`, `11564576961`) rendered at **`LightEmission = 0`, `LightInfluence = 0`, `Brightness = 4.2–4.8`** with pure scarlet tint (`Color3.fromRGB(255, 18, 16)`):
    - Black interior pixels (`0,0,0`) multiply to `0` and stay **opaque velvet pitch-black** (occluding sky & glow behind them!).
    - Bright rim pixels (`1,1,1`) cross `Bloom.Threshold = 2` and radiate a **blazing crimson-scarlet outer corona** — matching MAPPA *Kokusen* ink-brush lightning both close-up and from afar.
  - **Never** set `LightEmission = 1` on black-core lightning sheets (additive blending makes the black core transparent/invisible).
  - **Avoid** chunky blob sheets (`14934040881`) at large close-up sizes (`> 5` studs) and **avoid** piling `40+` flipbooks into one ball — keep `EC = 1` per outer node so open air breathes clearly between calligraphic arcs.
- **Blood-Crimson vs Bubblegum-Pink Law (Roblox Filmic Tone Mapping):**
  - High blue/green channels (`#FF182C`) + `Brightness >= 6.5` + `BloomEffect.Intensity = 2.35` clip red into pastel bubblegum pink.
  - Keep **low green/blue pure scarlet/blood** (`RGB(255, 18, 16)` / `RGB(235, 0, 8)`), cap primary lightning `Brightness = 4.2–4.8`, and cap temporary impact `BloomEffect.Intensity` at **`<= 1.25`**. Cache original Bloom intensity once in an Attribute (`BF_BaseIntensity`) so rapid repeated casts never drift `Lighting.Bloom.Intensity`.
- **True 3D Volumetric Lightning Web + 2-Stage Impact Rhythm ("Soak/Hold → Outward Dispersion") + Floor-Clip Immunity:**
  - Instant wide dispersion feels thin, whereas stationary dense bursts bury the fighter & target silhouette. Choreograph **2 consecutive impact stages**:
    1. **Stage 1 — Hitstop Soak (`+0.00s → +0.15s`):** Tight, dense calligraphic cluster (`3` compact `LockedToPart = true` hold nodes at `r = 2.2–2.8` studs + dual core emitters + compact `5.4`-stud `ForceField` compression shell + `9.6`-stud floor crackle + `±36°` tilted planes) clenching tightly right on the fist/target during hitstop.
    2. **Stage 2 — Violent Outward Dispersion (`+0.15s → +0.56s`):** Right as hitstop breaks, `6` spatial nodes physically animate outward (`r = 2.4 → 11.4` studs) emitting `LockedToPart = false` outward-drifting arcs (`Speed = 16–36`, `Drag = 3.6–3.8`), paired with a wide `16.5`-stud dispersion shell, high-speed `VelocityParallel` tendrils (`SpreadAngle <= 82°`, `Speed = 42–82`), wide floor lightning (`18.5` studs using zero-alpha clean sheets `11492870634` + `16177351066`), and an expanding flat ground hoop (`sc → 2.18×`) — clearing the center so both fighter and launched target stay crisp inside the storm.
  - Always clamp every `FacingCamera` and vertical-plane emitter size with `VFXRunner.floorSafeSize(worldY, groundY, desiredSize)` (`min(desiredSize, (worldY - groundY - 0.30) * 1.85)`) so no rectangular particle bottom ever clips into the Baseplate from low side-90° angles.
  - For dynamic sibling mini-burst carrier parts overlapping in time (e.g. Beat 1 forearm crackles), assign unique incrementing names (`BF_MiniOrganicArcs_<n>`) so `VFXRunner.validate()` never triggers false `[ZFight]` collisions on identical `GetFullName()` paths.
- **Post-Hit Reward Hand Aura ("Black Flash Zone"):**
  - Trigger server → all clients **only when a hit lands** (e.g. `BlackFlashBroadcast(player, "hit_aura", 6.5)`), wreathing `RightHand` (dominant) and `LeftHand` (supporting `0.82×`) in low-rate calligraphic black-core/scarlet-rim arcs (`11492870634` + `16177351066`, `LE = 0, BR = 4.4–4.6`, `Rate = 3–4.5`), rising dark ink wisps, scarlet `VelocityParallel` embers, and a soft crimson `PointLight`. Track a per-character refresh token so consecutive hits cleanly extend duration without stacking duplicate `Attachment`s, then disable emitters + tween light to `0` before destroying.
- **1:1 Audio-Synced Choreography, Server Hit Windows, NPC Knockback & Readable Night Lighting:**
  - Sync Beat timing to the audio waveform's exact peak transient (`0.00–0.70s` Cyan→Crimson compression & ground suction → `0.70–0.86s` raycast-cleared `LinearVelocity` plane blitz lunge (`MaxForce = 55000`, `0.155s`) + slipstream + fist trail → `0.86s` impact boom + 3-beat manga `ColorCorrectionEffect` flash (`0.025s` B&W ink freeze → `0.037s` crimson tint → smooth restore) + `0.18s` hitstop + damped Dutch-roll camera shake → `1.04–1.62s` `C²` `smootherstep` recovery + secondary audio rumble crackle echo at `1.98–2.12s`).
  - Drive both `AnimationConstraint` and `Motor6D` rigs via `RunService.PreSimulation` + `joint.Transform` (skipping when `animator.EvaluationThrottled`), never `Motor6D.C0/C1`.
  - **Lag-Tolerant Dash Hitboxes & NPC Knockback Physics:** Client-driven lunge dashes replicate `~40–100ms` behind server cast time — check a **3-tick impact window** (`0.86s, 0.94s, 1.02s`, deduplicated via `hitModels[model]`) so hits connect reliably at any latency. On server-owned Training Dummies (`Players:CreateHumanoidModelFromDescription`), explicitly call **`hrp:SetNetworkOwner(nil)`** and apply a brief **`LinearVelocity` (`0.16–0.22s`, `MaxForce = 32000–48000`)** so neither client network ownership nor Humanoid ground friction swallows heavy knockback.
  - **Readable Anime Night Look-Dev / Arena Preset:** `ClockTime = 0.8`, `Brightness = 1.15`, cool moonlit `Ambient = RGB(36,40,56)`, `OutdoorAmbient = RGB(48,56,78)`, `Atmosphere.Density = 0.24`, `Bloom (Threshold = 2.0, Intensity = 0.68)`, `SunRays.Enabled = false` — keeps dark avatars, dummy, and grid legible while emissive VFX pop dramatically.
  - Keep a silent resident `AudioPlayer` (`AutoLoad = true`, `Volume = 0`) in `SoundService` (`DefaultListenerLocation = Camera`) for 0ms trigger latency, and guard `ap.Ended` with `TimePosition > 2.5` + fallback `task.delay` cleanup against premature cold-load `Ended` fires.
  - **Studio MCP QA Gotcha:** Never call `ContentProvider:PreloadAsync` on multiple unverified IDs inside `Edit` `execute_luau` (can block the main thread until timeout); prefer non-blocking preview boards + `task.wait(1)` and check `get_console_output`. Avoid `video_capture` on heavy bursts; capture deterministic keyframe sequences via `screen_capture` paired with timed input/Luau triggers.
