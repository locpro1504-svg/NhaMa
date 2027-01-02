"""VS-4c: kiểm tra tĩnh các file, không chạy Godot."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    "scripts/input_setup.gd",
    "scenes/test_room.tscn",
    "tests/test_vs3.gd",
    "tests/test_vs4c.gd",
    "tests/test_vs4c_contract.py",
)
NOTE = (
    "Bát thằng Út sứt một miếng, đáy có con cá. Tôi cất rồi. "
    "Đừng ai dọn nó ra mâm nữa. Chỗ cất ướt quanh năm."
)


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


class Vs4cContract(unittest.TestCase):
    def test_files_exist(self):
        for rel in FILES:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_input_script(self):
        script = read("scripts/input_setup.gd")
        for text in (
            '&"reload_room": KEY_F5',
            "OS.is_debug_build()",
            "func reload_room() -> void:",
        ):
            self.assertIn(text, script)

    def test_bowl_note_text(self):
        scene = read("scenes/test_room.tscn")
        header = 'node name="BowlNote" type="StaticBody3D" parent="."]'
        blocks = [block for block in scene.split("\n[") if block.startswith(header)]
        self.assertEqual(len(blocks), 1)
        self.assertIn(f'note_text = "{NOTE}"', blocks[0])


if __name__ == "__main__":
    unittest.main()
