# SPDX-FileCopyrightText: 2026 Blender Authors
#
# SPDX-License-Identifier: GPL-2.0-or-later

"""
Check that the user interface was registered completely on startup.

This runs in background mode, it verifies registration only, not drawing::

   blender --background --factory-startup --python-exit-code 1 --python ci_validate_ui.py
"""

import os

import bpy

errors = []

# A single failing class stops `bl_ui.register()`, leaving every following module unregistered.
import bl_ui

for mod in bl_ui._modules_loaded:
    for cls in mod.classes:
        if not cls.is_registered:
            errors.append("class not registered: {:s}.{:s}".format(mod.__name__, cls.__name__))

for name in (
        "TOPBAR_HT_upper_bar",
        "TOPBAR_MT_editor_menus",
        "STATUSBAR_HT_header",
        "VIEW3D_HT_header",
        "VIEW3D_MT_editor_menus",
        "PROPERTIES_HT_header",
        "PROPERTIES_PT_navigation_bar",
        "OUTLINER_HT_header",
        "DOPESHEET_HT_header",
):
    if not hasattr(bpy.types, name):
        errors.append("missing UI type: {:s}".format(name))

# The key-maps name space and region types, an unknown one aborts loading the key configuration.
keyconfigs = bpy.context.window_manager.keyconfigs
keymap_dir = os.path.join(bpy.utils.system_resource('SCRIPTS'), "presets", "keyconfig", "keymap_data")
for filename in ("blender_default.py", "industry_compatible_data.py"):
    data = bpy.utils.execfile(os.path.join(keymap_dir, filename)).generate_keymaps()
    keyconfig = keyconfigs.new("ci_" + filename)
    for km_name, km_args, _km_content in data:
        try:
            keyconfig.keymaps.new(km_name, **km_args)
        except Exception as ex:
            errors.append("{:s}: key-map {!r}: {!s}".format(filename, km_name, ex))
    keyconfigs.remove(keyconfig)

# The default `startup.blend`.
if not bpy.data.workspaces:
    errors.append("startup file has no workspaces")
for workspace in bpy.data.workspaces:
    areas = [area.type for screen in workspace.screens for area in screen.areas]
    print("Workspace {!r}: {:s}".format(workspace.name, ", ".join(areas)))

if errors:
    raise SystemExit("UI validation failed:\n" + "\n".join(errors))
print("UI validation passed")
