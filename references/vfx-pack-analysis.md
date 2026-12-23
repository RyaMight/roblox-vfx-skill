# Empirical Analysis — `200 VFX PACK HIGH QUALITY.rbxl`

Snapshot extracted read-only from Roblox Studio via MCP (`execute_luau` + `screen_capture`).

---

## 1. Place Inventory & Scene Hygiene

| Metric | Count | Notes |
| :--- | ---: | :--- |
| `Workspace` descendants | `88,033` | `VFX` folder = `77,870` (`Rigs`: `34`, `Effects`: `267`) |
| `ParticleEmitter` | `4,368` | `Rigs`: `696`, `Effects`: `3,092`, standalone/other Workspace: `580` |
| `Beam` | `1,035` | `Rigs`: `347`, `Effects`: `632`, standalone: `56` |
| `Trail` | `41` | `Rigs`: `12`, `Effects`: `23`, standalone: `6` |
| `Attachment` | `2,560` | Primary mounting points for emitters, beams, trails, billboards |
| `MeshPart` | `423` | **All 423** have `Transparency = 1` & `CastShadow = false` (invisible anchor/volume containers) |
| `SpecialMesh` | `55` | Mostly character head/body meshes |
| `PointLight` | `31` | `Brightness`: `0–4`, `Range`: `0–25`, `Shadows = true` on `5` |
| `Highlight` | `3` | All `DepthMode = AlwaysOnTop` on standalone `Workspace.Rig` demos |
| `BillboardGui` | `3` | `Workspace.Gui` (title) + `VFX 34` rune halo (`{4,0}` & `{12,0}`) |
| `Sound` | `9` | Legacy `Sound` objects (prefer modern Audio API for new projects) |
| `Tool` | `8` | Weapon/tool VFX demos inside `VFX.Effects["VFX 216"]` |
| `Scripts` | `0` | Pure asset pack — no runtime controllers included |

### Lighting Baseline (Stage Settings)
- `ClockTime = 14.5`, `Brightness = 3`, `GlobalShadows = true`, `Ambient/OutdoorAmbient = (0.275, 0.275, 0.275)`
- `BloomEffect`: `Enabled = true`, **`Threshold = 2`**, **`Intensity = 1`**, **`Size = 24`**
- `Atmosphere`: `Density = 0.30`, `Offset = 0.25`
- `SunRaysEffect`: `Enabled = true`, `Intensity = 0.01`, `Spread = 0.1`
- `DepthOfFieldEffect`: `Enabled = false`
- `Sky`: Includes `Night Sky` (`CelestialBodiesShown = true`) on dark gridded `Baseplate` (`Texture`: `rbxassetid://7850786072`)

> **Hygiene note:** This place contains duplicate `Sky`, `SunRays`, `Atmosphere`, and `Bloom` children in `Lighting`, plus 22 `KeyframeSequence`s (`AnimSaves` / `Workspace.Fallen`). Strip duplicates and keep only one of each post-process effect in production places.

---

## 2. `ParticleEmitter` Statistical Profile (`n = 4,368`)

### Lighting & Blending
| Property | Distribution | Takeaway |
| :--- | :--- | :--- |
| **`LightInfluence`** | `0`: **3,869 (88.6%)** · `1`: 479 (11.0%) · other: 20 | Default to `0` for energy/anime VFX; `1` for natural smoke/dust/debris |
| **`LightEmission`** | `1`: **2,531 (57.9%)** · `0.01–0.99`: 720 · `0`: 665 (15.2%) · **`< 0`: 450 (10.3%)** · `> 1`: 2 | Stack additive (`1`), dark backing (`0`), and (optionally) negative LE (`-1` to `-10`) for sharp ink/contrast hits |
| **`Brightness`** | `1`: 2,874 · `1.01–2`: 362 · `2.01–5`: 658 · `5.01–10`: 184 · `> 10`: 219 · `< 1`: 71 | Push `> 2` selectively to cross `Bloom.Threshold = 2` |
| **`Color` stops** | **Solid single color: 4,335 (99.2%)** · 2+ stops: 33 | Stack multiple emitters instead of multi-stop gradients on one emitter |
| **`ZOffset` non-zero** | **3,048 (69.8%)** | Always assign explicit `ZOffset` draw order |
| **`LockedToPart`** | **`true`: 2,116 (48.4%)** · `false`: 2,252 | `true` for body auras/seals/cores; `false` for world-space smoke/debris |

