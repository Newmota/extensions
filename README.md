# Newmota extensions

Berry extensions for [Newmota](https://github.com/Newmota/Newmota), kept as source.

## Layout

```text
ext/<id>/<id>.be      main file, manifest in its first line
ext/<id>/*            other members of the package (helpers, data)
ext/<id>/README.md    what it does, settings, required features
```

The main file starts with the manifest and the required features:

```berry
#@ extension:{"id":"clock","version":1,"api":1,"class":"Clock"}
#@ requires:USE_BERRY_PIXMAT
```

- `id` equals the folder and file name.
- `version` is an integer; raise it with every change.
- Every extension is packed into one file, `<id>.next`, also when it has only its main file, with
  `tools/newmota/ext_pack.py` from the Newmota repository.
- Settings are the map `persist.<id>_settings`, which the extension reads in `init()`. State that
  the extension saves itself goes into another `persist` entry.

## Download

Every push to `main` checks and packs all extensions and publishes them, with an `index.json`
(id, version, file, required features, size, sha256), as the release
[`latest`](https://github.com/Newmota/extensions/releases/tag/latest):
`https://github.com/Newmota/extensions/releases/download/latest/<file>`.

To build locally: `python3 tools/build.py <Newmota checkout>`, output in `dist/`.

To run the scripts in `tests/`: `python3 tools/test.py <Newmota checkout>`. It needs a C and a C++
compiler and builds a host Berry with the checkout's native `pixmat`.

## Install

Upload `<id>.next` to `/` with the file browser, then run `Ext start <id>` or restart. The
extension's README gives the command line for its settings, if it has any.

## Licence

GPLv3, see [LICENSE](LICENSE).
