# VS-4a (L2): bốn bát, cầm lên lật xem đáy

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab.
- Code phải đạt `gdlint` và `gdformat` (gdtoolkit 4.8.0) trên MỌI file .gd, kể cả test: dòng tối đa 100 ký tự, mỗi file tối đa 20 hàm công khai (hàm phụ trợ đặt tên bắt đầu bằng _). player.gd đang có 16 hàm công khai.
- Không sửa project.godot. Không dùng file ảnh, âm thanh, mô hình ngoài.
- scripts/input_setup.gd đăng ký action trong _ready() của node gốc TestRoom. Node con không được dùng các action này trong _ready().
- Giữ nguyên chữ ký mọi hàm đã có (test hợp đồng so chuỗi).

## Phạm vi (chỉ trả về đúng 8 file này)
| File | Việc |
|---|---|
| scripts/bowl_view.gd | Mới: đưa bát ra xem đáy rồi trả về |
| scripts/pickup.gd | Sửa: thêm đặc điểm của bát |
| scripts/player.gd | Sửa: bắt đầu, kết thúc xem bát, khóa điều khiển |
| scripts/input_setup.gd | Sửa: thêm action inspect = R |
| scenes/player.tscn | Sửa: thêm InspectPoint và HUD/InspectHint |
| scenes/test_room.tscn | Sửa: thêm ba bát, bệ, chạn; đánh dấu đặc điểm |
| tests/test_vs4a.gd | Mới |
| tests/test_vs4a_contract.py | Mới |

Không làm: ghi sổ tay, xét đúng sai bát, cơm, đũa, giếng, Sanity, quỷ, âm thanh, hoạt ảnh, sửa chest.gd, place_spot.gd, notebook.gd.
Không sửa file test cũ. Test cũ phải vẫn đạt.

## Hợp đồng kỹ thuật

### Bốn bát
- pickup.gd thêm `@export var chipped := false` và `@export var has_fish := false`.
- Bốn bát cùng cỡ, cùng màu, cùng cách dựng (MeshInstance3D và CollisionShape3D) như node "Bowl" hiện có. Gợi ý vẫn là "[E] Nhặt bát".

| Node | chipped | has_fish | Vị trí (x, y, z) |
|---|---|---|---|
| BowlTrue | true | true | (4.2, 0.7, -1.0) |
| Bowl (đã có, không dời) | true | false | (2.5, 0.7, 1.5) |
| BowlChest | false | true | (-2.28, 0.37, -2.5) |
| BowlCupboard | false | false | (-4.6, 0.8, -1.3) |

- Bát sứt có node con "Chip": khối nhỏ màu tối ở mép trên, quay về phía người chơi đi tới, nhìn thấy rõ từ tầm mắt. Bát không sứt không có node này.
- Bát có cá có node con "Fish": hình cá đơn giản (thân và đuôi, mesh dẹt màu tương phản) áp dưới đáy, thấp hơn đáy khoảng 2 mm. Bát không có cá thì đáy trơn, không có node này.
- "BowlTrueStand": StaticBody3D giống BowlStand (0.5 x 0.7 x 0.5), tâm (4.2, 0.35, -1.0).
- "Cupboard" (chạn bếp): StaticBody3D khối 0.5 x 0.8 x 0.8 (x, y, z), tâm (-4.6, 0.4, -1.3).
- BowlChest nằm chìm trong rương: rương đóng thì không nhìn thấy và không nhắm được; mở rồi thì thấy và nhặt được. Ca test cũ "no prompt after opening" (ngắm vào (-2.5, 0.3, -2.5)) phải vẫn không có mục tiêu.
- Không di chuyển vật đã có, không thêm Camera3D vào test_room.tscn.

