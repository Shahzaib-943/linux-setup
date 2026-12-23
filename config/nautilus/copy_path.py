import gi
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, GObject, Nautilus


class CopyPath(GObject.GObject, Nautilus.MenuProvider):
    def _item(self, name, files):
        paths = [f.get_location().get_path() for f in files]
        paths = [p for p in paths if p]
        if not paths:
            return []
        item = Nautilus.MenuItem(name=name, label="Copy Path")
        item.connect("activate", self._copy, "\n".join(f'"{p}"' for p in paths))
        return [item]

    def _copy(self, _item, text):
        Gdk.Display.get_default().get_clipboard().set(text)

    def get_file_items(self, files):
        return self._item("CopyPath::file", files)

    def get_background_items(self, folder):
        return self._item("CopyPath::folder", [folder])
