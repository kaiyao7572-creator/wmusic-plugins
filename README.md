# wmusic plugin catalog

This repository is the list wmusic reads when you press **Browse plugins** or
**Browse import plugins**. It is just JSON plus the hashes of the files it
points at; the plugins themselves are built, hosted and supported by their
authors.

The catalog URL wmusic uses is its `plugin_catalog_url` setting, by default:

```
https://raw.githubusercontent.com/kaiyao7572-creator/wmusic-plugins/main/catalog.json
```

## Format

```json
{
  "version": 1,
  "plugins": [
    {
      "id": "spotify-import",
      "name": "Spotify import",
      "author": "Kai",
      "description": "One or two sentences shown in the list.",
      "version": "1.1.0",
      "abilities": ["library"],
      "url": "https://example.com/spotify-import.wmplug",
      "mirrors": ["https://example.org/spotify-import.wmplug"],
      "sha256": "<64 lowercase hex characters>",
      "size": 99471,
      "homepage": "https://example.com/spotify-import"
    }
  ]
}
```

- `id` is the plugin's manifest id and must stay stable across versions.
- `abilities` is a subset of `metadata`, `audio`, `lyrics`, `scrobble`,
  `library`.
- `url` must be `https://` and end in `.wmplug`; `sha256` and `size` must match
  that exact file, or wmusic refuses the download.
- `mirrors` is optional: up to three more `https://` places with the same file.
  Ebb tries them when `url` fails. Ebb 0.3.6 and older use only `url`.
- Packages of this list are in `packages/`, on the same host as the list: who
  can read the list can also get the plugin.
- `version` is the version inside the `.wmplug` manifest. wmusic shows
  **Update to vX** when the catalog has a newer one than the installed plugin.
- `homepage` is where a user can read about the plugin and its source.

## Adding a plugin

1. Build your `.wmplug` and upload it somewhere stable over HTTPS, for example a
   GitHub release asset.
2. Add an entry to `plugins` in `catalog.json` with its id, name, author,
   description, version, abilities, URL and homepage.
3. Run `tools/update.sh path/to/your-plugin.wmplug <id>` (or, with a single
   entry, no id). It writes the file's real SHA-256 and byte size into that
   entry; never fill them in by hand.
4. Commit and push the change. The file at `url` must not change afterwards: to
   ship a new version, upload a new file and point `url` and `version` at it.

Removing a plugin is deleting its entry. Existing installs keep working; the
entry only disappears from the browse list.

## Plugins are made by their authors

Every plugin here is written and published by the person named in its `author`
field, not by wmusic or this catalog. Being listed is not a review, an audit or
an endorsement. wmusic shows each plugin's abilities and requested capabilities
before install and asks for explicit consent; check what a plugin can access
(hosts it may call, storage, tools) before you install it, and only install
plugins whose author you are willing to trust with that access.
