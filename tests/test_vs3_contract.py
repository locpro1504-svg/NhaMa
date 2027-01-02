"""VS-3: kiểm tra tĩnh các file, không chạy Godot."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scripts/notebook.gd",
    "scripts/player.gd",
    "scenes/player.tscn",
    "scripts/input_setup.gd",
    "scripts/note.gd",
    "scripts/photo.gd",
    "scripts/photo_ui.gd",
    "scenes/test_room.tscn",
    "tests/test_vs3.gd",
    "tests/test_vs3_contract.py",
)
SIGNATURES = {
    "scripts/notebook.gd": (
        "func record(event: StringName) -> void:",
        "func todo_entries() -> PackedStringArray:",
        "func seen_entries() -> PackedStringArray:",
    ),
    "scripts/player.gd": (
        "func open_notebook() -> void:",
        "func close_notebook() -> void:",
        "func is_notebook_open() -> bool:",
        "func record(event: StringName) -> void:",
    ),
    "scripts/photo_ui.gd": ("signal completed",),
}


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


class Vs3Contract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_player_scene_has_notebook(self):
        scene = read("scenes/player.tscn")
        pattern = r'\[ext_resource type="Script" path="res://scripts/notebook.gd" id="([^"]+)"\]'
        found = re.search(pattern, scene)
        self.assertIsNotNone(found)
        header = 'node name="NotebookPanel" type="Panel" parent="HUD"]'
        blocks = [block for block in scene.split("\n[") if block.startswith(header)]
        self.assertEqual(len(blocks), 1)
        self.assertIn(f'script = ExtResource("{found.group(1)}")', blocks[0])

    def test_input_has_notebook(self):
        self.assertIn('&"notebook": KEY_TAB', read("scripts/input_setup.gd"))

    def test_room_has_bowl_note(self):
        scene = read("scenes/test_room.tscn")
        header = 'node name="BowlNote" type="StaticBody3D" parent="."]'
        blocks = [block for block in scene.split("\n[") if block.startswith(header)]
        self.assertEqual(len(blocks), 1)
        self.assertIn('record_event = &"bowl_note_read"', blocks[0])

    def test_public_api(self):
        for rel, signatures in SIGNATURES.items():
            script = read(rel)
            for signature in signatures:
                self.assertIn(signature, script, rel)


if __name__ == "__main__":
    unittest.main()
