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
- An extension with one file can be installed as `/ext/<id>.be`. One with more files is packed
  into `/ext/<id>.next` with `tools/newmota/ext_pack.py` from the Newmota repository.

## Install

Upload `<id>.be` or `<id>.next` to `/ext/` with the file browser, then run `ExtStart <id>` or
restart. Settings go into `/ext/<id>.json`.

## Licence

GPLv3, see [LICENSE](LICENSE).
