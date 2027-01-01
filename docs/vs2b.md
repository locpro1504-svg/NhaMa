# VS-2b: vá ảnh đơn giản

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab.
- Code phải đạt `gdlint` và `gdformat` (gdtoolkit 4.8.0) trên MỌI file .gd, kể cả file test: dòng tối đa 100 ký tự, mỗi file tối đa 20 hàm công khai (hàm phụ trợ đặt tên bắt đầu bằng _).
- project.godot không khai báo main scene, autoload, InputMap hay chế độ co giãn cửa sổ. Không sửa file này.
- scripts/input_setup.gd đăng ký action (gồm interact = E) trong _ready() của node gốc TestRoom. Node con không được dùng các action này trong _ready().
- VS-2a đã có tương tác: vật là StaticBody3D thuộc group "interactable", có prompt_text(player) và interact(player). scripts/player.gd có interact_target(), try_interact(), đọc giấy và cầm bát.
- Đồ vật và mảnh ảnh vẽ bằng mesh, ColorRect hoặc Polygon2D tạm. Không dùng file ảnh, âm thanh hay mô hình ngoài.

## Phạm vi (chỉ trả về đúng 7 file này)
| File | Việc |
|---|---|
| scripts/player.gd | Sửa: trạng thái đang vá ảnh |
| scenes/test_room.tscn | Sửa: thêm bàn và tấm ảnh |
| scenes/photo_ui.tscn | Mới: màn hình vá |
| scripts/photo_ui.gd | Mới: kéo, hít, khóa mảnh |
| scripts/photo.gd | Mới: vật tương tác |
| tests/test_vs2b.gd | Mới |
| tests/test_vs2b_contract.py | Mới |

Không làm: xoay mảnh, ảnh thật, Út hiện rõ dần, Sanity, quỷ, sổ tay, âm thanh, hoạt ảnh, lưu game.
Không sửa: scenes/player.tscn, project.godot, scripts/input_setup.gd, các script khác của VS-2a và mọi file test cũ. Test cũ phải vẫn đạt.

## Hợp đồng kỹ thuật

### Trong scenes/test_room.tscn
- "PhotoTable": StaticBody3D, tâm tại x = -4.0, z = 3.8, mặt bàn cao khoảng 0.8.
- "Photo": StaticBody3D gắn scripts/photo.gd, nằm phẳng trên mặt bàn, khoảng 0.4 x 0.3, dày 0.02.
- Photo có node con "PatchUI" là instance của scenes/photo_ui.tscn.
- Cả hai chỉ dùng BoxShape3D, không rộng quá 1.0 m theo x hoặc z. Không di chuyển vật đã có, không thêm Camera3D.

### Photo
- prompt_text(player) trả về "[E] Vá ảnh"; trả về chuỗi rỗng khi ảnh đã vá xong.
- interact(player) mở màn hình vá bằng player.start_patching(PatchUI).

### Player (thêm, giữ nguyên mọi API cũ)
- start_patching(ui: CanvasLayer) -> void, stop_patching() -> void, is_patching() -> bool.
- Khi đang vá: không đi được (vận tốc ngang 0, trọng lực vẫn tác dụng), apply_mouse_look không xoay gì, "Prompt" ẩn, chuột trái không làm Player giữ lại chuột.
- E hoặc Esc đóng màn hình. try_interact() khi đang vá cũng đóng. Lần nhấn đó không mở lại ngay và Esc không làm gì thêm. Giữ phím không lặp.
- Mở: chuột chuyển sang MOUSE_MODE_VISIBLE. Đóng: MOUSE_MODE_CAPTURED. Chỉ đổi khi DisplayServer có FEATURE_MOUSE.
- Không vừa đọc giấy vừa vá ảnh. Bát đang cầm vẫn giữ nguyên.