### Motion, Orientation & Shape
| Property | Distribution |
| :--- | :--- |
| **`Orientation`** | `FacingCamera`: **2,818 (64.5%)** · `VelocityPerpendicular`: **1,022 (23.4%)** · `VelocityParallel`: **394 (9.0%)** · `FacingCameraWorldUp`: 134 (3.1%) |
| **`Speed`** | `~0`: **2,762 (63.2%)** · `< 5`: 1,017 · `5–20`: 393 · `20–60`: 128 · `> 60`: 68 |
| **`Lifetime`** | `min`: `0.085s` · `max`: `10.0s` · `< 0.5s`: 529 · `0.5–1.5s`: 1,572 · `1.5–3.0s`: 1,667 · `> 3.0s`: 600 |
| **`Rate`** | `0`: 8 · `1–10`: **3,400** · `11–50`: 832 · `> 50`: 128 |
| **`Shape`** | `Box`: 4,192 · `Sphere`: 129 · `Disc`: 42 · `Cylinder`: 5 (`Volume`: 4,296, `Surface`: 72, `Outward`: 4,331) |
| **Secondary physics** | `Drag > 0`: 916 · `RotSpeed ≠ 0`: 780 · `Squash ≠ 0`: 695 · `Acceleration ≠ 0`: 572 · `VelocityInheritance ≠ 0`: 6 · `WindAffectsDrag`: 6 |

### Flipbooks (`2,124 / 4,368` = `48.6%`)
- **Layout:** `None`: `2,244` · `Grid4x4`: **`1,547`** · `Grid8x8`: **`527`** · `Grid2x2`: `46` · `Custom`: `4`
- **Mode:** `OneShot`: **`2,596`** · `Loop`: **`1,770`** · `Random`: `2` (`FlipbookStartRandom = true`: `37`)
- **Top Mode/Framerate pairs:**
  - `Grid4x4/OneShot/fps=1-1`: `1,339` (OneShot derives speed from `Lifetime`, ignoring framerate!)
  - `Grid8x8/OneShot/fps=1-1`: `480`
  - `Grid4x4/Loop/fps=15-15`: `33`
  - `Grid2x2/OneShot/fps=1-1`: `28`
  - `Grid4x4/OneShot/fps=32-32`: `26`
  - `Grid8x8/Loop/fps=30-30`: `18`

### Most Common `Size` & `Transparency` Curve Shapes
- **`Size` distribution:** `12-kp ramp_up`: **1,954 (44.7%)** · `constant`: 1,491 · `peak_mid`: 313 · `2-kp ramp_up`: 220 · `2-kp ramp_down`: 86 · `3-kp ramp_up`: 69 · `19-kp ramp_up`: 67
  - Signature 12-kp ease-out curve (normalized `0 → 1`):
    `0.00:0.000, 0.10:0.383, 0.20:0.578, 0.30:0.708, 0.40:0.801, 0.50:0.870, 0.60:0.921, 0.70:0.958, 0.80:0.982, 0.90:0.996, 1.00:1.000`
  - Alternative fast-exp ramp (from `0 → 8`):
    `0.00:0.00, 0.10:2.49, 0.20:4.10, 0.30:5.25, 0.40:6.11, 0.50:6.76, 0.60:7.24, 0.70:7.59, 0.80:7.83, 0.90:7.96, 1.00:8.00`
- **`Transparency` top exact curves:**
  1. `0.00:1.00 0.50:0.00 1.00:1.00` (`502` emitters — symmetric fade-in/out)
  2. `0.00:0.00 1.00:0.00` (`322` — full opaque, best for short flipbook bursts)
  3. `0.00:1.00 0.21:0.00 0.82:0.39 1.00:1.00` (`153` — punchy pop-in, soft exit)
  4. `0.00:1.00 0.28:0.00 0.82:0.19 1.00:1.00` (`84`)
  5. `0.00:1.00 0.30:0.00 1.00:1.00` (`82`)
  6. `0.00:1.00 0.32:0.54 0.80:0.75 1.00:1.00` (`75` — translucent mist/aura layer)
  7. `0.00:0.00 1.00:1.00` (`71` — linear fade-out)
  8. `0.00:1.00 0.24:0.78 0.82:0.92 1.00:1.00` (`46` — subtle background wind/smoke)

