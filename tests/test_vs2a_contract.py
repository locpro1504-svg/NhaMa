"""VS-2a: kiểm tra tĩnh các file, không chạy Godot."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scenes/player.tscn",
    "scripts/player.gd",
    "scenes/test_room.tscn",
    "scripts/pickup.gd",
    "scripts/place_spot.gd",
    "scripts/note.gd",
    "scripts/chest.gd",
    "tests/test_vs2a.gd",
    "tests/test_vs2a_contract.py",
)
OBJECTS = {
    "Tray": "res://scripts/place_spot.gd",
    "Bowl": "res://scripts/pickup.gd",
    "Note": "res://scripts/note.gd",
    "Chest": "res://scripts/chest.gd",
}
SIGNATURES = (
    "func interact_target() -> Node:",
    "func try_interact() -> void:",
    "func get_held_item() -> Node3D:",
    "func is_reading() -> bool:",
    "func show_note(text: String) -> void:",
    "func close_note() -> void:",
)


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


class Vs2aContract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_room_objects_use_scripts(self):
        scene = read("scenes/test_room.tscn")
        pattern = r'\[ext_resource type="Script" path="([^"]+)" id="([^"]+)"\]'
        ids = {path: res_id for path, res_id in re.findall(pattern, scene)}
        blocks = scene.split("\n[")
        for name, path in OBJECTS.items():
            header = f'node name="{name}" type="StaticBody3D" parent="."]'
            found = [block for block in blocks if block.startswith(header)]
            self.assertEqual(len(found), 1, name)
            self.assertIn(path, ids)
            self.assertIn(f'script = ExtResource("{ids[path]}")', found[0], name)

    def test_player_scene_nodes(self):
        scene = read("scenes/player.tscn")
        for header in (
            'name="InteractRay" type="RayCast3D" parent="Head/Camera3D"',
            'name="HoldPoint" type="Node3D" parent="Head/Camera3D"',
            'name="HUD" type="CanvasLayer" parent="."',
        ):
            self.assertIn(f"[node {header}]", scene)

    def test_player_public_api(self):
        script = read("scripts/player.gd")
        for signature in SIGNATURES:
            self.assertIn(signature, script)


if __name__ == "__main__":
    unittest.main()
