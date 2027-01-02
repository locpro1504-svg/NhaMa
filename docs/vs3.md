# VS-3: sổ tay

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab.
- Code phải đạt `gdlint` và `gdformat` (gdtoolkit 4.8.0) trên MỌI file .gd, kể cả test: dòng tối đa 100 ký tự, mỗi file tối đa 20 hàm công khai (hàm phụ trợ đặt tên bắt đầu bằng _).
- Không sửa project.godot. Không dùng file ảnh, âm thanh, mô hình ngoài.
- scripts/input_setup.gd đăng ký action trong _ready() của node gốc TestRoom. Node con không được dùng các action này trong _ready().
- Đã có tương tác, đọc giấy, cầm bát (VS-2a) và vá ảnh (VS-2b).

## Phạm vi (chỉ trả về đúng 10 file này)
| File | Việc |
|---|---|
| scripts/notebook.gd | Mới: dữ liệu và hiển thị sổ |
| scripts/player.gd | Sửa: mở, đóng sổ, ghi sự kiện |
| scenes/player.tscn | Sửa: thêm HUD/NotebookPanel |
| scripts/input_setup.gd | Sửa: thêm action notebook = Tab |
| scripts/note.gd | Sửa: ghi sự kiện khi đọc |
| scripts/photo.gd | Sửa: ghi sự kiện khi vá xong |
| scripts/photo_ui.gd | Sửa: phát tín hiệu completed |
| scenes/test_room.tscn | Sửa: thêm tờ giấy manh mối |
| tests/test_vs3.gd | Mới |
| tests/test_vs3_contract.py | Mới |

Không làm: gõ chữ vào sổ, gạch việc đã xong, lật trang, thông báo "đã ghi", âm thanh, lưu game, bốn bát, cơm, giếng, Sanity, quỷ.
Không sửa file test cũ. Test cũ phải vẫn đạt.

## Hợp đồng kỹ thuật

### Sổ tay (scripts/notebook.gd)
- Gắn ở "HUD/NotebookPanel" (Panel, ẩn lúc đầu, neo giữa màn hình, khoảng 600 x 400) trong player.tscn.
- Có hai mục với tiêu đề "Việc cần làm" và "Điều đã thấy", chữ hiện trong hai Label "TodoText" và "SeenText", tự xuống dòng. Mọi Control có mouse_filter = IGNORE.
- API công khai: record(event: StringName) -> void, todo_entries() -> PackedStringArray, seen_entries() -> PackedStringArray.
- Dòng ghi theo thứ tự xảy ra. Sự kiện lạ hoặc đã ghi rồi thì bỏ qua.
- Khi mục "Điều đã thấy" trống, SeenText hiện "Chưa có gì." (seen_entries() vẫn rỗng).

### Nội dung (chép đúng từng chữ)
| Khi nào | Mục | Dòng ghi |
|---|---|---|
| Có sẵn từ đầu | Việc cần làm | Phục chế xong tấm ảnh rồi ra khỏi nhà. |
| Sự kiện bowl_note_read | Điều đã thấy | Tờ giấy ghi: bát của Út sứt một miếng, đáy có con cá. Có người đã cất nó đi. |
| Sự kiện bowl_note_read | Việc cần làm | Tìm cái bát sứt có con cá. |
| Sự kiện photo_done | Điều đã thấy | Ảnh đã vá đủ bốn mảnh. |

### Player (thêm, giữ nguyên API cũ)
- open_notebook(), close_notebook(), is_notebook_open() -> bool, record(event: StringName) -> void (chuyển cho sổ).
- Tab mở và đóng sổ. Esc cũng đóng, và lần nhấn đó không thả chuột. Giữ phím không lặp.
- Khi sổ mở: không đi được (vận tốc ngang 0, trọng lực vẫn tác dụng), không xoay nhìn, "Prompt" ẩn, E và try_interact() không làm gì, chuột trái không làm gì. Chế độ chuột không đổi khi mở hay đóng.
- Đang đọc giấy hoặc đang vá ảnh thì Tab không làm gì. Đang mở sổ thì show_note() và start_patching() không làm gì.
- Đang cầm bát vẫn mở sổ được, đóng xong vẫn cầm bát.

### Tờ giấy manh mối
- note.gd thêm `@export var record_event: StringName = &""`. Khi tương tác, nếu khác rỗng thì gọi player.record(record_event). Giữ nguyên note_text mặc định và node "Note" hiện có.
- Trong test_room.tscn thêm "BowlNoteStand" (StaticBody3D, khối 0.5 x 0.9 x 0.5, tâm x = 4.0, y = 0.45, z = 3.8) và "BowlNote" (cùng cỡ và cách dựng như "Note", đặt trên mặt bệ, gắn note.gd).
- BowlNote có record_event = &"bowl_note_read" và note_text: "Bát thằng Út sứt một miếng, đáy có con cá. Tôi cất rồi. Đừng ai dọn nó ra mâm nữa."
- Không di chuyển vật đã có, không thêm Camera3D.

### Vá ảnh
- photo_ui.gd thêm signal completed, phát đúng một lần khi mảnh thứ tư khóa.
- photo.gd nối tín hiệu đó để gọi player.record(&"photo_done"). Mở màn hình nhiều lần không được nối trùng.

## Yêu cầu cho tests/test_vs3.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca một dòng "ok" hoặc "FAIL". Nạp lại phòng trước mỗi nhóm ca.
- Ca đóng sổ phải khẳng định sổ đang mở trước khi đóng.
- Tối đa khoảng 350 dòng.
- Các ca bắt buộc:
  1. Lúc đầu sổ ẩn, có đúng một việc cần làm, chưa có điều đã thấy.
  2. Phím thật (Input.parse_input_event): Tab mở, Tab đóng, Esc đóng, giữ Tab không lặp.
  3. Khi mở: không đi, không xoay, gợi ý ẩn, E không tương tác. Đóng xong đi và xoay được.
  4. Đang đọc giấy, đang vá ảnh: Tab không mở sổ.
  5. Đọc BowlNote bằng try_interact(): hai dòng đúng chữ; đọc lần hai không thêm dòng. Đọc "Note" cũ không thêm dòng.
  6. Vá đủ bốn mảnh: có dòng photo_done đúng một lần, kể cả khi đã đóng mở màn hình trước đó.
  7. Sự kiện lạ không thêm dòng.

## Yêu cầu cho tests/test_vs3_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: mười file tồn tại; player.tscn có NotebookPanel gắn notebook.gd; input_setup.gd có "notebook"; test_room.tscn có BowlNote; các hàm công khai ở trên được khai báo.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. Tab mở và đóng sổ, Esc cũng đóng mà chuột vẫn bị giữ.
3. Khi sổ mở không đi, không nhìn quanh, không tương tác được.
4. Đọc tờ giấy manh mối thì sổ có thêm đúng hai dòng, không trùng khi đọc lại.
5. Vá xong ảnh thì sổ có thêm đúng một dòng.
6. P5 đạt cả ba lớp, gồm test VS-0, VS-1, VS-2a, VS-2b.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
