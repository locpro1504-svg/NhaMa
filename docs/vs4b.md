# VS-4b (L3): chỗ thứ sáu, xới cơm

## Bối cảnh dự án
- Godot 4.8, GL Compatibility, Jolt Physics. GDScript thụt lề bằng tab.
- Code phải đạt `gdlint` và `gdformat` (gdtoolkit 4.8.0) trên MỌI file .gd, kể cả test: dòng tối đa 100 ký tự, mỗi file tối đa 20 hàm công khai (hàm phụ trợ đặt tên bắt đầu bằng _).
- Không sửa project.godot, player.gd, player.tscn, pickup.gd. Không dùng file ảnh, âm thanh, mô hình ngoài.
- Giữ nguyên chữ ký mọi hàm đã có.
- Đã có: mâm "Tray" (place_spot.gd), bốn bát có `chipped`, `has_fish` (pickup.gd), sổ tay (notebook.gd), `player.show_note(text)`, `player.record(event)`.

## Phạm vi (chỉ trả về đúng 6 file này)
| File | Việc |
|---|---|
| scripts/rice_spot.gd | Mới: nồi cơm, xét bát, cơm vơi, đũa dựng |
| scripts/place_spot.gd | Sửa: báo khi đặt và khi nhấc bát |
| scripts/notebook.gd | Sửa: thêm sự kiện rice_sunk |
| scenes/test_room.tscn | Sửa: thêm nồi cơm, cơm, đũa, năm bát trang trí |
| tests/test_vs4b.gd | Mới |
| tests/test_vs4b_contract.py | Mới |

Không làm: giếng, Sanity, quỷ, giới hạn số lần thử, khóa bát, âm thanh, lưu game.
Không sửa file test cũ. Test cũ phải vẫn đạt.

## Hợp đồng kỹ thuật

### Mâm (scripts/place_spot.gd)
- Thêm `signal item_placed(item: Node3D)`, `signal item_removed` và hàm công khai `get_item() -> Node3D` (bát đang ở trên mâm, hoặc null).
- Gợi ý và cách đặt giữ nguyên. Mâm đã có bát thì không có gợi ý.

### Vị trí trong scenes/test_room.tscn
| Node | Mô tả |
|---|---|
| RiceStand | StaticBody3D, khối 0.4 x 0.55 x 0.4, tâm (-3.5, 0.275, 1.5) |
| RicePot | StaticBody3D đặt trên bệ tại (-3.5, 0.55, 1.5), hình trụ bán kính 0.16, cao 0.2, gắn rice_spot.gd |
| Tray/DecorBowl1 đến 5 | MeshInstance3D, trụ bán kính 0.055, cao 0.05, cách tâm mâm 0.23 m, chia đều 72 độ, nằm trên mặt mâm, không va chạm |
| Tray/Rice | MeshInstance3D màu trắng, mô cơm trên miệng bát đặt ở Slot, ẩn lúc đầu |
| Tray/Chopsticks | Node3D gồm hai que mảnh dài khoảng 0.22 m, dựng đứng giữa bát đặt ở Slot, ẩn lúc đầu |

Năm bát trang trí không được chạm vào bát đang đặt ở giữa mâm. Không di chuyển vật đã có, không thêm Camera3D.

### Nồi cơm (scripts/rice_spot.gd)
- Thuộc group "interactable", có prompt_text(player) và interact(player). Nối với Tray bằng đường dẫn node hoặc export.
- `@export var sink_seconds := 3.0`.
- Gợi ý "[E] Xới cơm" khi trên mâm có bát và bát đó chưa được xới. Còn lại gợi ý rỗng.
- Bát đúng là bát có `chipped` và `has_fish` đều true (không xét theo tên node).
- Bát đúng: Rice hiện, thấp dần trong sink_seconds giây rồi ẩn. Vơi xong mới gọi player.record(&"rice_sunk").
- Bát sai: Chopsticks hiện và đứng yên, gọi player.show_note("Đũa tự dựng đứng trong bát."). Không ghi sổ.
- Nhấc bát khỏi mâm (kể cả khi cơm đang vơi): Rice và Chopsticks ẩn, đặt lại trạng thái, không ghi sổ nếu chưa vơi xong. Đặt lại thì xới được tiếp, không giới hạn.
- Bát đúng vẫn nhấc lên được sau khi xới.

### Sổ tay
- Sự kiện rice_sunk: mục "Điều đã thấy" thêm đúng một dòng "Cơm trong bát vơi đi, dù không ai ngồi đó." Không thêm việc cần làm.

## Yêu cầu cho tests/test_vs4b.gd
- extends SceneTree; nạp res://scenes/test_room.tscn; quit(0) khi đạt, quit(1) khi sai; mọi đường lỗi đều gọi quit; có giới hạn thời gian.
- Đếm số ca, sai số lượng thì FAIL. Mỗi ca một dòng "ok" hoặc "FAIL". Nạp lại phòng trước mỗi nhóm ca. Tối đa khoảng 350 dòng.
- Đặt bát và xới cơm bằng cách ngắm rồi gọi player.try_interact() hoặc gửi phím E thật; không gọi interact() của vật. Được đặt sink_seconds ngắn để test nhanh, nhưng phải có một ca kiểm giá trị mặc định 3.0.
- Các ca bắt buộc:
  1. Mâm trống: nồi không có gợi ý. Rice, Chopsticks ẩn. Đủ năm bát trang trí.
  2. Đặt BowlTrue: có gợi ý. Xới: Rice hiện, thấp dần, ẩn; sổ chỉ ghi sau khi vơi xong; đúng chữ, đúng một dòng.
  3. Ba bát giả, từng bát: đũa hiện, đúng dòng chữ, sổ không thêm.
  4. Xới rồi thì hết gợi ý; nhấc bát thì cơm, đũa ẩn; đặt lại xới được.
  5. Nhấc bát khi cơm đang vơi: không ghi sổ, kể cả sau khi chờ quá sink_seconds.
  6. Xới bát đúng lần hai không thêm dòng.

## Yêu cầu cho tests/test_vs4b_contract.py
- unittest, không chạy Godot, đọc file bằng UTF-8.
- Kiểm tra: sáu file tồn tại; test_room.tscn có RiceStand, RicePot gắn rice_spot.gd, Rice, Chopsticks, DecorBowl1 đến DecorBowl5; place_spot.gd có hai signal và get_item; notebook.gd có rice_sunk.

## Tiêu chí nghiệm thu
1. Chạy test_room.tscn không có lỗi.
2. Quanh mâm có năm bát nhỏ, chừa chỗ giữa; chỉ khi mâm có bát thì nồi mới cho xới cơm.
3. Bát đúng: cơm đầy rồi vơi trong khoảng 3 giây, sổ thêm đúng một dòng.
4. Bát sai: đũa dựng đứng và hiện dòng chữ, sổ không thêm.
5. Nhấc bát lên thì cơm, đũa biến mất và thử lại được.
6. P5 đạt cả ba lớp, gồm mọi test cũ.
7. Owner chơi thử và xác nhận tiêu chí 2 đến 5.
