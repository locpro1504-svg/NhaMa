"""VS-0: kiểm tra tĩnh các file, không chạy Godot."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


class Vs0Contract(unittest.TestCase):
    def test_scene_uses_input_script(self):
        self.assertIn('path="res://scripts/input_setup.gd"', read("scenes/test_room.tscn"))

    def test_scene_has_floor_and_walls(self):
        scene = read("scenes/test_room.tscn")
        for name in ("Floor", "WallNorth", "WallSouth", "WallEast", "WallWest"):
            self.assertIn(f'[node name="{name}" type="StaticBody3D"', scene)

    def test_script_declares_actions(self):
        script = read("scripts/input_setup.gd")
        for action in ("move_forward", "move_back", "move_left", "move_right", "sprint", "interact"):
            self.assertIn(f'&"{action}"', script)


if __name__ == "__main__":
    unittest.main()
