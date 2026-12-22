# Roblox VFX Skill

A reproducible agent skill, empirical reference guide, client-side Luau burst runner, and showcase map for building anime- and RNG-style VFX in **Roblox Studio**.

Grounded in a direct analysis of **`map/200 VFX PACK HIGH QUALITY.rbxl`** (`4,368` `ParticleEmitter`s, `1,035` `Beam`s, `41` `Trail`s, `31` `PointLight`s, `3` `Highlight`s, `3` `BillboardGui`s, and `423` invisible `MeshPart` anchors across `34` character rigs and `267` standalone effects).

---

## Preview Gallery

| Overview (VFX Rigs Showcase) | Arcane Halo (`VFX 34` — Beams + BillboardGui) |
| :---: | :---: |
| ![Overview Rigs](docs/previews/overview-rigs.jpg) | ![VFX 34 Arcane Halo](docs/previews/vfx-34-arcane-halo.jpg) |
| **Golden Ground Aura + Wings (`VFX 6`)** | **100-Segment Energy Hoops (`Fusion`)** |
| ![VFX 6 Golden Aura](docs/previews/vfx-6-golden-aura.jpg) | ![Fusion Energy Hoops](docs/previews/fusion-energy-hoops.jpg) |
| **Multi-Scale Variants (`VFX 226` — Small/Med/Large)** | **`Highlight` Aura Rigs** |
| ![VFX 226 Multi-Scale](docs/previews/vfx-226-multi-scale.jpg) | ![Highlight Rigs](docs/previews/highlight-rigs.jpg) |

---

## Repository Structure

```text
roblox-vfx-skill/
├── README.md                              # Project overview, previews & setup
├── .gitignore                             # Ignores Studio lock files & OS junk
├── SKILL.md                               # Main Antigravity skill definition (Anti-Mess & High-Detail)
├── references/
│   └── vfx-pack-analysis.md               # Verified role-bound texture table, stats, curves & 34-rig index
├── scripts/
│   └── vfx_emit_runner.luau               # Burst runner, makeEmitter(), 3D hoop/helix/shell & validate() linter
├── map/
│   └── 200 VFX PACK HIGH QUALITY.rbxl     # Source Roblox Studio VFX showcase place (1.3 MB)
└── docs/
    └── previews/                          # Studio viewport screenshots of key archetypes
```

---

## Key Empirical Highlights

- **Solid single color stacking:** `99.2%` (`4,335/4,368`) of emitters use a single solid `ColorSequence`; depth is built by stacking dark backing (`LightEmission = 0`), additive glow (`LightEmission = 1`), flipbook action, and bright highlights.
- **Lighting independence & selective bloom:** `88.6%` of `ParticleEmitter`s and `71.1%` of `Beam`s set `LightInfluence = 0`. Paired with `BloomEffect` (`Threshold = 2`, `Intensity = 1`, `Size = 24`), pushing `Brightness > 2` triggers bloom selectively.
- **Heavy flipbook & `ZOffset` usage:** `48.6%` (`2,124/4,368`) use flipbooks (`Grid4x4` / `Grid8x8` / `Grid2x2`), and `69.8%` use non-zero `ZOffset` to prevent flickering.
- **Signature curves:** `44.7%` (`1,954/4,368`) share an explosive ease-out `Size` curve, and `64.4%` (`2,815/4,368`) use `fade_in_out` `Transparency`.
- **Negative `LightEmission` contrast quirk:** `10.3%` (`450/4,368`) push `LightEmission` negative (`-1` to `-10`) for sharp dark-rimmed anime hits (e.g., `BLACKFLASH_SMASH`, `Fusion`). Documented as an undocumented shader behavior—test across graphics tiers before shipping.
- **Anti-mess & strict quality guards:** Enforces a 1-hero-silhouette focal budget, role-bound flipbook/texture table (no stretching rings into sparks or using `sparkles_main.dds`), exact 5.5-stud avatar scale/`ZOffset` grid, fail-fast `VFXRunner.makeEmitter()`, automated `VFXRunner.validate()` linting (including `[FlatStack]` detection), and dual-lighting 3-angle QA.
- **True 3D multi-layer depth (not flat 2D images):** 6 coordinated physical depth planes (`L1` stepped ground strata → `L2` volumetric helix/shell → `L3` rig-limb wrap → `L4` tilted 3D curved `Beam` hoops/trails → `L5` animated `ForceField`/`Neon` expanding shells → `L6` world-space parallax sparks/debris & bounce light), with reusable helpers (`makeCurvedHoop`, `makeHelixBeams`, `spawnExpandingShell`).

See [references/vfx-pack-analysis.md](references/vfx-pack-analysis.md) for full tables, curated texture IDs, and archetype breakdowns.

---

## Usage

### 1. Install as an Antigravity Skill
Copy or clone this repository into your global Antigravity skills folder (or your workspace's `.agents/skills/roblox-vfx/`):

```bash
git clone <your-repo-url> ~/.gemini/config/skills/roblox-vfx
```

*(Optionally exclude `map/` and `docs/` if you want a smaller skill folder, though the `.rbxl` is only `1.3 MB`.)*

### 2. Use the Luau Burst Runner in Roblox Studio
1. Put [scripts/vfx_emit_runner.luau](scripts/vfx_emit_runner.luau) inside `ReplicatedStorage` as a `ModuleScript` (e.g., `VFXRunner`).
2. On your `ParticleEmitter`s, set `Enabled = false` and add attributes:
   - `EmitCount` (`number`)
   - `EmitDelay` (`number`)
   - `EmitDuration` (`number`, optional for sustained beams/flames)
3. Call `VFXRunner.spawnOnce(template, targetCFrame, workspace.Effects, 1)` from a **client** script (`LocalScript`).

### 3. Open the Included Showcase Map
Open `map/200 VFX PACK HIGH QUALITY.rbxl` directly in Roblox Studio to inspect `Workspace.VFX.Rigs` (`34` character aura rigs), `Workspace.VFX.Effects` (`267` multi-scale effects), and standalone demos (`BLACKFLASH_SMASH`, `Fusion`, `VFX 1–5`).

---

## Notes & Attribution
- The included `200 VFX PACK HIGH QUALITY.rbxl` is a pure visual asset pack (`0` scripts) with legacy `Sound` objects and duplicate `Lighting` effects. Strip duplicate post-processing effects and prefer Roblox's modern **Audio API** (`AudioPlayer` + `Wire` + `AudioEmitter`) for new projects.
- Verify ownership, permissions, and moderation status of third-party texture/mesh IDs before publishing commercial experiences.
