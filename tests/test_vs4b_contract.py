"""VS-4b: kiểm tra tĩnh các file, không chạy Godot."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scripts/rice_spot.gd",
    "scripts/place_spot.gd",
    "scripts/notebook.gd",
    "scenes/test_room.tscn",
    "tests/test_vs4b.gd",
    "tests/test_vs4b_contract.py",
)


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def node_blocks(scene, header):
    return [block for block in scene.split("\n[") if block.startswith(header)]


class Vs4bContract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_room_nodes(self):
        scene = read("scenes/test_room.tscn")
        nodes = [
            ("RiceStand", "StaticBody3D", "."),
            ("RicePot", "StaticBody3D", "."),
            ("Rice", "MeshInstance3D", "Tray"),
            ("Chopsticks", "Node3D", "Tray"),
        ]
        nodes += [(f"DecorBowl{i}", "MeshInstance3D", "Tray") for i in range(1, 6)]
        for name, kind, parent in nodes:
            header = f'node name="{name}" type="{kind}" parent="{parent}"]'
            self.assertEqual(len(node_blocks(scene, header)), 1, name)

    def test_rice_pot_script(self):
        scene = read("scenes/test_room.tscn")
        pattern = r'\[ext_resource type="Script" path="res://scripts/rice_spot.gd" id="([^"]+)"\]'
        found = re.search(pattern, scene)
        self.assertIsNotNone(found)
        header = 'node name="RicePot" type="StaticBody3D" parent="."]'
        blocks = node_blocks(scene, header)
        self.assertEqual(len(blocks), 1)
        self.assertIn(f'script = ExtResource("{found.group(1)}")', blocks[0])

    def test_place_spot_api(self):
        script = read("scripts/place_spot.gd")
        for line in (
            "signal item_placed(item: Node3D)",
            "signal item_removed",
            "func get_item() -> Node3D:",
        ):
            self.assertIn(line, script)

    def test_notebook_event(self):
        self.assertIn('&"rice_sunk"', read("scripts/notebook.gd"))


if __name__ == "__main__":
    unittest.main()