### Custom Burst Attributes
| Attribute | Count | Typical Values |
| :--- | ---: | :--- |
| `ParticleEmitter.EmitCount` | `285` | `1–3` (`98`), `4–10` (`60`), `11–25` (`69`), `> 25` (`12`, max `50`), `0` (`46`) |
| `ParticleEmitter.EmitDelay` | `269` | `0` (`198`), `0.01–0.15s` (`30`), `0.16–0.40s` (`15`), `> 0.40s` (`26`) |
| `ParticleEmitter.EmitDuration` | `46` | `0`, `2` (optional sustained window) |
| `Beam.EmitDelay` / `Duration` / `Width0` / `Width1` | `4` each | Stored target width & timing for scripted beam fade-in/out |

---

## 3. `Beam` (`n = 1,035`) & `Trail` (`n = 41`) Profiles

### Beams
- `LightEmission`: `1` = **805 (77.8%)** · `0` = 185 · `0.01–0.99` = 45
- `LightInfluence`: `0` = **736 (71.1%)** · `1` = 280 · `0.01–0.99` = 19
- `Brightness`: `1` = 610 · `1.01–2` = 98 · `2.01–5` = 290 · `5.01–10` = 17 · `> 10` = 9
- `FaceCamera`: `true` = **659 (63.7%)** (rays/wings/cones) · `false` = 376 (flat energy hoops/seals)
- `TextureMode`: `Stretch` = **1,019 (98.5%)** · `Static` = 14 · `Wrap` = 2
- `Segments`: `<= 10` = **647** · `11–30` = 110 · `31–100` = **266** (smooth hoops) · `> 100` = 12
- Tapered (`|W0 - W1| > 0.1`): **293** · Curved (`|C0| or |C1| > 0.05`): **178** · Non-zero `ZOffset`: **369**
- Soft-edge beam transparency template: `0.00:1.00 0.27:0.04 0.53:0.00 1.00:1.00`

### Trails
- `LightEmission = 1`: **30 / 41 (73.2%)** · `FaceCamera = true`: **34 / 41 (82.9%)**
- `TextureMode = Stretch`: **37 / 41 (90.2%)** · `Static`: 4
- Common `Lifetime`: `0.40s` (4), `0.60s` (7), `0.70s` (4), `1.00s` (11), `2.00s` (9)
- Example smooth slash `WidthScale`: `0.00:0.50 0.01:0.82 0.04:1.00 0.30:1.00 0.73:0.78 0.84:0.52 0.92:0.27 1.00:0.00`

---

## 4. Verified Role-Bound Texture Table (Use ONLY Matched Roles!)

> **Critical rule:** Never mix a texture ID with a mismatched `FlipbookLayout` or visual role (e.g., never stretch a `WindRing` into sparks, and never set `Grid4x4` on a single-frame texture). Verify asset availability/moderation in your own universe before publishing.

### A. Ground Shockwave & Impact Rings
| Asset ID | Emitter Name | Layout / Mode | Orientation | Typical `LE / BR` | Typical Size |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `14789777643` | `Shockwaves` | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `-10` or `0` / `1–2` | `0 → 12–14` |
| `14934174111` | `Shockwave3` | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `0 / 2` | `0 → 9.7` |
| `14255829980` | `3` | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `0 / 10` | `10` |
| `15343033007` | (BF ring) | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `-10 / 4` | `12.6` |
| `15541274353` | (BF ring) | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `-1 / 4` | `0 → 13.3` |
| `15540708649` | (BF ring) | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `0 / 4` | `0 → 12.6` |
| `15667561065` | (BF ring) | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `-10 / 4` | `0 → 9.7` |
| `14933703449` | `Shockwave1` | `None / OneShot` | `VelocityPerpendicular` | `0 / 1.5` | `0 → 5.75` |
| `13819558160` | `Shockwave2` | `None / OneShot` | `VelocityPerpendicular` | `0 / 1` | `0 → 8.1` |
| `13417032203` | (contracting 4-pt cross) | `None / OneShot` | `VelocityPerpendicular` / `FacingCamera` | `0–1 / 3–4.6` | `8–12 → 0.2` (actually a sharp 4-point star/cross!) |

