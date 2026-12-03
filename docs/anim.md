# `rtxlib.anim`

Animation helpers.

| Function | Returns | Notes |
|---|---|---|
| `SequenceName(ent, seq)` | `string` | Cached lowercase `ent:GetSequenceName(seq)`; resets automatically if the entity's model changes (`seq` defaults to `ent:GetSequence()`) |
| `SequenceId(ent, name)` | `id` or `nil` | Cached `LookupSequence` per model |