### PatchUI (scenes/photo_ui.tscn, scripts/photo_ui.gd)
- Gốc là CanvasLayer, ẩn lúc đầu. Khi ẩn thì không xử lý input.
- Con "Board" (Control 800 x 400, neo giữa màn hình). Mọi toạ độ dưới đây là góc trên trái, tính trong Board.
- Khung 300 x 300 tại (40, 50). Bốn mảnh 150 x 150, chỉ số 0 đến 3, đích lần lượt (40, 50), (190, 50), (40, 200), (190, 200).
- Vị trí ban đầu cố định, không ngẫu nhiên: mảnh 0 (620, 230), mảnh 1 (450, 230), mảnh 2 (620, 50), mảnh 3 (450, 50).
- Bốn mảnh phải khác nhau rõ và ghép lại thành một hình đơn giản, ví dụ một hình tròn chia bốn trên nền màu.
- Thả mảnh cách đích của chính nó không quá 30 px thì hít vào đúng đích và khóa. Xa hơn hoặc trúng đích của mảnh khác thì nằm tại chỗ thả.
- Kéo giữ nguyên độ lệch từ con trỏ tới góc mảnh. Mảnh không ra ngoài Board. Mảnh đã khóa không kéo được. Khi chồng nhau, lấy mảnh trên cùng; mảnh đang kéo nằm trên cùng.
- API công khai: open(), close(), begin_drag(point: Vector2), drag_to(point: Vector2), end_drag(), piece_position(index: int) -> Vector2, is_locked(index: int) -> bool, is_complete() -> bool.
- Chuột trái và di chuột được xử lý trong _input, đổi sang toạ độ Board rồi gọi các hàm kéo ở trên. Mọi Control có mouse_filter = IGNORE.
- Đóng giữa lúc đang kéo: mảnh nằm tại chỗ, không khóa, và không còn bị kéo khi mở lại.
- Mảnh đã khóa và vị trí các mảnh được giữ nguyên khi đóng rồi mở lại.
- Đủ 4 mảnh khóa: hiện Label "Message" với chữ "Ảnh đã vá xong." (ẩn trước đó). Màn hình vẫn mở đến khi người chơi đóng.

## Yêu cầu cho tests/test_vs2b.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca một dòng "ok" hoặc "FAIL". Nạp lại phòng trước mỗi nhóm ca.
- Ca đóng màn hình phải khẳng định màn hình đang mở trước khi đóng.
- Nhìn vào ảnh bằng cách đứng ở (-4.0, 0, 2.7) và chỉnh góc quay; mở bằng try_interact().
- Các ca bắt buộc:
  1. Đúng mục tiêu và gợi ý; PatchUI ẩn lúc đầu.
  2. Mở: PatchUI hiện, không đi được, không xoay được, gợi ý ẩn; đóng xong thì đi và xoay được.
  3. Sự kiện phím thật (Input.parse_input_event): E mở, E đóng, Esc đóng, giữ E không lặp.
  4. Vị trí ban đầu đúng; kéo giữ đúng độ lệch.
  5. Thả trong 30 px thì khóa đúng đích; ngay ngoài 30 px thì không; thả vào đích mảnh khác thì không.
  6. Mảnh khóa không kéo được; không kéo được ra ngoài Board.
  7. Đóng rồi mở lại giữ trạng thái, kể cả đóng giữa lúc đang kéo.
  8. Kéo thả bằng InputEventMouseButton và InputEventMouseMotion đưa vào root.push_input, vị trí tính từ transform của Board.
  9. Khi ẩn, sự kiện chuột không làm mảnh di chuyển.
  10. Đủ 4 mảnh: Message hiện; đóng xong không còn gợi ý và không mở lại được.
  11. Đang cầm bát vẫn vá được, đóng xong vẫn cầm bát.
- Hai ca chế độ chuột (VISIBLE khi mở, CAPTURED khi đóng) chỉ kiểm khi có cửa sổ thật. Headless thì in một dòng ghi chú, không in "ok" và không tính vào số ca.

## Yêu cầu cho tests/test_vs2b_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: bảy file tồn tại; test_room.tscn có PhotoTable, Photo gắn đúng script và PatchUI; các hàm công khai ở trên được khai báo.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. Nhìn vào ảnh thì hiện "[E] Vá ảnh"; E mở màn hình vá, thấy con trỏ, không đi và nhìn quanh được.
3. Kéo được mảnh; thả gần đúng thì khóa, thả sai thì nằm tại chỗ.
4. E hoặc Esc đóng, chuột bị giữ lại; mở lại thì các mảnh giữ nguyên.
5. Đủ 4 mảnh thì hiện "Ảnh đã vá xong." và không mở lại được.
6. P5 đạt cả ba lớp, gồm test VS-0, VS-1, VS-2a.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