### B. Wind Rings *(DO NOT use as sparks or motes!)*
| Asset ID | Emitter Name | Layout / Mode | Orientation | Typical `LE / BR` | Typical Size |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `16034321024` | `Wind` | `None / Loop` | `VelocityPerpendicular` | `0–1 / 1–7.6` | `0 → 15–22` (`SubtleWind`) |
| `16034329589` | `Wind` | `None / Loop` | `VelocityPerpendicular` | `1 / 7.6` | `0 → 20` (`SubtleWind`) |
| `16034294138` | `Wind` (dust) | `None / Loop` | `VelocityPerpendicular` | `0 / 1` (`LI = 1`) | `0 → 18.6` (`SubtleWind`) |
| `10859315454` | `Wind1` | `None / OneShot` | `VelocityPerpendicular` | `1 / 1` | `0 → 19.4` |
| `14329791140` | `Wind3` | `Grid4x4 / OneShot` | `VelocityPerpendicular` | `1 / 1` | `0 → 8.1` |

### C. Lightning Flipbooks (`Grid4x4 / OneShot`)
> **Empirical Shader Finding (Verified Live in Studio):** All 6 sheets below are painted with a **dark/black interior core and white outer rim**. Rendering them at **`LE = 0`, `LI = 0`, `BR = 4.2–4.8`** preserves a **velvet pitch-black ink core** while blooming the rim into a blazing elemental corona (true MAPPA JJK Black Flash look!). Avoid `LE = 1` if you want the black core visible.

| Asset ID | Emitter Name | Orientation | Typical `LE / BR` | Visual Profile & Notes |
| :--- | :--- | :--- | :--- | :--- |
| `11492870634` | `Lightning1` | `FacingCamera` / `VelocityPerpendicular` / `VelocityParallel` | `0 / 4.2–4.8` | **Top pick (clean zero-alpha border!):** crisp multi-kink branching anime lightning with flared ink bends |
| `16177351066` | `Lighting 1` | `FacingCamera` / `VelocityPerpendicular` / `VelocityParallel` | `0 / 4.4–4.8` | **Top pick (clean zero-alpha border!):** fine organic crackling spiderweb arcs & delicate filaments |
| `11564576961` | `FlipbookLightning` | `FacingCamera` | `0 / 4.2–4.6` | Snaking calligraphic electric arcs (`Size 2.5–7`) |
| `14934040881` | `Lightning3` | `FacingCamera` | `0 / 3.8–4.4` | Thick bold ink blobs/flares — keep `Size <= 4.5` (looks chunky up close if scaled huge!) |
| `14933397813` | `Lightning2` | `VelocityPerpendicular` | `0 / 3.8–4.4` | Planar arcs; can show subtle border haze at `BR >= 5` & `Size >= 15` on floors (prefer `11492870634` / `16177351066` for wide floor webs) |
| `12362535518` | `Lightning1` | `VelocityPerpendicular` | `0 / 3.8–4.4` | Planar arcs; same high-BR floor border-haze caveat as `14933397813` |

### D. Slash / Velocity Streaks (`VelocityParallel`)
| Asset ID | Emitter Name | Layout / Mode | Typical `LE / BR` | Typical Size |
| :--- | :--- | :--- | :--- | :--- |
| `16009841559` | `4` / `5` / `idek` | `Grid4x4 / OneShot` | `0–0.2 / 3–5` | `0.6 → 9` |
| `16009856328` | `Idk1` | `Grid4x4 / OneShot` | `0 / 1` (`Squash = 0.36`) | `0 → 2.85` |
| `15540697602` | (BF streak) | `Grid4x4 / OneShot` | `-10` or `0` / `4` | `0 → 2.91` |
| `13401773376` | (BF streak) | `None / OneShot` | `-1 / 4` | `0 → 15.3` |

### E. Sparks, Specs & High-Speed Motes *(Correct replacement for WindRing sparks!)*
| Asset ID | Emitter Name | Layout / Mode | Orientation | Typical `Speed / Drag / LE / BR` |
| :--- | :--- | :--- | :--- | :--- |
| `16034686211` | `Specs` | `None / Loop` | `VelocityParallel` | `15–150` / `-` / `-1` or `1` / `10` |
| `15639959039` | `Specs` | `None` | `FacingCamera` | `90–120` / `20` / `0` / `7` |
| `13251527241` | `Specs` | `None / Loop` | `FacingCamera` | `15–75` / `-` / `0` / `5` |
| `14565296397` | `Specs` | `Grid8x8 / OneShot` | `FacingCamera` | `6–28` / `-` / `0` / `2.6` (`0.55 → 0`) |
| `14111878332` | (BF streak spec) | `None / OneShot` | `VelocityParallel` / `FacingCamera` | `28–160` / `-` / `-10` or `-4` / `1–4` |
| `14638171362` | (BF burst spec) | `None / OneShot` or `Loop` | `FacingCamera` | `29–145` / `-` / `-10` or `-1` / `2–4` |

