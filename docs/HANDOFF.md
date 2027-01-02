# Bàn giao cho phiên chat mới (cập nhật 02/01/2027, xong VS-4b)

Đây là thông tin tham khảo. Hãy đối chiếu với repo trước khi làm; nếu lệch thì tin repo và báo cho Owner.

## Phân vai (Owner đặt ngày 01/01/2027)
**Phiên chat này: ĐIỀU PHỐI.** Trả lời bằng tiếng Việt.
- Được làm: đọc repo, lập kế hoạch, soạn yêu cầu, tiêu chí và prompt, đưa lệnh, tổng hợp kết quả,
  cập nhật tài liệu.
- Không làm: viết hay sửa code game, test, scene, script (GDScript, Python, .tscn), kể cả "sửa nhỏ";
  không tự chạy test.

**AI viết code (chat riêng):** nhận `prompt.md` từ P3, trả `GDAF-RESULT v1` gồm cả code và test.

**AI test và review (chat riêng, khác AI viết code):** kiểm tra kết quả, báo cho điều phối. Không sửa code.

**Owner:** chuyển file qua lại, chạy lệnh, chơi thử, là người duy nhất duyệt gate.

Không AI nào tự duyệt, merge hay push. Đưa test vào `scope_in` của task ngay từ đầu, để chúng đi qua
P4, G4, G5 cùng code.

## Quy trình kiểm tra kết quả (trước khi import, task còn HANDED_OFF)
1. AI viết code trả kết quả. Điều phối đưa Owner prompt cho AI test và review, kèm danh sách file đính kèm.
2. Báo cáo review phải ghi: ĐẠT hay KHÔNG ĐẠT; lỗi theo từng file và dòng; phần nào đã CHẠY THẬT
   (lệnh và kết quả), phần nào chỉ ĐỌC; đối chiếu từng tiêu chí nghiệm thu; test nào quá dễ hoặc thiếu.
3. Điều phối đọc báo cáo và nêu kết luận. Không đạt thì soạn nhận xét để Owner gửi AI viết code,
   rồi cho review lại.
4. AI review không chạy được thì không coi là đã test. P5 trên máy Owner là bằng chứng chính thức.
5. Đạt thì mới import. Lỗi phát hiện sau khi import thì đưa task về vòng sửa theo quy trình GDAF.

## Cách điều phối chia việc (bắt buộc)
Điều phối tự phân tích và chia nhỏ công việc, không đợi Owner chia. Trước khi soạn yêu cầu cho bất kỳ
mốc nào (VS-3, VS-4...):
1. Đọc `docs/game_design.md` và code liên quan, liệt kê các phần phải làm và phần thiết kế còn thiếu.
2. Đề xuất các lát, trình bày thành bảng: mục tiêu, Owner chơi thử được gì, file dự kiến, phụ thuộc,
   rủi ro. Nói rõ nên làm lát nào trước và vì sao. Owner duyệt rồi mới soạn yêu cầu.

Một lát đúng cỡ:
- Có một hành vi chơi thử được và kiểm tra được, xong là dùng được, không phải code dở dang.
- Khoảng 7 đến 9 file, tối đa khoảng 7 tiêu chí nghiệm thu, kết quả khoảng 1.200 dòng trở xuống
  (cỡ VS-2a, VS-2b).
- Tách khi lát đụng nhiều hệ thống, vừa thêm giao diện vừa thêm cơ chế mới, hoặc review không đạt
  hai lần.
- Không tách vụn: mỗi task tốn đủ 8 gate và một vòng review. Gộp các lỗi nhỏ trong "Còn tồn" thành
  một task dọn dẹp.
- Làm phần nền trước (dữ liệu, tương tác), phần dùng nền sau. Câu hỏi thiết kế chưa rõ thì hỏi Owner
  trước, không để AI viết code tự đoán.

Giao việc:
- Mỗi lát: một chat viết code mới, một chat review riêng. Một chat điều phối cho mỗi mốc để đỡ tốn token.
- Chỉ đính kèm file cần thiết; manifest đủ mọi script mà test và cảnh dùng tới.
- Gộp các lệnh không cần xác nhận vào một khối; mỗi lệnh gate kết thúc một khối.

