"""VS-1: kiểm tra tĩnh các file, không chạy Godot."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scenes/player.tscn",
    "scripts/player.gd",
    "scenes/test_room.tscn",
    "tests/test_vs1.gd",
    "tests/test_vs1_contract.py",
)


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


class Vs1Contract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_room_uses_player_scene(self):
        scene = read("scenes/test_room.tscn")
        self.assertIn('path="res://scenes/player.tscn"', scene)
        self.assertIn('[node name="Player" parent="." instance=', scene)

    def test_player_scene_uses_script(self):
        self.assertIn('path="res://scripts/player.gd"', read("scenes/player.tscn"))

    def test_room_has_no_own_camera(self):
        self.assertNotIn('type="Camera3D"', read("scenes/test_room.tscn"))

    def test_script_interface(self):
        script = read("scripts/player.gd")
        for name in ("walk_speed", "sprint_speed", "mouse_sensitivity", "pitch_limit_degrees"):
            self.assertRegex(script, rf"@export var {name}\b")
        self.assertIn("func apply_mouse_look(relative: Vector2) -> void:", script)


if __name__ == "__main__":
    unittest.main()