### F. Impact Flash, Splat, Smoke, Stars, Debris & Halo
| Asset ID | Emitter / Object | Layout / Mode | Orientation / Use | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `13634052022` | `ToonImpact` | `Grid4x4 / OneShot` | `FacingCamera` | `LE=0, BR=5.8, Size=8` |
| `13604373157` | `splat1` | `Grid4x4 / OneShot` | **ARCHIVED — DO NOT USE** | Returns `Requested asset is archived` in Studio! Replace with verified `15123700665` (`#040106`, `LE=0`) |
| `15611818891` | (BF flash) | `Grid4x4 / OneShot` | `FacingCamera` | `LE=-1, BR=4, Size=8–9` |
| `15343112743` | (BF burst) | `Grid4x4 / OneShot` | `FacingCamera` / `VelocityPerpendicular` | `LE=-1, BR=4, Size=8` |
| `15123700665` | (BF puff / ink splat) | `Grid4x4 / OneShot` | `FacingCamera` | Verified replacement for archived `13604373157`; crisp dark ink burst at `#040106`, `LE=0` |
| `7216851225` | `Smoke` | `None` | `FacingCamera` | `Speed=30, Drag=4, SubtleWind` |
| `16669702010` | `Star Paricle` | `Grid2x2 / Loop` | `FacingCamera` / `WorldUp` | `fps=10, LE=1, BR=1–3.2` |
| `6679618752` | `Glow1` | `None / Loop` | `FacingCamera` | Soft glow backdrop, `LE=1, BR=1.25` |
| `16034702358` | `Rocks` | `Grid2x2 / OneShot` | `FacingCamera` | `Speed=15–250, LE=0, Locked=false` |
| `16618677089` | `Billboard 1` (`VFX 34`) | `None` (Single-frame) | `BillboardGui` / `VelocityPerpendicular` | Arcane rune circle (`LI=0.35`, `Trans=0.75`) |
| `3052949762` | `Billboard 2` (`VFX 34`) | `None` (Single-frame) | `BillboardGui` / `FacingCamera` | Verified working 4-point lens flare star (`AssetFetchStatus.Success`; avoid `86936229409295` on `ParticleEmitter` — fails content representation) |