## Repo
- GDAF (quy trình, task, gate): https://github.com/locpro1504-svg/GDAF (hồ sơ VS-4b ở commit `c3ce544`)
- NhaMa (game Godot): https://github.com/locpro1504-svg/NhaMa (code VS-4b ở commit `c47a687`)
- Kit song song (chỉ tham chiếu, chưa duyệt): https://github.com/locpro1504-svg/GDAF_Parallel_Implementation_Kit

## Máy của Owner
- Windows 11, PowerShell 5.1, RAM 16 GB, RTX 2050 4 GB.
- `C:\Game\GDAF`, `C:\Game\NhaMa`, `C:\Game\UnrealWorld` (tài liệu), `C:\Game\GDAF_Tools`.
- Godot 4.8: `C:\Tools\Godot\godot.exe`. gdtoolkit 4.8.0. Python 3.15.
- Ollama, model `qwen3:1.7b` (GPU). Chỉ hỗ trợ soạn task và sửa file văn bản qua
  `C:\Game\GDAF_Tools\gdaf_local_helper.py`. Model yếu, không dùng viết code. Không duyệt gate.

## Đã xong
- P5 chỉ chạy sau G4 và G5.
- VS-0 (GDAF-20261231-0001): phòng thử, `scripts/input_setup.gd`, hai test.
- VS-1 (GDAF-20270101-0001): đi lại góc nhìn thứ nhất. Có `scenes/player.tscn`, `scripts/player.gd`,
  `scenes/test_room.tscn` dùng Player, `tests/test_vs1.gd`, `tests/test_vs1_contract.py`.
  Yêu cầu ở `docs/vs1.md`. P5 PASS cả ba lớp, Owner chơi thử đạt.

- VS-2a (GDAF-20270101-0002): nhìn vào vật có gợi ý E, nhặt bát, đặt lên mâm, đọc giấy, mở rương.
  Yêu cầu ở `docs/vs2a.md`. AI review vòng 1 KHÔNG ĐẠT (gdlint), vòng 2 ĐẠT. P5 PASS cả ba lớp,
  test có cửa sổ 60/60, Owner chơi thử đạt. Đã đóng.

- VS-2b (GDAF-20270102-0001): vá ảnh, kéo 4 mảnh vào khung. Yêu cầu ở `docs/vs2b.md`. AI review ĐẠT
  (chỉ giai đoạn A, chưa thử đột biến). P5 PASS cả ba lớp, test có cửa sổ vs2a 60/60, vs2b 51/51,
  Owner chơi thử đạt. Đã đóng.

- VS-3 (GDAF-20270102-0002): sổ tay (Tab), tờ giấy manh mối `BowlNote`. Yêu cầu ở `docs/vs3.md`.
  AI review v1 và v2 KHÔNG ĐẠT (test VS-2b, gdlint, gdformat), v3 ĐẠT. P5 PASS cả ba lớp,
  test có cửa sổ vs3 40/40, Owner chơi thử đạt. Đã đóng.

- VS-4a (GDAF-20270102-0003): bốn bát, cầm lên lật xem đáy (phím R). Yêu cầu ở `docs/vs4a.md`.
  AI review ĐẠT ngay vòng 1 (giai đoạn A và đọc code). P5 PASS cả ba lớp, test có cửa sổ vs2a, vs2b,
  vs3, vs4a đều 0 FAIL, Owner chơi thử đạt. Đã đóng.

- VS-4b (GDAF-20270102-0004): chỗ thứ sáu, nồi cơm cạnh mâm, đúng bát thì cơm vơi, sai thì đũa dựng.
  Yêu cầu ở `docs/vs4b.md`. AI review ĐẠT vòng 1. P5 PASS cả ba lớp, test có cửa sổ vs2a, vs2b, vs3,
  vs4a, vs4b đều 0 FAIL, Owner chơi thử đạt. Đã đóng.

## Việc tiếp theo: L4, giếng (VS-4c)
Owner đã duyệt ngày 02/01/2027:

| Lát | Nội dung | File dự kiến |
|---|---|---|
| L4 (VS-4c) | Giếng: bát đúng nằm trong gàu | `well.gd` (mới), `test_room.tscn`, `pickup.gd`, 2 test |

