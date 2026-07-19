import importlib
import io
import os
import sys

CURRENT_DIR = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.abspath(os.path.join(CURRENT_DIR, "src"))
if SRC_DIR not in sys.path:
    sys.path.insert(0, SRC_DIR)

from autobones import selection_sets
from autobones import animation_sets

try:
    text_type = unicode
except NameError:
    text_type = str


def _text(value):
    if isinstance(value, text_type):
        return value
    try:
        return value.decode("utf-8")
    except (AttributeError, UnicodeDecodeError):
        return text_type(value)

try:
    _reload_module = importlib.reload
except AttributeError:
    try:
        _reload_module = reload
    except NameError:
        _reload_module = None

if _reload_module is not None:
    selection_sets = _reload_module(selection_sets)
    animation_sets = _reload_module(animation_sets)


def save(name=""):
    return selection_sets.save_current_selection_set(name)


def names():
    return selection_sets.list_selection_sets()


def select_roots(name):
    return selection_sets.select_set_roots(name)


def select_nodes(name):
    return selection_sets.select_set_nodes(name)


def paste_world(name, selected_only=False):
    return selection_sets.paste_set_pose(name, mode="world", selected_only=selected_only)


def paste_local(name, selected_only=False):
    return selection_sets.paste_set_pose(name, mode="local", selected_only=selected_only)


def delete(name):
    return selection_sets.delete_selection_set(name)


def pose_preset_names():
    return selection_sets.list_pose_presets()


def save_pose_preset(name):
    return selection_sets.save_pose_preset(name)


def load_pose_preset(name):
    return selection_sets.load_pose_preset(name)


def delete_pose_preset(name):
    return selection_sets.delete_pose_preset(name)


def animation_range():
    return animation_sets.scene_range()


def save_animation(name, start, end, sample_mode="every_frame", use_scene_range=False):
    if use_scene_range:
        start, end = animation_sets.scene_range()
    return animation_sets.save(name, start, end, sample_mode)


def animation_names():
    return animation_sets.names()


def select_animation_nodes(name):
    return animation_sets.select_nodes(name)


def paste_animation_world(name, time_mode="original", selected_only=False,
                          paste_position=True, paste_rotation=True, paste_scale=True):
    return animation_sets.paste(name, "world", time_mode, selected_only,
                                paste_position, paste_rotation, paste_scale)


def paste_animation_local(name, time_mode="original", selected_only=False,
                          paste_position=True, paste_rotation=True, paste_scale=True):
    return animation_sets.paste(name, "local", time_mode, selected_only,
                                paste_position, paste_rotation, paste_scale)


def delete_animation(name):
    return animation_sets.delete(name)


def animation_preset_names():
    return animation_sets.preset_names()


def save_animation_preset(name):
    return animation_sets.save_preset(name)


def load_animation_preset(name):
    return animation_sets.load_preset(name)


def delete_animation_preset(name):
    return animation_sets.delete_preset(name)


def _quote(value):
    value = _text(value)
    return u'"' + value.replace(u'\\', u'\\\\').replace(u'"', u'\\"') + u'"'


def _array(name, values):
    return u"global {} = #({})\n".format(_text(name), u",".join(_quote(value) for value in values))

def write_names_ms(path):
    values = names()
    with io.open(path, "w", encoding="utf-8") as handle:
        handle.write(_array("AutoBoneS_SelectSetNames", values))
    return values


def write_ui_data_ms(path):
    start, end = animation_range()
    with io.open(path, "w", encoding="utf-8") as handle:
        handle.write(_array("AutoBoneS_SelectSetNames", names()))
        handle.write(_array("AutoBoneS_PosePresetNames", pose_preset_names()))
        handle.write(_array("AutoBoneS_AnimationSetNames", animation_names()))
        handle.write(_array("AutoBoneS_AnimationPresetNames", animation_preset_names()))
        handle.write(u"global AutoBoneS_AnimationRangeStart = {}\n".format(start))
        handle.write(u"global AutoBoneS_AnimationRangeEnd = {}\n".format(end))
    return True