### G. Verified `Beam` & `Trail` Textures
- **Beams (`77` unique):**
  - `13580357222` (198× — general energy beam)
  - `101843421256922` (156× — #1 Trail + crisp energy streak)
  - `10816141940` (72× — `VFX 34` tapered ray beam)
  - `16511723109` (49× — beam band)
  - `78285213969068` (46× — beam band)
  - `128120435243451` (42× — `VFX 34` ray)
  - `6091474388` (34× — `VFX 34` ray)
  - `12781853708` (22× — `VFX 34` soft feather ray)
  - `12788868051` (11× — curved energy hoop ribbon)
  - `13680387462` (stretched curved aura band)
- **Trails:** `101843421256922` (8×), `136845497262223` (4×), `128997815146079` (3×), `14807351014` (2×), `11229900299` (2×)

### H. Unclassified High-Frequency IDs *(Inspect visually in Studio before assigning role/flipbook!)*
Do **not** guess these without inspecting them inside `map/200 VFX PACK HIGH QUALITY.rbxl` first:
`11941047152` (269× flipbook — confirm 4×4 vs 8×8), `105480580622301` (132×), `127583435334430` (124×), `3060556198` (112×), `12852915048` (107×), `13580351149` (73×), `15333819074` (53× flipbook), `17511047347` (50× flipbook), `13643813642` (49× flipbook), `16504098653` (44× flipbook), `13764868184` (34× flipbook), `11447021694` (33× flipbook), `11866455263` (32× flipbook), `13189666095` (29× flipbook).

---

## 5. Signature Archetype Breakdowns

### A. `Workspace.Part.BLACKFLASH_SMASH` (Impact Burst Blueprint)
Crimson/black anime hit using **simultaneous `EmitDelay = 0` flash + `EmitDelay = 0.092s` shockwave cascade**:
1. **Immediate (`EmitDelay = 0`)**:
   - `Rocks`: `Grid2x2/OneShot`, `EC = 35`, `Speed = 15–250`, `Life = 0.6–0.9s`, `LE = 0`, `ZOffset = -1`, `LockedToPart = false`.
   - `Wind` (×3 layers): `VelocityPerpendicular`, `EC = 4–25`, `Size: 0 → 20`, `LE = 1` (`BR = 7.58`) + `LE = 0` (`LI = 1` dust backing!), `Trans: SubtleWind`.
   - `Specs`: `VelocityParallel`, `EC = 25`, `Speed = 15–150`, `LE = -1`, `BR = 10`, `RGB(237,25,13)`.
   - `ToonImpact`: `Grid4x4/OneShot`, `EC = 1`, `Speed = 0`, `Life = 0.20–0.40s`, `BR = 5.78`.
   - `Glow1`: `FacingCamera`, `EC = 1`, `Size = 43.74`, `LE = 1`, `BR = 1.25`, `RGB(255,0,0)`.
2. **Staggered Peak (`EmitDelay ≈ 0.09s`)**:
   - `Shockwaves`: `Grid4x4/OneShot`, `VelocityPerpendicular`, `EC = 8–15`, `LE = -10`, `Size: 0 → 14.31` (14-kp ease-out curve), `Life = 0.22–0.58s`.
   - `Lightning` (`×3`): `Grid4x4/OneShot`, `EC = 1`, `Life = 0.13–0.47s`, `BR = 1–3`, `ZOffset = 1.9–3`.
   - `splat1`: `Grid4x4/OneShot`, `EC = 1`, `RGB(0,0,0)`, `LE = 0`, `ZOffset = 2`.
   - High-speed streaks (`Speed = 28–160`, `EC = 10–25`, `LE = -1` to `-10`, `BR = 1–4`).

### B. `Workspace.VFX.Rigs["VFX 6"]` (Golden Ground Aura + Wings)
- Ground swirl (`VelocityPerpendicular`): alternates **dark brown contrast** (`RGB(70,48,22)` / `(38,27,13)`, `LE = 0`, `ZOffset = 0`) beneath **warm gold bloom** (`RGB(255,178,101)`, `LE = 1`, `BR = 4`, `ZOffset = 0.2–1.0`).
- Rising wing/ray beams: `42` `Beam`s (`12` curved, `Width = 0.0–0.1`, `BR = 2`, `TextureSpeed = 2.0–2.5`, `FaceCamera = true`).
- `2` `PointLight`s for ground bounce.

### C. `Workspace.VFX.Rigs["VFX 34"]` (Arcane Halo Rig)
- `68` `ParticleEmitter`s (magenta `255,131,249` + gold `255,255,107` + dark plum `93,21,93` backing at `ZOffset = -3.5`).
- `110` `Beam`s (`16` curved, tapered cones `Width = 1.0 → 15.0`, `Segments = 30`, `BR = 3`, `TextureSpeed = 0.4` cycling 4 beam textures `6091474388`, `12781853708`, `10816141940`, `128120435243451`).
- `Head.Attachment 40` holds **2 `BillboardGui`s** (`{4,0}` rune circle + `{12,0}` flare star, `LightInfluence = 0.35`).

### D. `Workspace.Fusion` (3D Energy Hoops + Lens Flare)
- `7` `Beam`s (`Segments = 100`, `CurveSize0 = 10`, `FaceCamera = false`, `Width = 2 → 14`, `BR = 15`, `TextureSpeed = 1.2`).
- `STAR!!!`: `Size = 25`, `Rate = 900`, `Life = 0.1`, `LE = 9`, `BR = 0.3` (cross-screen lens flare).
- High-HDR lightning flipbooks (`Grid4x4`, `BR = 25–50`, `LE = 0` / `-5`).

---

## 6. `Workspace.VFX.Rigs` Complete Index (`34` Rigs)

| Rig | PE | Beam | Trail | Light | Neg-LE | Flip | BBox (studs) | Dominant RGB |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- | :--- |
| `VFX 1` | 94 | 0 | 4 | 0 | 0 | 40 | `28×26×29` | `255,66,248` |
| `VFX 2` | 24 | 50 | 0 | 1 | 12 | 5 | `6×6×6` | `176,14,14` |
| `VFX 3` | 19 | 51 | 0 | 1 | 12 | 4 | `4×6×3` | `175,14,14` |
| `VFX 4` | 16 | 56 | 0 | 1 | 12 | 5 | `4×5×4` | `183,15,16` |
| `VFX 5` | 3 | 0 | 0 | 0 | 0 | 3 | `4×5×1` | `224,224,224` |
| `VFX 6` | 38 | 42 | 0 | 2 | 1 | 8 | `15×5×15` | `225,169,93` |
| `VFX 7` | 11 | 4 | 0 | 0 | 0 | 5 | `7×6×7` | `136,104,1` |
| `VFX 8` | 11 | 0 | 0 | 0 | 0 | 9 | `5×6×5` | `137,187,255` |
| `VFX 9` | 24 | 0 | 2 | 1 | 0 | 17 | `8×8×8` | `241,123,123` |
| `VFX 10` | 9 | 0 | 0 | 0 | 0 | 7 | `6×6×6` | `255,255,255` |
| `VFX 11` | 36 | 0 | 4 | 1 | 0 | 13 | `9×9×10` | `255,24,104` |
| `VFX 12` | 7 | 0 | 0 | 0 | 0 | 0 | `8×8×8` | `255,255,255` |
| `VFX 13` | 15 | 0 | 0 | 0 | 0 | 3 | `4×5×1` | `255,244,102` |
| `VFX 14` | 56 | 4 | 0 | 2 | 0 | 38 | `15×20×16` | `188,21,191` |
| `VFX 15` | 19 | 0 | 0 | 0 | 0 | 15 | `8×8×8` | `150,245,155` |
| `VFX 16` | 15 | 0 | 0 | 0 | 0 | 10 | `6×6×6` | `87,50,5` |
| `VFX 17` | 4 | 2 | 0 | 0 | 0 | 0 | `4×5×1` | `243,151,255` |
| `VFX 18` | 17 | 0 | 0 | 0 | 0 | 11 | `7×6×7` | `255,255,255` |
| `VFX 19` | 18 | 0 | 0 | 0 | 0 | 10 | `6×6×6` | `255,248,151` |
| `VFX 20` | 4 | 0 | 0 | 0 | 0 | 3 | `4×5×1` | `0,255,107` |
| `VFX 21` | 6 | 0 | 0 | 0 | 0 | 5 | `5×6×5` | `186,0,246` |
| `VFX 22` | 34 | 0 | 0 | 1 | 0 | 23 | `9×11×9` | `6,69,2` |
| `VFX 23` | 19 | 0 | 0 | 1 | 0 | 8 | `7×7×7` | `254,254,187` |
| `VFX 24` | 8 | 1 | 0 | 1 | 0 | 7 | `4×5×1` | `255,246,135` |
| `VFX 25` | 4 | 0 | 0 | 1 | 0 | 0 | `4×5×1` | `255,255,255` |
| `VFX 26` | 9 | 0 | 0 | 1 | 0 | 7 | `6×5×6` | `240,87,0` |
| `VFX 27` | 4 | 0 | 0 | 0 | 0 | 4 | `4×5×1` | `128,132,128` |
| `VFX 28` | 49 | 2 | 0 | 1 | 0 | 40 | `23×16×23` | `152,48,50` |
| `VFX 29` | 9 | 3 | 0 | 0 | 0 | 5 | `7×6×7` | `255,255,255` |
| `VFX 30` | 3 | 20 | 0 | 0 | 0 | 1 | `4×5×1` | `255,255,255` |
| `VFX 31` | 39 | 2 | 2 | 1 | 0 | 26 | `11×9×11` | `185,172,228` |
| `VFX 32` | 2 | 0 | 0 | 0 | 0 | 0 | `8×5×8` | `231,144,255` |
| `VFX 33` | 2 | 0 | 0 | 0 | 0 | 0 | `4×5×1` | `255,255,255` |
| `VFX 34` | 68 | 110 | 0 | 1 | 0 | 10 | `9×6×9` | `226,131,188` |

`Workspace.VFX.Effects` (`VFX 35` – `VFX 301`) holds `267` standalone effects; many use `Group 1`, `Group 3`, `Group 5` subfolders containing Small / Medium / Large pre-scaled variants.
