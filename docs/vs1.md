# VS-1: đi lại góc nhìn thứ nhất

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab, đạt gdlint và gdformat.
- project.godot không khai báo main scene, autoload hay InputMap. Không sửa file này.
- scripts/input_setup.gd gắn ở node gốc của scenes/test_room.tscn, đăng ký move_forward, move_back, move_left, move_right, sprint, interact trong _ready().
- Node con chạy _ready() trước node cha, nên player không được dùng các action này trong _ready().
- Sàn có mặt trên ở y = 0. Mặt trong bốn tường ở x = ±5 và z = ±5.

## Phạm vi (chỉ trả về đúng 5 file này)
| File | Việc |
|---|---|
| scenes/player.tscn | Mới, dạng text |
| scripts/player.gd | Mới |
| scenes/test_room.tscn | Sửa: đặt instance Player, bỏ Camera3D cố định |
| tests/test_vs1.gd | Mới |
| tests/test_vs1_contract.py | Mới |

Không làm: tương tác (phím E), câu đố, quỷ, thể lực, nhảy, cúi, lắc đầu, đèn pin, âm thanh, menu, đồ họa.
Không sửa: project.godot, scripts/input_setup.gd, hai test VS-0.

## Hợp đồng kỹ thuật
- scenes/player.tscn: node gốc "Player" (CharacterBody3D) gắn scripts/player.gd; gốc nằm ở chân nhân vật.
  - Con "CollisionShape3D": CapsuleShape3D bán kính 0.35, cao 1.8, tâm ở y = 0.9.
  - Con "Head" (Node3D) ở y = 1.6; con của Head là "Camera3D" với current = true.
- scenes/test_room.tscn: node "Player" là con trực tiếp của "TestRoom", vị trí (0, 0, 3), nhìn về -Z. Giữ nguyên tên và va chạm của Floor, WallNorth, WallSouth, WallEast, WallWest, đèn và input_setup.gd.
- scripts/player.gd có các biến @export: walk_speed = 3.0, sprint_speed = 5.0, mouse_sensitivity = 0.002 (radian trên mỗi pixel), pitch_limit_degrees = 89.0.
- Có hàm công khai apply_mouse_look(relative: Vector2) -> void:
  - relative.x > 0 làm quay sang phải (xoay Player quanh trục Y).
  - relative.y > 0 làm nhìn xuống (xoay Head quanh trục X, kẹp trong ±pitch_limit_degrees).
- Di chuyển trong _physics_process bằng move_and_slide(), theo hướng Player đang quay. Đi chéo không nhanh hơn đi thẳng. Giữ sprint thì dùng sprint_speed.
- Trọng lực lấy từ ProjectSettings khi không đứng trên sàn.
- Khi chạy game, chuột bị giữ (MOUSE_MODE_CAPTURED). Esc (ui_cancel) thả chuột, bấm chuột trái giữ lại. Chỉ xoay theo chuột khi đang giữ.

## Yêu cầu cho tests/test_vs1.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều phải gọi quit.
- Giả lập phím bằng Input.action_press / action_release, chờ physics_frame, nhả hết action sau mỗi ca. Mỗi ca bắt đầu từ vị trí và góc quay biết trước.
- Không được gọi quit(0) khi chưa chạy đủ các ca. Không nới sai số để qua ca.
- Các ca bắt buộc, mỗi ca in một dòng "ok" hoặc "FAIL":
  1. Player là CharacterBody3D, camera hiện hành là camera của Player.
  2. Đứng yên: không trôi, không rơi xuyên sàn.
  3. W, S, A, D đi đúng bốn hướng.
  4. Đi bộ khoảng 3.0 m/s, giữ sprint khoảng 5.0 m/s (sai số 10%).
  5. Đi chéo không nhanh hơn đi thẳng.
  6. Sau khi quay 90 độ, W đi theo hướng mới.
  7. Chạy nhanh đủ lâu vào từng tường trong bốn tường: |x| và |z| không vượt 4.70 và nhân vật có chạm tới gần tường (ít nhất 4.5).
  8. apply_mouse_look: đúng chiều ngang, dọc; góc ngẩng và cúi bị kẹp.

## Yêu cầu cho tests/test_vs1_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: năm file tồn tại đúng chỗ; test_room.tscn dùng res://scenes/player.tscn; player.tscn gắn res://scripts/player.gd; test_room.tscn không còn node Camera3D riêng; player.gd khai báo bốn biến @export và apply_mouse_look.

## Các test VS-0 vẫn phải đạt
tests/test_vs0.gd và tests/test_vs0_contract.py chạy chung với test VS-1.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. WASD di chuyển theo hướng nhìn; giữ Shift thì chạy nhanh hơn.
3. Chuột nhìn ngang và dọc, góc dọc bị giới hạn; Esc thả chuột, bấm chuột trái giữ lại.
4. Không đi xuyên tường, không rơi xuyên sàn, trượt dọc tường khi đi xiên.
5. Camera ở tầm mắt và đi theo người chơi.
6. P5 đạt cả ba lớp, gồm cả test VS-0.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
