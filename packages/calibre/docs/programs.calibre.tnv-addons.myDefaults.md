Applies personal defaults to `programs.calibre`. When enabled, it sets:

- `programs.calibre.package` to the wrapped calibre from `packages.calibre`. On first launch the wrapper installs the DeDRM and Obok DeDRM plugins.
- `xdg.configFile."calibre/tweaks.json"` (title and series sorting).
- `xdg.configFile."calibre/save_to_disk.py.json"` (save-to-disk template and options).
