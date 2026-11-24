## Context

steno has two converter implementations. `steno.converter` is the line-based module used by `core.lpy`, `corpus.lpy`, `checker.lpy`, and `dev/show.lpy`; `steno.converter2` is the graph-based module used only by `dev/converter.lpy`. The graph pipeline produces lsigns with `:type`, `:lseq`, `:len`, `:start`, and `:end`, while the rest of the application, the 239 corpus EDN files, and both live ADRs assume `{:ltype :lineseq}`-based entities. ADR-0002 (corpus format) and ADR-0003 (web checker, superseding ADR-0001) are in force; ADR-0001 is historical only.

Approved lightweight C4-inspired component view (ASCII):

```text
  Operator (CLI)                Reviewer (browser)
        |                               |
        v                               v
+-------------------------------------------------------------+
| steno app (single local process)                            |
|                                                             |
|  core actions            checker core (web check @ /)       |
|  translate / make-corpus / renormalize   load / save        |
|        |                               |                    |
|        v                               v                    |
|  corpus.convert-glyph          checker.build-rows           |
|        |                               |                    |
|        +----------> imageprocessor      |                    |
|                     process-image       |                    |
|                            |            |                    |
|                            v            |                    |
|                  +---------------------+------+              |
|                  | steno.converter            |              |
|                  | image->wsign               |              |
|                  | normalize2-lsign           |              |
|                  +-------------+--------------+              |
|                                | lsigns {:ltype :lineseq :len}|
|              +-----------------+-----------------+          |
|              v                 v                 v          |
|      translators         checker rows     corpus.save-*      |
|      freq/diff/knn       table + start           |          |
|              |                                   |          |
+--------------|-----------------------------------|----------+
               v                                   v
        reference EDN files                 corpus EDN store
```

- Boundary: one local process; CLI and web checker are entry points into the same core.
- `steno.converter` is the only skeleton-to-lsign boundary; after this change `converter2` disappears.
- Translators and checker keep consuming `:ltype`/`:lineseq`; `normalize2-lsign` adds `:len`/`:width`/`:height` only at save time.
- Corpus and reference EDN files are unchanged, so there is no data migration.
- Assumptions: all repo callers are updated; `Notebook.org` stays historical. No open questions.

## Goals / Non-Goals

**Goals:**
- Make the graph-based implementation the only converter in `steno.converter`.
- Emit lsigns as `{:ltype :lineseq :len}` and keep `:ltype 0` = loop, `:ltype 1` = linear.
- Keep `normalize2-lsign` responsible for origin re-basing and the `:len`/`:width`/`:height` fields required by ADR-0002.
- Update all callers to `image->wsign` and migrate tests to the new segmentation.

**Non-Goals:**
- No changes to translator logic, `:type-0-letters` semantics, or the web checker UI.
- No regeneration of corpus EDN files or `resources/{freq,diff,knn}-references.edn`.
- No rewrite of `Notebook.org` or other historical documentation.
- No new dependencies or new artifacts in `openspec/specs/` beyond the new `image-to-numeric-conversion` capability.

## Decisions

