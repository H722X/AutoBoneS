import os
import sys

CURRENT_DIR = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.abspath(os.path.join(CURRENT_DIR, "src"))
if SRC_DIR not in sys.path:
    sys.path.insert(0, SRC_DIR)

sys.modules.pop("autobones.collision_sets", None)
autobones_pkg = sys.modules.get("autobones")
if autobones_pkg is not None and hasattr(autobones_pkg, "collision_sets"):
    delattr(autobones_pkg, "collision_sets")
import autobones.collision_sets as collision_sets


def add_capsule(name="", radius=8.0):
    return collision_sets.add_capsule_from_selection(name, radius)


def delete(name):
    return collision_sets.delete_body_collider(name)



def toggle_enabled(name):
    return collision_sets.toggle_body_collider_enabled(name)


def set_selected_enabled(enabled):
    return collision_sets.set_selected_body_colliders_enabled(enabled)


def toggle_selected_enabled():
    return collision_sets.toggle_selected_body_colliders_enabled()

def clear_all():
    return collision_sets.clear_body_colliders()


def select_nodes(name):
    return collision_sets.select_body_collider_nodes(name)


def update_visuals(name=""):
    return collision_sets.update_capsule_visuals(name)


def show_visuals(name=""):
    return collision_sets.set_capsule_visuals_visible(True, name)


def hide_visuals(name=""):
    return collision_sets.set_capsule_visuals_visible(False, name)


def auto_body(body_radius=3.0, limb_radius=1.0, clear_existing=False, taper_enabled=True):
    return collision_sets.auto_create_body_capsules(body_radius, limb_radius, clear_existing, taper_enabled)


def set_radius(radius, name=""):
    return collision_sets.set_body_collider_radius(radius, name)


def set_radii(body_radius=3.0, limb_radius=1.0, name="", taper_enabled=True):
    return collision_sets.set_body_collider_radii_by_segment(body_radius, limb_radius, name, taper_enabled)



def set_endpoint_radii(name, start_radius, end_radius):
    return collision_sets.set_body_collider_endpoint_radii(name, start_radius, end_radius)


def set_selected_joint_radius(radius):
    return collision_sets.set_selected_body_joint_radius(radius)


def adjust_selected_joint_radius(delta):
    return collision_sets.adjust_selected_body_joint_radius(delta)


def begin_joint_edit():
    return collision_sets.begin_joint_position_edit()


def end_joint_edit():
    return collision_sets.end_joint_position_edit()


def set_ribbon(thickness=0.5, half_width=0.0, samples=1, axis=0, iterations=None):
    return collision_sets.set_ribbon_collision_params(thickness, half_width, samples, axis, iterations)


def preview_ribbon(thickness=0.5, half_width=0.0, samples=3, axis=0):
    return collision_sets.preview_ribbon_collision_range(thickness, half_width, samples, axis)


def clear_ribbon_preview():
    return collision_sets.clear_ribbon_collision_preview()


def save_body_preset(name="Default"):
    return collision_sets.save_auto_body_preset(name)


def delete_body_preset(name):
    return collision_sets.delete_auto_body_preset(name)


def load_body_preset(name="Default"):
    return collision_sets.load_auto_body_preset(name)


def write_preset_names_ms(path):
    return collision_sets.write_preset_names_ms(path)


def write_names_ms(path):
    return collision_sets.write_names_ms(path)


def write_collision_settings_ms(path):
    return collision_sets.write_collision_settings_ms(path)
