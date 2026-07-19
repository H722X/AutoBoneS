import os
import sys

PROJECT_ROOT = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(PROJECT_ROOT, "src")

if SRC_DIR not in sys.path:
    sys.path.insert(0, SRC_DIR)

for module_name in list(sys.modules.keys()):
    if module_name == "autobones" or module_name.startswith("autobones."):
        del sys.modules[module_name]

from autobones.entry import run_bake

run_bake()
