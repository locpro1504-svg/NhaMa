# Bàn giao cho phiên chat mới (cập nhật 01/01/2027)

Đây là thông tin tham khảo. Hãy đối chiếu với repo trước khi làm; nếu lệch thì tin repo và báo cho Owner.

## Vai trò của phiên chat này: ĐIỀU PHỐI, KHÔNG VIẾT CODE
- Được làm: đọc repo, lập kế hoạch, viết yêu cầu và tiêu chí, đưa lệnh chạy script GDAF/git,
  kiểm tra kết quả do AI khác trả về, chỉ ra lỗi, cập nhật tài liệu.
- Không làm: viết hay sửa code game, test, scene, script (GDScript, Python, .tscn), kể cả "sửa nhỏ".
- Code và test do một AI khác viết (phiên Claude riêng nhận `prompt.md` từ P3). Đưa test vào `scope_in`
  của task ngay từ đầu, để chúng đi qua P4, G4, G5 cùng code.
- Nếu kết quả lỗi: ghi nhận xét và đưa task về vòng sửa theo quy trình GDAF, Owner gửi lại cho AI viết code.
- Lệnh terminal để Owner thao tác (gate, commit, chạy script) vẫn thuộc việc điều phối.

## Repo
- GDAF (quy trình, task, gate): https://github.com/locpro1504-svg/GDAF (main `81b5f6f` lúc bàn giao)
- NhaMa (game Godot): https://github.com/locpro1504-svg/NhaMa (master `c1b201b` trước khi thêm tài liệu)
- Kit song song (chỉ tham chiếu, chưa duyệt): https://github.com/locpro1504-svg/GDAF_Parallel_Implementation_Kit

## Máy của Owner
- Windows 11, PowerShell 5.1, RAM 16 GB, RTX 2050 4 GB.
- `C:\Game\GDAF`, `C:\Game\NhaMa`, `C:\Game\UnrealWorld` (tài liệu), `C:\Game\GDAF_Tools`.
- Godot 4.8: `C:\Tools\Godot\godot.exe`. gdtoolkit 4.8.0. Python 3.15.
- Ollama, model `qwen3:1.7b` (GPU). Chỉ hỗ trợ soạn task và sửa file văn bản qua
  `C:\Game\GDAF_Tools\gdaf_local_helper.py`. Model yếu, không dùng viết code. Không duyệt gate.

## Đã xong
- P5 chỉ chạy sau G4 và G5 (đã lên main).
- VS-0: task GDAF-20261231-0001 đi từ G1 đến G8. Có `scenes/test_room.tscn`, `scripts/input_setup.gd`
  (action move_forward, move_back, move_left, move_right, sprint, interact) và hai test trong `tests/`.

## Việc tiếp theo: VS-1, đi lại góc nhìn thứ nhất
WASD, Shift chạy, chuột để nhìn, va chạm không xuyên tường, camera theo người chơi.
Chưa làm tương tác, câu đố, quỷ.

## Còn tồn
- Ghi nhận duyệt hồi tố cho 4 commit tối ưu công cụ và bản vá G5/P5.
- Task GDAF-20261221-0001 và -0002 còn APPROVED.
- Tiêu chuẩn đồ họa (asset tự làm kết hợp dùng sẵn; cần AI hỗ trợ kiểm tra): để sau.
- `UnrealWorld` chưa sao lưu.

## Bài học khi chạy quy trình
- Mọi script GDAF thêm `-GdafRoot C:\Game\GDAF`; cầu nối, P4, P5 thêm `--root C:\Game\GDAF`.
- Lệnh đưa cho Owner phải chạy được trên terminal mới (khai báo lại `$T`, `$I`, `$env:GDAF_GODOT`),
  không dùng dấu `< >`, không lẫn kết quả vào ô lệnh. Gate yêu cầu Owner gõ Task ID để xác nhận.
- P3 từ chối đuôi `.godot`: manifest dùng file yêu cầu trong `docs/` (ví dụ `-Paths docs/vs1.md`).
  `project.godot` do Owner sửa trong Godot.
- P5 chỉ PASS khi cả 3 lớp PASS: cần `tests/test_*.py` và `tests/test_*.gd` (extends SceneTree),
  AI viết code cung cấp trong cùng task.
- `-EvidenceRef` tính từ `06_Test_Evidence`: dùng `"$T/p5_report.json"`.
- `-ChangeRef` là commit hash của NhaMa. Code AI chỉ chép vào NhaMa sau G7. Đóng task: G8 rồi `Close-GDAFTask.ps1`.
- GDAF là repo công khai: kiểm tra hồ sơ trước khi commit.

## Sao lưu NhaMa
Commit, tạo nhánh `backup/yyyyMMdd-HHmmss`, `git push origin master <nhánh>`. Vẫn làm tiếp trên master.

## Cách Owner muốn làm việc
- Trả lời bằng tiếng Việt, từng bước rõ ràng. AI không tự duyệt, không tự merge.
- Cốt truyện: chuyện lớn gồm các chuyện nhỏ liên kết, mỗi chuyện có bẫy riêng; thông tin chênh lệch
  nhiều tầng; game không giải thích thẳng nhưng mở đầu cho biết rõ cần làm gì; nhân vật chính hành động
  hợp lý; không ép người chơi; quỷ giết theo luật và biết dụ phạm luật, có hiệu ứng báo trước và vài giây
  sửa sai; dấu hiệu thay đổi phải gắn với gợi ý; phải đủ kinh dị.
