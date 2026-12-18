# ART DIRECTION — THE BROKEN CALCULATOR

## Active direction (2026-12-18)

The user's realism brief supersedes the former stylized low-poly direction.
Target a believable, lived-in Bengali middle-class household in warm afternoon light.
Photorealism is an aspirational target, not a description of the current game.
Keep the playable game as a fallback while validating assets in
`scenes/feasibility/realism_lab.tscn`.

## Characters and environment

- Use authored or licensed skinned human meshes; never construct final humans from primitives.
- The Heir and Baba need distinct fictional identities, natural anatomy, separate eyes/hair,
  fabric and skin response, articulated fingers, and expressive animation.
- A generic downloaded adult proves import feasibility only. It is not an approved Bengali
  protagonist or father and must not be silently promoted to either role.
- Prioritize one room, correctly scaled furniture, plaster, natural curtains, wood grain,
  and purposeful everyday clutter. Keep mustard, faded green, cream, and walnut as accents.
- Existing block characters, slab furniture and blank portrait remain legacy placeholders.

## Technical frame

Godot 4.6.3, one unit per metre, 1280x720 initial performance target on Intel Iris Xe / 8 GB RAM.
Start with 1K environment textures and 2K character textures. Verify actual files, not catalogue
claims. Generate import LODs; high-resolution source meshes still need authoring optimization.
Use glTF/GLB with documented sources and offline runtime dependencies only.

AgX tonemapping, motivated warm key light, restrained cool ambient fill, selective SSAO.
The feasibility lighting uses an explicitly named bounce approximation; it is not baked GI.
Evaluate LightmapGI after finalizing architecture and UV2. Do not enable SDFGI, SSR and
volumetrics together on this hardware. No blur or bloom to hide asset defects.

## Acceptance

Inspect actual Godot room, face, front/rear, furniture, calculator and motion captures.
Check skin weights, foot contact, animation speed, hands, scale, collision and memory.
Record licensing and AI provenance in ASSET_MANIFEST.md. No purchase, subscription or large
installation without approval. The user confirmed no event-specific restrictions and
permits licensed third-party and AI-assisted assets.

The baseline art is recoverable in Git commit `3a79653`.

## Playable corner checkpoint

The active living room now uses the licensed table/chair and floor textures, softened plaster,
original pleated curtains/window grille, and warm AgX lighting. This is a partial environment
upgrade, not a claim of photorealism. The imported adult is explicitly temporary on the player
controller; it has not been accepted as the Heir or Baba. Start with `-- legacy_visuals` to
restore the old room and player appearance. The separate feasibility scene remains intact.