### Xem đáy bát
- player.tscn có "Head/Camera3D/InspectPoint" (Node3D) gắn scripts/bowl_view.gd. bowl_view.gd giữ việc đặt bát vào tư thế xem và trả bát về HoldPoint.
- Khi xem: đáy bát (trục -Y của bát) quay về camera; tâm mesh bát nằm giữa màn hình, cách camera 0.3 đến 0.6 m.
- Thôi xem: bát về HoldPoint với transform như lúc mới nhặt.
- API thêm ở player.gd (đúng ba hàm công khai): start_inspect() -> void, stop_inspect() -> void, is_inspecting() -> bool. Trong lúc xem, get_held_item() vẫn trả về bát đó.
- Action "inspect" (R). Bấm R khi đang cầm bát thì xem; bấm R hoặc Esc thì thôi. Lần nhấn Esc đó không thả chuột. Giữ phím không lặp.
- Tay trống, đang đọc giấy, đang vá ảnh hoặc đang mở sổ thì R không làm gì.
- Khi đang xem: không đi được (vận tốc ngang 0, trọng lực vẫn tác dụng), apply_mouse_look không xoay, "Prompt" ẩn, E và try_interact() không làm gì, Tab không mở sổ, show_note() và start_patching() không làm gì, chuột trái không làm gì. Chế độ chuột không đổi.

### HUD
- "HUD/InspectHint" (Label, giữa cạnh dưới màn hình, mouse_filter = IGNORE).
- Đang cầm bát và không bận: "[R] Lật bát". Đang xem: "[R] Cất lại". Còn lại: ẩn.
- Không dùng "HUD/Prompt" cho gợi ý này.

## Yêu cầu cho tests/test_vs4a.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca một dòng "ok" hoặc "FAIL". Nạp lại phòng trước mỗi nhóm ca. Tối đa khoảng 350 dòng.
- Muốn nhìn vào vật thì đặt vị trí, góc quay của Player và Head rồi chờ physics_frame; không gán thẳng mục tiêu, không gọi interact() của vật.
- Các ca bắt buộc:
  1. Bốn bát: đúng chipped, has_fish, có hoặc không có node Chip, Fish.
  2. Nhìn vào từng bát trong tầm: đúng mục tiêu, đúng gợi ý, nhặt được.
  3. Rương đóng: không nhắm được BowlChest. Mở rương rồi: nhắm và nhặt được.
  4. Đặt được BowlTrue lên Tray rồi nhặt lại.
  5. Xem đáy: đáy quay về camera, đúng khoảng cách, giữa màn hình; thôi xem thì bát về HoldPoint. Đặt lên mâm sau khi xem thì bát nằm thẳng.
  6. Phím thật (Input.parse_input_event): R xem, R thôi, Esc thôi, giữ R không lặp. Ca thôi xem phải khẳng định đang xem trước đó.
  7. Khi xem: không đi, không xoay, E không tương tác, Tab không mở sổ. Thôi xem thì đi và xoay được.
  8. R không làm gì khi tay trống, khi đọc giấy, khi vá ảnh, khi mở sổ.
  9. InspectHint: đúng chữ và đúng lúc ẩn hiện.

## Yêu cầu cho tests/test_vs4a_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: tám file tồn tại; test_room.tscn có BowlTrue, BowlChest, BowlCupboard, BowlTrueStand, Cupboard; player.tscn có InspectPoint gắn bowl_view.gd và InspectHint; input_setup.gd có `&"inspect": KEY_R`; player.gd khai báo ba hàm mới; pickup.gd có hai biến mới.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. Bốn bát ở bốn chỗ đều nhặt được; bát trong rương chỉ lấy được sau khi mở rương.
3. Bát sứt nhìn ra được trên bệ; cá chỉ thấy khi lật đáy; đúng như bảng bốn bát.
4. R lật bát xem đáy, R hoặc Esc thôi xem mà chuột vẫn bị giữ.
5. Khi xem bát không đi, không nhìn quanh, không tương tác, không mở sổ được.
6. P5 đạt cả ba lớp, gồm test VS-0, VS-1, VS-2a, VS-2b, VS-3.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