- **Single converter namespace.** Move `converter2.lpy` into `converter.lpy`, change the `ns` form to `steno.converter`, and delete `converter2.lpy`. Alternatives: keep both modules behind an adapter, or leave converter2 as a parallel namespace. Rejected because the proposal calls for replacement, and duplicate modules invite divergent fixes.
- **Output shape at the converter boundary.** Rename `:type` to `:ltype` and `:lseq` to `:lineseq` inside `normalize-wsign` and its helpers, keep `:len`, and drop `:start`/`:end`. Alternative: an adapter that translates converter2 output for callers. Rejected because `checker/lsign-entry:74` saves all lsign keys with `assoc`, so extra keys would leak into corpus entries and violate ADR-0002.
- **Type mapping stays stable.** `:loop` maps to `:ltype 0`; `:straight-line` and `:curve` map to `:ltype 1`. Alternative: expose the three graph classifications directly. Rejected because translators destructure `ltype` and `translator.lpy:10` depends on the existing `0`/`1` meaning.
- **Corpus normalization stays in `normalize2-lsign`.** It re-bases `:lineseq` to the origin and recomputes `:len`, `:width`, `:height` for saved corpus entries and `action-renormalize-corpus`. Alternative: let the converter emit all five keys. Rejected because ADR-0002 fixes the saved entry fields and the converter's primary output should stay minimal.
- **One entry-point name.** Callers use `image->wsign`; `image-to-wsign` is removed rather than aliased. Alternative: keep a compatibility alias. Rejected because every caller is in this repo and the old module is being retired.
- **New segmentation is accepted.** Graph traversal decides lsign count and cell order; test baselines assert the `{:ltype :lineseq :len}` contract, non-empty output for real skeletons, and empty output for blank skeletons. Alternative: force old counts and ordering. Rejected because it would negate the graph-based approach.
- **Closed traces bypass junction masking.** Before splitting at 8-connected junctions, any connected component whose cells all have exactly two orthogonal neighbours is emitted directly as a loop. Alternatives: switch junction detection to 4-connectivity or lower `min-length`. Rejected because both change real-glyph segmentation: 4-connectivity merged branches in `rol.png` and produced an empty wsign, while lowering `min-length` would emit ring fragments as separate lsigns.
- **Self-loop edges bypass graph traversal.** Edges whose start and end nodes match, including closed traces with no usable node, are converted directly to loop lsigns. Alternative: let networkx cycle detection handle self-loops. Rejected because graphs with a single node yield an empty path and therefore no lsign.
- **Stored data is untouched.** No corpus or reference regeneration. Alternative: regenerate references after the swap. Rejected because references are derived from stored corpus entries, whose cnums do not change.

## Risks / Trade-offs

- [Risk] Graph segmentation changes lsign counts and cell order on real glyphs → Mitigation: checker still renders one row per lsign; tests assert contract properties instead of old exact counts.
- [Risk] Extra keys leak into saved corpus entries through `checker/lsign-entry` → Mitigation: converter emits only `:ltype`, `:lineseq`, `:len`; `normalize2-lsign` is the only writer of `:width`/`:height`.
- [Risk] `:len` has two producers (graph path length and corpus normalization count) → Mitigation: `normalize2-lsign` recomputes `:len` on save, preserving the corpus meaning.
- [Risk] Removing `image-to-wsign` breaks any out-of-repo caller → Mitigation: all in-repo call sites are updated in the same change; this is a declared breaking change in the proposal.
- [Risk] `min-length` filtering makes some glyphs yield no signs → Mitigation: checker skip logic already handles an empty wsign, and blank-skeleton tests cover the boundary.
- [Risk] Mixed-provenance corpus entries remain from the old converter → Mitigation: ADR-0002 format is preserved, and reference files are unchanged, so readers stay agnostic.

## Migration Plan

1. Replace `src/steno/converter.lpy` with the converter2 implementation, rename keys to `:ltype`/`:lineseq`, keep `:len`, and port `normalize2-lsign`.
2. Delete `src/steno/converter2.lpy`; update `core.lpy`, `corpus.lpy`, `checker.lpy`, and `dev/converter.lpy` to require `steno.converter` and call `image->wsign`.
3. Replace `test/steno/converter_test.lpy` with the renamed converter2 suite; update `imageprocessor_test.lpy` and `web_checker_test.lpy` baselines.
4. Run `bb format`, `bb kondo`, and `bb test`; verify no source file requires `steno.converter2` or calls `image-to-wsign`.
5. Commit all planning artifacts to `main` before starting apply, per the OpenSpec git-discipline gate.
6. Rollback by reverting the implementation commit. No data migration exists, so corpus and reference files need no restoration.

## Open Questions

None. No in-force ADR needs supersession; ADR-0002 and ADR-0003 remain valid, and ADR-0001 is already superseded by ADR-0003.
