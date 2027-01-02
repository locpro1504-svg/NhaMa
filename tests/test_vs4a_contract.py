"""VS-4a: kiểm tra tĩnh các file, không chạy Godot."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scripts/bowl_view.gd",
    "scripts/pickup.gd",
    "scripts/player.gd",
    "scripts/input_setup.gd",
    "scenes/player.tscn",
    "scenes/test_room.tscn",
    "tests/test_vs4a.gd",
    "tests/test_vs4a_contract.py",
)


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def node_blocks(scene, header):
    return [block for block in scene.split("\n[") if block.startswith(header)]


class Vs4aContract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_room_nodes(self):
        scene = read("scenes/test_room.tscn")
        for name in ("BowlTrue", "BowlChest", "BowlCupboard", "BowlTrueStand", "Cupboard"):
            header = f'node name="{name}" type="StaticBody3D" parent="."]'
            self.assertEqual(len(node_blocks(scene, header)), 1, name)

    def test_player_scene(self):
        scene = read("scenes/player.tscn")
        pattern = r'\[ext_resource type="Script" path="res://scripts/bowl_view.gd" id="([^"]+)"\]'
        found = re.search(pattern, scene)
        self.assertIsNotNone(found)
        header = 'node name="InspectPoint" type="Node3D" parent="Head/Camera3D"]'
        blocks = node_blocks(scene, header)
        self.assertEqual(len(blocks), 1)
        self.assertIn(f'script = ExtResource("{found.group(1)}")', blocks[0])
        hint = 'node name="InspectHint" type="Label" parent="HUD"]'
        self.assertEqual(len(node_blocks(scene, hint)), 1)

    def test_input_has_inspect(self):
        self.assertIn('&"inspect": KEY_R', read("scripts/input_setup.gd"))

    def test_player_public_api(self):
        script = read("scripts/player.gd")
        for signature in (
            "func start_inspect() -> void:",
            "func stop_inspect() -> void:",
            "func is_inspecting() -> bool:",
        ):
            self.assertIn(signature, script)

    def test_pickup_traits(self):
        script = read("scripts/pickup.gd")
        self.assertIn("@export var chipped := false", script)
        self.assertIn("@export var has_fish := false", script)


if __name__ == "__main__":
    unittest.main()
