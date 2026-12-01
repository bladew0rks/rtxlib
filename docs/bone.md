# `rtxlib.bone`

Safe bone matrix helpers and cached lookups.

In GMod, `GetBoneMatrix`/`CopyBoneMatrix` can return uninitialized matrices for bones skipped during a `BuildBonePositions` pass. `BONE.Copy` checks the `4, 4` field and returns `nil` when the bone wasn't built.

| Function | Returns | Notes |
|---|---|---|
| `Copy(ent, bone, out)` | `out` or `nil` | Copies bone matrix into `out` (`VMatrix`) |
| `Set(ent, bone, mat)` | `bool` | Sets bone matrix only if valid this setup |
| `Id(ent, name)` | `id` or `nil` | Cached `LookupBone` per model |
| `Children(ent, bone, stop)` | `{ id, ... }` | Cached descendant bone list per model, optionally stopping at `stop` |
| `ApplyDelta(ent, bone, mat, stop)` | `bool` | Moves `bone` to `mat` and applies the delta transform to all child bones |
