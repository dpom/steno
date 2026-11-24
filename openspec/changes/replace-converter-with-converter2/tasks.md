## 1. Converter source migration

- [ ] 1.1 Replace `src/steno/converter.lpy` with the graph-based implementation, update its namespace to `steno.converter`, and delete `src/steno/converter2.lpy`.
- [ ] 1.2 Rename converter output keys from `:type`/`:lseq` to `:ltype`/`:lineseq`, keep `:len`, and remove `:start`/`:end` from emitted lsigns.
- [ ] 1.3 Port `normalize2-lsign` into the sole converter, preserving origin re-basing and the `:len`/`:width`/`:height` fields required by ADR-0002.
- [ ] 1.4 Update public docstrings for `image->wsign` and `normalize2-lsign` to describe the new lsign contract.

## 2. Call-site migration

- [ ] 2.1 Update `src/steno/corpus.lpy` to require `steno.converter` and call `image->wsign`.
- [ ] 2.2 Update `src/steno/checker.lpy` to require `steno.converter`, call `image->wsign`, and derive row starts without converter `:start` values.
- [ ] 2.3 Update `src/steno/core.lpy` so `normalize2-lsign` calls resolve to the sole converter.
- [ ] 2.4 Update `dev/converter.lpy` and `dev/show.lpy` to require `steno.converter` instead of `steno.converter2`.
- [ ] 2.5 Verify no source file references `steno.converter2` or calls `image-to-wsign`.

## 3. Test migration

- [ ] 3.1 Replace `test/steno/converter_test.lpy` with the renamed graph-based converter suite and retarget its namespace to `steno.converter`.
- [ ] 3.2 Cover closed loops, linear traces, traversal order, contract keys, blank or unusable input, and corpus normalization fields.
- [ ] 3.3 Update `test/steno/imageprocessor_test.lpy` and `test/steno/web_checker_test.lpy` baselines to assert the lsign contract instead of old exact counts.
- [ ] 3.4 Run `bb format`, `bb style`, `bb kondo`, and `bb test`, and confirm all pass.

## 4. Validation and handoff

- [ ] 4.1 Review the final diff to confirm corpus and reference EDN files are untouched and no new dependencies were added.
- [ ] 4.2 Run `openspec validate replace-converter-with-converter2 --type change --strict` before archive.
