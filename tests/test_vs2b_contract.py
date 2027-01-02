"""VS-2b: kiểm tra tĩnh các file, không chạy Godot."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scripts/player.gd",
    "scenes/test_room.tscn",
    "scenes/photo_ui.tscn",
    "scripts/photo_ui.gd",
    "scripts/photo.gd",
    "tests/test_vs2b.gd",
    "tests/test_vs2b_contract.py",
)
SIGNATURES = {
    "scripts/player.gd": (
        "func start_patching(ui: CanvasLayer) -> void:",
        "func stop_patching() -> void:",
        "func is_patching() -> bool:",
    ),
    "scripts/photo.gd": (
        "func prompt_text(_player: Node) -> String:",
        "func interact(player: Node) -> void:",
    ),
    "scripts/photo_ui.gd": (
        "func open() -> void:",
        "func close() -> void:",
        "func begin_drag(point: Vector2) -> void:",
        "func drag_to(point: Vector2) -> void:",
        "func end_drag() -> void:",
        "func piece_position(index: int) -> Vector2:",
        "func is_locked(index: int) -> bool:",
        "func is_complete() -> bool:",
    ),
}


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def resource_id(scene, path):
    pattern = rf'\[ext_resource type="\w+" path="{re.escape(path)}" id="([^"]+)"\]'
    found = re.search(pattern, scene)
    return found.group(1) if found else None


def node_block(scene, header):
    found = [block for block in scene.split("\n[") if block.startswith(header)]
    return found[0] if len(found) == 1 else None


class Vs2bContract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_room_has_table_and_photo(self):
        scene = read("scenes/test_room.tscn")
        table = 'node name="PhotoTable" type="StaticBody3D" parent="."]'
        self.assertIsNotNone(node_block(scene, table))
        photo = node_block(scene, 'node name="Photo" type="StaticBody3D" parent="."]')
        self.assertIsNotNone(photo)
        script = resource_id(scene, "res://scripts/photo.gd")
        self.assertIsNotNone(script)
        self.assertIn(f'script = ExtResource("{script}")', photo)
        ui = resource_id(scene, "res://scenes/photo_ui.tscn")
        self.assertIsNotNone(ui)
        header = f'[node name="PatchUI" parent="Photo" instance=ExtResource("{ui}")]'
        self.assertIn(header, scene)

    def test_ui_scene(self):
        scene = read("scenes/photo_ui.tscn")
        self.assertIn('[node name="PatchUI" type="CanvasLayer"]', scene)
        self.assertIn('path="res://scripts/photo_ui.gd"', scene)
        self.assertIn('[node name="Board" type="Control" parent="."]', scene)
        self.assertIn('[node name="Message" type="Label" parent="Board"]', scene)

    def test_public_api(self):
        for rel, signatures in SIGNATURES.items():
            script = read(rel)
            for signature in signatures:
                self.assertIn(signature, script, rel)


if __name__ == "__main__":
    unittest.main()
