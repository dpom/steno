## Why

The application currently carries two converters: the line-based `steno.converter` used by the CLI, corpus, and checker, and the newer graph-based `steno.converter2` used only by development helpers. Keeping both duplicates conversion logic and leaves the application on the older implementation. Now that converter2 can emit the established lsign keys plus `:len`, it can replace the old converter without changing the stored corpus format.

## What Changes

- Replace the contents of `src/steno/converter.lpy` with the graph-based implementation from `src/steno/converter2.lpy`, then delete `src/steno/converter2.lpy`.
- Rename converter2's output keys: `:type` becomes `:ltype`, `:lseq` becomes `:lineseq`, and `:len` is kept. Drop `:start` and `:end`, so an lsign is `{:ltype :lineseq :len}`.
- Keep the type mapping from `normalize-wsign`: `:loop` becomes `:ltype 0`, `:straight-line` and `:curve` become `:ltype 1`.
- Keep `normalize2-lsign` with its origin re-basing and `:len`, `:width`, `:height` fields for corpus saving and corpus renormalization.
- **BREAKING**: remove `image-to-wsign`; `core.lpy`, `corpus.lpy`, `checker.lpy`, and `dev/converter.lpy` call `image->wsign` from `steno.converter` instead.
- Replace `test/steno/converter_test.lpy` with the converter2 suite renamed to `converter_test.lpy`; update `imageprocessor_test.lpy` and `web_checker_test.lpy` baselines to assert the lsign contract rather than old exact counts.
- Accept the graph pipeline's segmentation and cell ordering on real glyphs; no stored corpus or reference files are regenerated.

## Capabilities

### New Capabilities
- `image-to-numeric-conversion`: Graph-based skeleton-to-wsign conversion producing `{:ltype :lineseq :len}` lsigns, with `:loop` mapped to ltype 0, other segments to ltype 1, and empty output for blank skeletons.

### Modified Capabilities

## Impact

- Source: `src/steno/converter.lpy` (replaced), `src/steno/converter2.lpy` (deleted), `src/steno/core.lpy`, `src/steno/corpus.lpy`, `src/steno/checker.lpy`, `dev/converter.lpy`, and `src/steno/spec.lpy` entity documentation.
- Tests: `test/steno/converter_test.lpy` (replaced), `test/steno/converter2_test.lpy` (renamed), `test/steno/imageprocessor_test.lpy`, `test/steno/web_checker_test.lpy`.
- Data: no changes to the 239 corpus EDN files or `resources/{freq,diff,knn}-references.edn`; ADR-0002's saved corpus fields remain valid.
- Dependencies: no new dependencies; `networkx`, `scipy`, and `statistics` are already declared in `pyproject.toml`.
- Documentation: `Notebook.org` remains a historical REPL journal and is not rewritten.
