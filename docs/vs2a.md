# VS-2a: tương tác (nhặt, đặt, đọc, mở)

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab, đạt gdlint và gdformat.
- project.godot không khai báo main scene, autoload hay InputMap. Không sửa file này.
- scripts/input_setup.gd gắn ở node gốc của scenes/test_room.tscn, đăng ký các action, gồm interact = E, trong _ready(). Node con chạy _ready() trước node cha, nên không được dùng các action này trong _ready().
- VS-1 đã có scenes/player.tscn (Player, CollisionShape3D, Head, Head/Camera3D) và scripts/player.gd.
- Đồ vật dùng khối hộp, khối trụ dạng mesh tạm. Không dùng file ảnh, âm thanh hay mô hình ngoài.

## Phạm vi (chỉ trả về đúng 9 file này)
| File | Việc |
|---|---|
| scenes/player.tscn | Sửa: thêm tia nhìn, chỗ cầm đồ, HUD |
| scripts/player.gd | Sửa: tương tác, cầm đồ, khóa điều khiển |
| scenes/test_room.tscn | Sửa: thêm đồ vật |
| scripts/pickup.gd | Mới: vật nhặt được |
| scripts/place_spot.gd | Mới: chỗ đặt |
| scripts/note.gd | Mới: tờ giấy đọc được |
| scripts/chest.gd | Mới: rương mở được |
| tests/test_vs2a.gd | Mới |
| tests/test_vs2a_contract.py | Mới |

Không làm: túi đồ, sổ tay, đặt đồ ở chỗ tùy ý, ném đồ, đóng rương, vá ảnh, âm thanh, hoạt ảnh, lưu game, quỷ, câu đố, đồ họa.
Không sửa: project.godot, scripts/input_setup.gd và bốn file test của VS-0, VS-1.

## Hợp đồng kỹ thuật

### Player
- Head/Camera3D có con "InteractRay" (RayCast3D) hướng -Z, dài 2.0 m, và "HoldPoint" (Node3D) ở phía trước, thấp hơn và lệch phải so với tâm nhìn.
- Tia không được trúng chính Player. Vật cản nằm giữa camera và đồ vật phải chặn được tia.
- Player có con "HUD" (CanvasLayer), gồm "Crosshair" (chấm nhỏ giữa màn hình), "Prompt" (Label) và "NotePanel" (ẩn khi chưa đọc) chứa Label "NoteText". Các Control của HUD có mouse_filter = IGNORE.
- API công khai trong scripts/player.gd:
  - interact_target() -> Node: vật tương tác đang được nhìn trong tầm, hoặc null.
  - try_interact() -> void: đang đọc thì đóng giấy; không thì tương tác với vật đang nhìn.
  - get_held_item() -> Node3D: vật đang cầm, hoặc null.
  - is_reading() -> bool.
  - show_note(text: String) -> void và close_note() -> void.
- Phím: action "interact" gọi try_interact() một lần cho mỗi lần nhấn (không lặp khi giữ phím).
- Giữ nguyên bốn biến @export và apply_mouse_look(relative: Vector2) -> void của VS-1.

### Khi đang đọc
- Không đi được (vận tốc ngang bằng 0, trọng lực vẫn tác dụng) và apply_mouse_look không xoay gì.
- E hoặc Esc đóng giấy. Lần nhấn Esc đó không được thả chuột. Bấm chuột không làm gì.
- Đóng xong thì đi và nhìn lại bình thường. Không đọc thì Esc và chuột trái hoạt động như VS-1.

### Vật tương tác
- Mỗi vật là StaticBody3D, thuộc group "interactable", có:
  - prompt_text(player: Node) -> String: chuỗi gợi ý; chuỗi rỗng nghĩa là lúc này không tương tác được.
  - interact(player: Node) -> void.
- interact_target() trả về null khi prompt_text rỗng. "Prompt" hiện đúng chuỗi của vật đang nhìn, ẩn khi không có vật hoặc đang đọc.

