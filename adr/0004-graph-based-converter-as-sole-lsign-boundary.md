# 0004 - Use graph-based conversion as the sole lsign boundary

## Status

accepted

## Date

2026-11-23

## Context and Problem Statement

steno has two converter implementations: the line-based `steno.converter` used by the application and the graph-based `steno.converter2` used only for exploration. They produce different lsign shapes and different segmentations, while translators, the checker, the corpus writer, and ADR-0002 assume `{:ltype :lineseq}`-based entities. Keeping two implementations invites divergent fixes and contract drift. Future changes need one stable skeleton-to-lsign boundary.

## Considered Options

- Replace the line-based converter with the graph-based pipeline as the sole `steno.converter` boundary, emitting `{:ltype :lineseq :len}`.
- Keep both converters and add an adapter that translates graph output into the old shape.
- Keep converter2 as a parallel optional module and migrate callers gradually.

## Decision Outcome

Chosen option: "Replace the line-based converter with the graph-based pipeline as the sole `steno.converter` boundary", because one implementation keeps segmentation, cell order, and lsign keys consistent across translation, corpus growth, and checking. The adapter and parallel-module options preserve two sources of truth and risk leaking non-contract keys into corpus entries governed by ADR-0002.

### Consequences

- Good, because every application path consumes the same lsign contract and graph traversal result.
- Good, because `:ltype 0` for loops and `:ltype 1` for linear traces remain unchanged, as does the ADR-0002 saved-entry format.
- Bad, because existing corpus and reference files were produced by the old segmentation and remain as-is; regeneration remains a separate decision.
- Bad, because callers of `image-to-wsign` break and must move to `image->wsign`.
- Follow-up: corpus or reference regeneration should be a deliberate later change if fidelity to the old segmentation is required.
