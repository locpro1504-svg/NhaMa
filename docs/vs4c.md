# VS-4c (L4a): phím F5 tải lại phòng, câu manh mối

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab.
- Code phải đạt `gdlint` và `gdformat` (gdtoolkit 4.8.0) trên MỌI file .gd, kể cả test: dòng tối đa 100 ký tự, mỗi file tối đa 20 hàm công khai (hàm phụ trợ đặt tên bắt đầu bằng _).
- Không sửa project.godot, player.gd, player.tscn. Không dùng file ảnh, âm thanh, mô hình ngoài.
- Giữ nguyên chữ ký mọi hàm đã có.
- `scripts/input_setup.gd` là script của node gốc "TestRoom" trong `scenes/test_room.tscn`.
- Test tự thêm phòng vào `root`, khi đó `current_scene` là null. Vì vậy KHÔNG được chỉ dùng `reload_current_scene()`.

## Phạm vi (chỉ trả về đúng 5 file này, mỗi file đầy đủ nội dung)
| File | Việc |
|---|---|
| scripts/input_setup.gd | Sửa: thêm hành động reload_room và tải lại phòng |
| scenes/test_room.tscn | Sửa: CHỈ đổi `note_text` của BowlNote |
| tests/test_vs3.gd | Sửa: CHỈ đổi chuỗi mong đợi của tờ giấy BowlNote |
| tests/test_vs4c.gd | Mới |
| tests/test_vs4c_contract.py | Mới |

Không làm: giếng, âm thanh, lưu game, menu, nút trên màn hình. Không sửa file test cũ nào khác. Test cũ phải vẫn đạt.

## Hợp đồng kỹ thuật

### Phím F5 (scripts/input_setup.gd)
- Thêm `&"reload_room": KEY_F5` vào KEY_BINDINGS, đăng ký giống các hành động khác.
- Nhấn reload_room thì tải lại cả phòng, CHỈ khi `OS.is_debug_build()` là true. Bản phát hành nhấn F5 không có gì xảy ra.
- Giữ phím không lặp (bỏ qua sự kiện echo), kể cả sau khi phòng mới đã được nạp.
- Dùng được ở mọi trạng thái: đang đọc giấy, mở sổ, vá ảnh, lật bát, đang cầm bát, đã thả chuột.
- Thêm hàm công khai `reload_room() -> void`. Việc thay phòng phải trì hoãn (không gỡ node ngay trong lúc đang xử lý input). Gọi nhiều lần trong cùng một khung hình chỉ tải một lần.
- Kết quả sau khi tải lại:
  - Phòng mới được tạo từ `scene_file_path` của phòng cũ, cùng node cha, cùng vị trí trong cha, tên vẫn là "TestRoom".
  - Phòng cũ được gỡ và giải phóng. Không còn hai phòng.
  - Nếu phòng cũ là `current_scene` thì phòng mới thành `current_scene`; nếu không thì `current_scene` giữ nguyên.
  - Mỗi hành động trong InputMap vẫn chỉ có đúng một sự kiện phím.
- Lưu ý: sau `remove_child`, `get_tree()` của node cũ trả về null; lấy tham chiếu SceneTree trước.

### Tờ giấy (scenes/test_room.tscn)
`note_text` của BowlNote đổi thành đúng chuỗi sau, trên một dòng:

"Bát thằng Út sứt một miếng, đáy có con cá. Tôi cất rồi. Đừng ai dọn nó ra mâm nữa. Chỗ cất ướt quanh năm."

Dòng ghi trong sổ tay giữ nguyên (không sửa notebook.gd).

### tests/test_vs3.gd
Chỉ thêm câu "Chỗ cất ướt quanh năm." vào chuỗi mong đợi (NOTE_BOWL), tách hằng nếu cần để không quá 100 ký tự. Không đổi số ca, không đổi khẳng định nào khác.

## Yêu cầu cho tests/test_vs4c.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca một dòng "ok" hoặc "FAIL". Nạp lại phòng trước mỗi nhóm ca. Tối đa khoảng 300 dòng.
- Tải lại bằng cách gửi phím F5 thật (InputEventKey), không gọi `reload_room()`, trừ ca số 6. Sau mỗi lần tải lại, lấy lại mọi tham chiếu từ `root.get_node("TestRoom")`.
- Thay đổi trạng thái bằng cách ngắm rồi gọi player.try_interact() hoặc gửi phím thật; không gọi interact() của vật.
- Chạy được ở headless và có cửa sổ.
- Các ca bắt buộc:
  1. reload_room có đúng một sự kiện, physical_keycode là KEY_F5, cả trước và sau khi tải lại.
  2. Đọc BowlNote: đúng nguyên chuỗi mới; dòng trong sổ tay như cũ.
  3. Đổi trạng thái (mở rương, đọc giấy cho sổ có dòng, khóa một mảnh ảnh, đi khỏi chỗ đứng, cầm một bát), rồi F5: là node phòng khác, chỉ có một phòng, phòng cũ đã giải phóng; tay trống; bát về chỗ cũ; rương đóng; sổ chỉ còn việc ban đầu và không có dòng đã thấy; mảnh ảnh về chỗ đầu và chưa khóa; vị trí, hướng đứng như lúc mới nạp.
  4. F5 khi đang đọc giấy, đang mở sổ, đang vá ảnh, đang lật bát: phòng mới không ở trạng thái đó.
  5. Giữ F5 (gửi thêm nhiều sự kiện echo qua lúc phòng đổi): chỉ tải một lần. Nhả ra rồi nhấn lại thì tải tiếp.
  6. Gọi `reload_room()` hai lần liền trong một khung hình: chỉ tải một lần.
  7. Đặt `current_scene` là phòng rồi F5: `current_scene` là phòng mới. Khi `current_scene` là null thì sau F5 vẫn null. Trả `current_scene` về null sau ca này.

## Yêu cầu cho tests/test_vs4c_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: năm file tồn tại; input_setup.gd có `&"reload_room": KEY_F5`, `OS.is_debug_build()` và `func reload_room() -> void:`; khối node BowlNote trong test_room.tscn chứa đúng chuỗi mới.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. F5 đưa bát, rương, ảnh, sổ tay, vị trí đứng về ban đầu, kể cả khi đang đọc giấy, mở sổ, vá ảnh hoặc lật bát.
3. Giữ F5 chỉ tải lại một lần.
4. Tờ giấy BowlNote có thêm câu cuối; dòng trong sổ tay không đổi.
5. F5 chỉ chạy ở bản đang phát triển (kiểm bằng đọc code).
6. P5 đạt cả ba lớp, gồm mọi test cũ.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 4.
