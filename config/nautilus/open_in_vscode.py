import gi
gi.require_version("Gdk", "4.0")
gi.require_version("GioUnix", "2.0")
from gi.repository import Gdk, GioUnix, GObject, Nautilus

# apt, Flatpak and snap names for VS Code's app entry (older apt packages used code.desktop)
APP_IDS = (
    "com.microsoft.VSCode.desktop",
    "code.desktop",
    "com.visualstudio.code.desktop",
    "code_code.desktop",
)


def find_vscode():
    for app_id in APP_IDS:
        try:
            app = GioUnix.DesktopAppInfo.new(app_id)
        except TypeError:  # raised when the app entry doesn't exist
            app = None
        if app:
            return app
    return None


class OpenInVSCode(GObject.GObject, Nautilus.MenuProvider):
    def _item(self, name, files):
        locations = [f.get_location() for f in files]
        locations = [loc for loc in locations if loc.get_path()]
        if not locations or not find_vscode():
            return []
        item = Nautilus.MenuItem(name=name, label="Open in VS Code")
        item.connect("activate", self._open, locations)
        return [item]

    def _open(self, _item, locations):
        app = find_vscode()
        if app:
            app.launch(locations, Gdk.Display.get_default().get_app_launch_context())

    def get_file_items(self, files):
        return self._item("OpenInVSCode::file", files)

    def get_background_items(self, folder):
        return self._item("OpenInVSCode::folder", [folder])
