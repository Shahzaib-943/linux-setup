import gi
gi.require_version("Gdk", "4.0")
gi.require_version("GioUnix", "2.0")
gi.require_version("Gtk", "4.0")
from gi.repository import Gdk, Gio, GioUnix, GObject, Gtk, Nautilus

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


def open_in_vscode(locations):
    app = find_vscode()
    if app and locations:
        app.launch(locations, Gdk.Display.get_default().get_app_launch_context())


# ---------- the "." key ----------
# This isn't a normal app shortcut because those also fire while you type in a text box,
# so renaming something to "notes.txt" would open VS Code.
MODIFIERS = (Gdk.ModifierType.CONTROL_MASK | Gdk.ModifierType.ALT_MASK
             | Gdk.ModifierType.SUPER_MASK | Gdk.ModifierType.SHIFT_MASK)


def ancestor(widget, matches):
    while widget and not matches(widget):
        widget = widget.get_parent()
    return widget


def locations_for_key(focus):
    """What "." should open: the selected items, or the current folder if none are selected."""
    file_list = ancestor(focus, lambda w: isinstance(w, (Gtk.GridView, Gtk.ListView, Gtk.ColumnView)))
    slot = ancestor(focus, lambda w: w.__gtype__.name == "NautilusWindowSlot")
    if not slot:
        return []
    locations = []
    if file_list:
        model = file_list.get_model()
        selected = model.get_selection()
        for i in range(selected.get_size()):
            item = model.get_item(selected.get_nth(i))
            if isinstance(item, Gtk.TreeListRow):
                item = item.get_item()
            locations.append(item.get_property("file").get_location())
    if not locations:
        locations = [slot.get_property("location")]
    return [loc for loc in locations if loc and loc.get_path()]


def on_key(controller, keyval, _keycode, state):
    if keyval != Gdk.KEY_period or state & MODIFIERS:
        return False
    focus = controller.get_widget().get_focus()
    if not focus or isinstance(focus, Gtk.Editable):  # typing in a text box
        return False
    locations = locations_for_key(focus)
    if not locations or not find_vscode():
        return False
    open_in_vscode(locations)
    return True


def watch_window(_app, window):
    if window.__gtype__.name != "NautilusWindow":
        return
    controller = Gtk.EventControllerKey()
    # Capture: see the key before Files uses it to start a search.
    controller.set_propagation_phase(Gtk.PropagationPhase.CAPTURE)
    controller.connect("key-pressed", on_key)
    window.add_controller(controller)


class OpenInVSCode(GObject.GObject, Nautilus.MenuProvider):
    def __init__(self):
        super().__init__()
        app = Gio.Application.get_default()
        if isinstance(app, Gtk.Application):
            app.connect("window-added", watch_window)
            for window in app.get_windows():
                watch_window(app, window)

    def _item(self, name, files):
        locations = [f.get_location() for f in files]
        locations = [loc for loc in locations if loc.get_path()]
        if not locations or not find_vscode():
            return []
        item = Nautilus.MenuItem(name=name, label="Open in VS Code")
        item.connect("activate", self._open, locations)
        return [item]

    def _open(self, _item, locations):
        open_in_vscode(locations)

    def get_file_items(self, files):
        return self._item("OpenInVSCode::file", files)

    def get_background_items(self, folder):
        return self._item("OpenInVSCode::folder", [folder])