| Node trong TestRoom | Script | Gợi ý | Hành vi |
|---|---|---|---|
| Bowl | pickup.gd | [E] Nhặt bát | Chỉ khi tay trống. Bát chuyển vào HoldPoint, tắt va chạm |
| Tray | place_spot.gd | [E] Đặt bát | Chỉ khi đang cầm bát và chỗ đặt trống. Bát chuyển về TestRoom, nằm ở Marker3D "Slot", bật lại va chạm |
| Note | note.gd | [E] Đọc | Mở NotePanel với nội dung trong biến @export note_text |
| Chest | chest.gd | [E] Mở rương | Xoay node con "Lid" quanh bản lề phía sau ít nhất 60 độ, mở ngay. Mở rồi thì không còn gợi ý |

- Bát đã đặt trên mâm nhặt lại được, sau đó mâm lại trống.
- Mỗi lần chỉ cầm một vật: đang cầm thì vật nhặt được khác không cho nhặt.
- chest.gd có hàm is_open() -> bool.
- note_text mặc định: "Tờ giấy thử. Nội dung thật sẽ viết sau."

### Vị trí trong scenes/test_room.tscn (x, z)
| Node | Vị trí | Ghi chú |
|---|---|---|
| Tray | (-2.5, 1.5) | Mâm trên bàn thấp, mặt cao khoảng 0.6 |
| BowlStand và Bowl | (2.5, 1.5) | Bệ cao khoảng 0.7, bát đặt trên |
| NoteStand và Note | (2.5, -2.0) | Bệ cao khoảng 0.9, giấy nằm trên |
| Chest | (-2.5, -2.5) | Mặt trước quay về +Z |

- Không phần va chạm nào rộng quá 1.0 m theo x hoặc z. Các vị trí này chừa đường cho test VS-1.
- Giữ nguyên Player, Floor, bốn tường, đèn và input_setup.gd. Không thêm Camera3D vào test_room.tscn.

## Yêu cầu cho tests/test_vs2a.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca in một dòng "ok" hoặc "FAIL". Ca không được phụ thuộc thứ tự ngoài ý muốn: nạp lại phòng hoặc đặt lại trạng thái trước mỗi nhóm ca.
- Muốn nhìn vào vật thì đặt vị trí, góc quay của Player và Head rồi chờ physics_frame; không gán thẳng mục tiêu và không gọi interact() của vật để thay cho try_interact().
- Các ca bắt buộc:
  1. Nhìn vào từng vật trong tầm: đúng mục tiêu, đúng chuỗi gợi ý (Tray kiểm tra khi đang cầm bát).
  2. Không có mục tiêu khi: đứng quá xa, nhìn đi chỗ khác, có vật cản chắn giữa.
  3. Tay trống nhìn Tray: không có gợi ý.
  4. Nhặt bát: get_held_item() đúng, bát theo camera, va chạm tắt.
  5. Đang cầm bát thì không nhặt được vật thứ hai (test tự thêm bản sao của Bowl).
  6. Đặt bát: đúng vị trí Slot, tay trống, va chạm bật; nhặt lại được.
  7. Đọc: NotePanel hiện đúng note_text; giữ W không di chuyển; apply_mouse_look không xoay; đóng được và đi lại được.
  8. Gửi sự kiện phím thật bằng Input.parse_input_event: E tương tác được và đóng được giấy; Esc đóng được giấy; giữ E không lặp.
  9. Rương: ban đầu đóng; mở thì is_open() đúng, Lid xoay ít nhất 60 độ; sau đó hết gợi ý.

## Yêu cầu cho tests/test_vs2a_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: chín file tồn tại; test_room.tscn có đủ Tray, Bowl, Note, Chest gắn đúng script; player.tscn có InteractRay, HoldPoint, HUD; player.gd khai báo các hàm công khai ở trên.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. Nhìn vào vật trong khoảng 2 m thì hiện gợi ý; ra xa hoặc nhìn đi chỗ khác thì mất.
3. Nhặt được bát, thấy bát trên tay, đặt được lên mâm và nhặt lại được.
4. Đọc được giấy; khi đọc không đi, không nhìn quanh được; E hoặc Esc đóng mà chuột vẫn bị giữ.
5. Mở được nắp rương.
6. P5 đạt cả ba lớp, gồm cả test VS-0 và VS-1.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
