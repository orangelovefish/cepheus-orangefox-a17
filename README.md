# cepheus-orangefox-a17

OrangeFox Recovery CI for **Xiaomi Mi 9 (cepheus)** targeting the PixelOS **Android 17**
retrofit-dynamic-partition ROM.

- Recovery partition: **67,108,864 B (64 MiB)** — hard-asserted by CI
- Plan A base: OrangeFox **fox_12.1** (official legacy route) + `JoK3rLeE/twrp_cepheus@ofox_12.1-legacy`
- Workflow: `.github/workflows/ofox-cepheus.yml` (manual dispatch, `validate` / `build`)
- Secrets: none. Publishing uses the built-in `GITHUB_TOKEN`.

## Modes
| mode | what it does | typical time |
|---|---|---|
| `validate` | free-disk check, sync sources, clone device tree, `lunch twrp_cepheus-eng`, assert `TARGET_DEVICE=cepheus` / `BOARD_RECOVERYIMAGE_PARTITION_SIZE=67108864` / fstab is retrofit+`wrappedkey_v0` | ~30-50 min |
| `build` | the above + `mka adbd recoveryimage`, artifact assertions (`ANDROID!`, `<= 67108864`), `OrangeFox-*.zip`, `SHA256SUMS.txt`, GitHub Release | 1.5-5 h |

## Inputs
- `mode`: `validate` (default) | `build`
- `fox_branch`: `12.1` (default) | `14.1` | `16.0`
- `device_tree_branch`: default `ofox_12.1-legacy`
- `patch_cust`: `0` (default) | `1` — adds `cust` to `BOARD_SUPER_PARTITION_BLOCK_DEVICES`
  (the A17 ROM uses `system vendor cust`, 6 GiB total)

## Notes
- No `sleep` polling: dispatch, note the run id, stop.
- `recovery.img` must keep the FTS (`ST_FTS_V521`) capable prebuilt kernel; if touch breaks,
  swap `prebuilt/Image.gz-dtb` for a build from the A17 kernel tree.