Quyết định đã duyệt:
- Ba bát giả ở bệ hiện tại, trong rương và trong chạn bếp. Ở L2 bát đúng đặt tạm trên bệ, L4 chuyển xuống giếng.
- Manh mối chữ trên giấy (đã làm ở VS-3). Vẽ Út vào ảnh để sau.
- Bát sai: chỉ dựng đũa và hiện một dòng chữ. Sanity và tiếng gàu gọi quỷ để VS-5/6.
- "Bát của mình" và cửa trước để VS-7.
- VS-3, VS-4 làm trong phòng thử; thêm một lát dựng nhà khối hộp trước VS-5.

Bốn bát (đã làm ở VS-4a): `BowlTrue` sứt và có cá (bệ tạm (4.2, -1.0), L4 chuyển xuống giếng);
`Bowl` sứt, không cá; `BowlChest` có cá, không sứt; `BowlCupboard` trơn. `pickup.gd` có `chipped`,
`has_fish`. Xem đáy chưa ghi sổ.

Lưu ý cho L4: `test_vs4a.gd` và `test_vs4b.gd` ngắm `BowlTrue` tại bệ tạm (4.2, -1.0). Chuyển bát
xuống giếng thì hai test này phải sửa, cần Owner duyệt đưa vào `scope_in`. `player.gd` đã có 19/20 hàm
công khai. Đang cầm bát khác vẫn xới được bát trên mâm: giữ nguyên.

## Còn tồn
- VS-2b: nếu mất sự kiện nhả chuột (ví dụ chuyển cửa sổ lúc đang kéo), mảnh có thể vẫn bám con trỏ.
  Mới suy từ code, chưa tái hiện.
- VS-2b: cửa sổ nhỏ có cắt màn hình vá không thì chưa thử. Ghi chú cũ "dự án chưa đặt chế độ co giãn"
  là sai: `project.godot` đã có `canvas_items` / `expand` từ đầu (`docs/vs2b.md` cũng ghi sai).
- `test_vs2b.gd`: chưa test giữ Esc, trọng lực khi đang vá, vá khi đang đọc giấy; chưa đo bằng đột biến.
- VS-2a: đứng sát tường thì bát đang cầm chui vào tường.
- VS-2a: mâm nhận mọi vật đang cầm; sửa khi có thêm vật nhặt được.
- `test_vs2a.gd`: các ca đóng giấy không khẳng định giấy đã mở trước đó; ca Crosshair không kiểm vị trí;
  chưa test Esc thả chuột khi không đọc, click giữ lại chuột, rê chuột thật xoay góc nhìn.
- P5 chạy headless nên bỏ qua 3 ca giữ chuột. Chạy thêm test có cửa sổ và không chạm chuột
  (một lần trên máy Owner FAIL 2 ca, chạy lại 3 lần đều đạt 60/60; nghi do chuột bị động).
- GDAF chưa có lệnh ghi kết quả từng tiêu chí nên VS-2a cũng vẫn ghi PENDING.
- Chỉnh độ nhạy chuột trong game (`mouse_sensitivity` đã là biến @export).
- "Nhà khối hộp" trong lộ trình chưa làm; VS-0 và VS-1 mới dùng phòng thử.
- Hồ sơ hai task VS-0 và VS-1 vẫn ghi tiêu chí nghiệm thu là PENDING dù đã đóng.
- File `.uid` của Godot chưa có trong NhaMa. Khi mở project bằng editor chúng có thể xuất hiện;
  cần quyết định có commit không.
- `p5_report.json`: SHA-256 trong `task.json` khớp bản LF trong Git. Checkout trên Windows có thể
  đổi sang CRLF và làm lệch hash; cân nhắc thêm quy tắc eol trong `.gitattributes` của GDAF.
- Ghi nhận duyệt hồi tố cho 4 commit tối ưu công cụ và bản vá G5/P5.
- Task GDAF-20261221-0001 và -0002 còn APPROVED.
- Tiêu chuẩn đồ họa (asset tự làm kết hợp dùng sẵn; cần AI hỗ trợ kiểm tra): để sau.
- `UnrealWorld` chưa sao lưu.

- P5 chạy headless nên bỏ qua ca "left click does nothing" của `test_vs3.gd`; cần chạy thêm có cửa sổ.
- `test_vs3.gd`: chưa test chế độ chuột khi đóng bằng Tab hoặc khi mở lúc chuột VISIBLE, di chuột bằng
  sự kiện khi sổ mở, tiêu đề và vị trí bảng.
- Sổ chỉ ghi `photo_done` khi vá ảnh mở qua `Photo.interact`.
- Gọi thẳng `note.interact()` khi sổ mở vẫn ghi sự kiện (trong game không xảy ra).

- VS-4a: đứng sát tường rồi lật bát thì tường che đáy (`InspectPoint` cách camera 0,45 m).
  Gộp với lỗi bát đang cầm chui vào tường.
- `test_vs4a.gd`: chưa so tọa độ bốn bát với bảng, chưa kiểm vị trí `Chip`, `Fish`, `InspectHint`.

- `test_vs4b.gd`: chưa kiểm cỡ bát trang trí, vị trí nồi, hình đũa; chưa xới lại chờ ghi sổ sau khi
  nhấc giữa chừng; chưa đổi `chipped`/`has_fish` để chứng minh không xét theo tên.

## Bài học khi chạy quy trình
- VS-4a chạy từ G3 đến đóng task bằng một file `.ps1` (vẫn dừng ở từng gate để Owner gõ Task ID,
  chạy lại được). Không dán chuỗi lệnh có gate thành một khối vì lệnh gate nuốt các dòng sau.
- Yêu cầu nên dặn AI viết code: giữ nguyên chữ ký hàm cũ (test hợp đồng so chuỗi), dòng tối đa 100 ký tự.
- Nhiều lệnh cần Task ID hoặc import ID: lấy từ thư mục mới nhất bằng PowerShell để Owner khỏi sửa tay.
- Mọi script GDAF thêm `-GdafRoot C:\Game\GDAF`; cầu nối, P4, P5 thêm `--root C:\Game\GDAF`.
- Lệnh đưa cho Owner phải chạy được trên terminal mới (khai báo lại `$G`, `$T`, `$I`, `$env:GDAF_GODOT`),
  không dùng dấu `< >`, không lẫn kết quả vào ô lệnh.
- Lệnh gate và P5 hỏi gõ Task ID: đặt ở cuối khối lệnh, không dán dòng nào sau nó.
- P3 từ chối đuôi `.godot`: manifest dùng file yêu cầu trong `docs/`. Đưa cả file hiện có mà AI cần sửa
  vào manifest. `project.godot` do Owner sửa trong Godot.
- P5 chỉ PASS khi cả 3 lớp PASS: cần `tests/test_*.py` và `tests/test_*.gd` (extends SceneTree),
  AI viết code cung cấp trong cùng task.
- Kết quả phải qua AI test và review trước khi import. VS-1 bản đầu sai số đếm ca trong test.
- Yêu cầu gửi AI viết code nên nêu giới hạn của gdlint (tối đa 20 hàm công khai mỗi file).
- Manifest phải có mọi script mà test cũ và phòng thử dùng tới (VS-2b thiếu `chest.gd`,
  `place_spot.gd` nên AI viết code phải dùng bản giả).
- Tiết kiệm token khi review: đính kèm file yêu cầu thay cho `prompt.md` (repo đã có file ngữ cảnh),
  yêu cầu viết kết luận trước (giai đoạn A), đột biến và ảnh để sau.
- Chuyển đúng trạng thái trước khi duyệt gate kế tiếp (G7 chỉ ghi được khi VERIFIED).
- Chỉ chép code vào NhaMa sau khi thấy `[OK] Recorded G7`.
- `Get-GDAFTask.ps1` không in phạm vi và tiêu chí: đọc `03_Task_Manager\TASK\TASK.md` trước G1.
- Chơi thử trước G6 trên bản sao: chép NhaMa (bỏ `.git`, `.godot`) sang thư mục mới, đè
  `04_Workspace\Review\TASK\IMPORT\files` lên, chạy `--import` rồi mở `res://scenes/test_room.tscn`.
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
