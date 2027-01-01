GAME DESIGN DOCUMENT  |  BÁO CÁO ĐỊNH HƯỚNG

**BÁO CÁO THIẾT KẾ**
**TỔNG QUAN DỰ ÁN GAME**

*World Building • Narrative Design • Core Gameplay Systems*

Phiên bản: 1.0 – Bản tổng hợp định hướng

Thể loại: Puzzle / Exploration / Survival / Psychological Horror

Phong cách hình ảnh: Full 3D Pixel Art

Góc nhìn: First-Person (định hướng hiện tại)

Mô hình phát triển: Single-player

Định hướng thiết kế: Story-Driven, Rule-Based World

# MỤC LỤC NỘI DUNG

- I. Tổng quan dự án

- II. Xây dựng thế giới (World Building)

- III. Cốt truyện và thiết kế phó bản

- IV. Core Gameplay

- V. Hệ thống tiền tệ và cửa hàng

- VI. Hệ thống vật phẩm vĩnh viễn

- VII. Nguyên tắc cái giá của vật phẩm

- VIII. Các hệ thống kỹ thuật cần xây dựng

- IX. Cân bằng Gameplay

- X. Định hướng mỹ thuật và trình bày

- XI. Lộ trình phát triển đề xuất

- XII. Những quyết định cần tiếp tục hoàn thiện

- Kết luận

# PHẦN I. TỔNG QUAN DỰ ÁN

## 1.1. Ý tưởng cốt lõi

Trò chơi lấy bối cảnh một thế giới quỷ dị, nơi các hiện tượng siêu nhiên không xuất hiện một cách ngẫu nhiên mà được chi phối bởi những quy tắc riêng biệt. Người chơi vào vai một người xa lạ vô tình bước vào thế giới này. Trong hành trình tìm kiếm lối thoát, người chơi phải khám phá những khu vực dị thường, tìm hiểu các quy tắc tồn tại ở từng nơi, giải quyết những câu đố và đối mặt với các mối nguy hiểm.

Mỗi khu vực đều chứa một câu chuyện riêng. Những hiện tượng kỳ lạ, vật thể, thực thể và quy tắc trong khu vực đều có nguồn gốc liên quan đến câu chuyện đó. Người chơi không chỉ tìm cách sống sót mà còn phải tìm hiểu nguyên nhân khiến thế giới vận hành theo cách bất thường.

Triết lý thiết kế trung tâm: Thế giới có thể phi lý đối với người chơi, nhưng không được phi logic đối với chính nó. Người chơi có thể chưa hiểu một hiện tượng ngay từ đầu, nhưng khi tìm hiểu đủ manh mối, họ phải có khả năng nhận ra quy luật và sử dụng kiến thức đó để giải quyết vấn đề.

## 1.2. Trải nghiệm mong muốn

- Cảm giác bất an khi bước vào một môi trường không quen thuộc.

- Tò mò trước những hiện tượng không thể giải thích bằng logic thông thường.

- Căng thẳng khi phải sinh tồn trong một khu vực có quy tắc nguy hiểm.

- Thỏa mãn khi phát hiện và vận dụng được quy tắc dị thường.

- Bất ngờ khi nhận ra sự thật đằng sau những sự kiện tưởng như không liên quan.

- Có động lực quay lại những phó bản cũ để khám phá các bí mật còn bỏ sót.

## 1.3. Nguyên tắc thiết kế

1. Cốt truyện là nền tảng để xây dựng thế giới và phó bản.

2. Mỗi phó bản phải có câu chuyện và bản sắc riêng.

3. Mỗi quy tắc dị thường phải có nguyên nhân hoặc nguồn gốc trong thế giới.

4. Người chơi phải có cơ hội quan sát và suy luận trước khi bị yêu cầu tuân thủ một quy tắc nguy hiểm.

5. Kiến thức và khả năng suy luận phải quan trọng hơn sức mạnh nhân vật.

6. Mọi vật phẩm dị thường đều có cái giá phải trả.

7. Khám phá cốt truyện ẩn phải đem lại giá trị thực tế cho gameplay và quá trình phát triển nhân vật.

# PHẦN II. XÂY DỰNG THẾ GIỚI (WORLD BUILDING)

## 2.1. Định hướng thế giới

Chủ đề: Weird Fiction / Weird Folklore. Thế giới được xây dựng từ những yếu tố dân gian dị thường, tín ngưỡng bí ẩn, hiện tượng siêu nhiên và các quy tắc không tuân theo logic thông thường.

Không nên xây dựng thế giới như một nơi chỉ có quái vật và những căn phòng đáng sợ. Thay vào đó, mỗi khu vực cần có một hệ thống vận hành riêng.

- Một ngôi làng nơi người dân không được mở cửa khi nghe tiếng gõ.

- Một ngôi nhà nơi hình ảnh phản chiếu không tuân theo hành động của con người.

- Một khu rừng nơi khoảng cách thay đổi tùy theo hướng di chuyển.

- Một nhà ga nơi chuyến tàu chỉ xuất hiện khi đồng hồ dừng lại.

- Một căn phòng nơi người bước vào sau cùng sẽ trở thành người đầu tiên rời khỏi đó.

## 2.2. Cấu trúc thế giới

Đề xuất chia thế giới thành nhiều khu vực hoặc phó bản độc lập. Mỗi khu vực có bối cảnh địa lý và kiến trúc riêng, câu chuyện chính, cốt truyện ẩn, hệ thống quy tắc dị thường, thực thể và mối nguy hiểm, câu đố và thử thách sinh tồn, vật phẩm tiêu hao có thể khám phá, cùng di vật vĩnh viễn gắn với cốt truyện ẩn.

Các khu vực không nhất thiết phải có cùng quy tắc. Một quy tắc chỉ có hiệu lực trong khu vực của nó, trừ khi cốt truyện xác định rõ phạm vi ảnh hưởng rộng hơn.

## 2.3. Hệ thống quy tắc dị thường (Rule-Based World)

| **Nhóm quy tắc** | **Mô tả** | **Ví dụ** |
| --- | --- | --- |
| Spatial Rules | Quy tắc không gian | Cửa dẫn đến những địa điểm khác nhau tùy hướng tiếp cận. |
| Temporal Rules | Quy tắc thời gian | Một sự kiện lặp lại theo chu kỳ. |
| Physical Rules | Quy tắc vật lý | Vật thể chỉ tồn tại khi được chiếu sáng. |
| Entity Rules | Quy tắc thực thể | Một sinh vật chỉ tấn công người nhìn thấy nó. |
| Conditional Rules | Quy tắc điều kiện | Một hành động chỉ được phép thực hiện khi thỏa mãn điều kiện đặc biệt. |

Mỗi quy tắc cần có: Rule ID, Rule Name, Scope, Trigger, Effect, Exception, Clues, Origin và Consequence. Quy tắc phải có dấu hiệu nhận biết, dù dấu hiệu đó có thể được ẩn dưới dạng chi tiết môi trường hoặc sự kiện.

## 2.4. Quá trình khám phá quy tắc

Observation → Hypothesis → Experiment → Verification

- Observation: Quan sát các hiện tượng.

- Hypothesis: Đưa ra giả thuyết về quy tắc.

- Experiment: Thử nghiệm trong môi trường.

- Verification: Xác nhận quy tắc và vận dụng nó.

Ví dụ: Người chơi nhận thấy một thực thể không di chuyển khi căn phòng được chiếu sáng. Họ có thể thử thay đổi nguồn sáng, tắt đèn hoặc quan sát hành vi của thực thể để tìm ra điều kiện thực sự.

## 2.5. Ba tầng cốt truyện của thế giới

| **Tầng** | **Nội dung** |
| --- | --- |
| Tầng 1 – Hiện tượng bề mặt | Những gì người chơi trực tiếp nhìn thấy và trải nghiệm. |
| Tầng 2 – Nguồn gốc dị thường | Giải thích tại sao các quy tắc, hiện tượng và thực thể xuất hiện. |
| Tầng 3 – Sự thật ẩn giấu | Những bí mật sâu hơn về sự kiện, nhân vật, thực thể hoặc bản chất của khu vực. |

Không phải mọi bí mật đều cần được giải thích hoàn toàn. Một số câu hỏi có thể được cố ý để ngỏ nhằm duy trì cảm giác bí ẩn.

## 2.6. Environmental Storytelling

- Kiến trúc và cách bố trí phòng.

- Vật dụng cá nhân, tranh ảnh và biểu tượng.

- Những dấu vết của sự kiện trong quá khứ.

- Hành vi bất thường của thực thể.

- Sự thay đổi môi trường theo thời gian.

- Các hiện tượng chỉ xuất hiện khi người chơi thực hiện đúng điều kiện.

Mỗi chi tiết môi trường nên có khả năng đóng góp vào việc hiểu câu chuyện hoặc quy tắc.

# PHẦN III. CỐT TRUYỆN VÀ THIẾT KẾ PHÓ BẢN

## 3.1. Story-Driven Puzzle Design

8. Xây dựng cốt truyện tổng thể.

9. Xây dựng bối cảnh và lịch sử thế giới.

10. Xác định các sự kiện quan trọng.

11. Phân chia câu chuyện thành các phó bản.

12. Xác định quy tắc dị thường của từng phó bản.

13. Thiết kế các câu đố dựa trên quy tắc.

14. Bố trí manh mối và thử thách sinh tồn.

15. Xác định các kết quả thông quan và phần thưởng.

Không nên bắt đầu bằng việc tạo hàng loạt câu đố rồi cố gắng ghép chúng vào một câu chuyện. Câu đố phải có lý do tồn tại trong thế giới.

## 3.2. Cấu trúc một phó bản

| **Thành phần** | **Nhiệm vụ** |
| --- | --- |
| Narrative Context | Bối cảnh và câu chuyện. |
| Main Objective | Mục tiêu chính. |
| Environment | Môi trường và bố cục. |
| Rule Mechanics | Quy tắc dị thường. |
| Clue System | Hệ thống manh mối. |
| Puzzle Mechanics | Cơ chế giải đố. |
| Survival Threats | Mối nguy hiểm. |
| Hidden Story | Cốt truyện ẩn. |
| Artifact | Di vật gắn với bí mật. |
| Completion Conditions | Điều kiện thông quan. |
| Rewards | Phần thưởng. |

## 3.3. Ba cách thông quan phó bản

### A. Cưỡng ép thông quan – Escape

- Người chơi tìm cách thoát khỏi phó bản mà chưa tìm hiểu đầy đủ câu chuyện.

- Có thể bỏ qua nhiều manh mối hoặc chưa hiểu nguồn gốc dị thường.

- Có thể sử dụng hành động cưỡng ép hoặc tận dụng những quy tắc đã biết.

- Nhận phần thưởng thông quan cơ bản.

- Không tự động nhận di vật vĩnh viễn gắn với cốt truyện ẩn.

### B. Hoàn thành cốt truyện chính – Resolution

- Tìm hiểu các manh mối quan trọng.

- Hiểu được phần lớn quy tắc cần thiết.

- Giải quyết xung đột chính.

- Nhận phần thưởng thông quan tốt hơn.

### C. Hoàn thiện cốt truyện ẩn – Revelation

- Tìm kiếm các manh mối không bắt buộc.

- Kết nối các sự kiện trong quá khứ.

- Hiểu được mối liên hệ giữa vật phẩm, thực thể và quy tắc.

- Hoàn thành điều kiện đặc biệt để giải phóng di vật vĩnh viễn.

Ba mức độ này không nhất thiết là ba tuyến nhiệm vụ hoàn toàn tách biệt. Chúng là những mức độ khám phá khác nhau trong cùng một phó bản.

## 3.4. Hệ thống đánh giá

| **Tiêu chí** | **Nội dung đánh giá** |
| --- | --- |
| Exploration | Mức độ khám phá khu vực. |
| Rule Discovery | Số lượng và mức độ quy tắc đã phát hiện. |
| Story Progress | Tiến độ tìm hiểu câu chuyện. |
| Puzzle Resolution | Khả năng giải quyết câu đố. |
| Survival | Kết quả sinh tồn. |

Không nên chỉ dùng tỷ lệ khám phá bản đồ để đánh giá cốt truyện. Một manh mối quan trọng có thể có giá trị lớn hơn việc thu thập toàn bộ vật phẩm thông thường.

## 3.5. Khả năng chơi lại

- Tìm manh mối bị bỏ sót.

- Hoàn thiện cốt truyện ẩn.

- Tìm kiếm di vật.

- Khám phá các cách giải quyết khác.

- Tìm hiểu thêm về những quy tắc chưa được phát hiện.

Tiến trình khám phá cần được lưu riêng với kết quả thông quan.

# PHẦN IV. CORE GAMEPLAY

## 4.1. Vòng lặp gameplay chính

Explore → Investigate → Survive → Apply Knowledge → Solve → Discover

16. Explore: Khám phá khu vực.

17. Investigate: Tìm hiểu quy tắc và manh mối.

18. Survive: Đối mặt với nguy hiểm và quản lý tài nguyên.

19. Apply Knowledge: Sử dụng kiến thức đã khám phá.

20. Solve: Giải quyết câu đố và mở khóa khu vực.

21. Discover: Phát hiện sự thật mới và tiến triển câu chuyện.

## 4.2. Hệ thống nhân vật

| **Chỉ số** | **Chức năng** |
| --- | --- |
| Health | Sinh lực; về 0 dẫn đến tử vong. |
| Sanity | Tinh thần và nhận thức khi tiếp xúc dị thường. |
| Stamina | Thể lực dùng cho chạy, né tránh, leo trèo và hành động nặng. |

Không cần xây dựng Intelligence, Perception, Strength hoặc Resistance thành các chỉ số độc lập. Khả năng suy luận nên đến từ chính người chơi. Trang bị và đạo cụ chỉ hỗ trợ những giới hạn nhất định.

### Health

Đại diện cho tình trạng thể chất; giảm khi nhận sát thương và có thể chịu ảnh hưởng từ một số vật phẩm hoặc lời nguyền.

### Sanity

Đại diện cho trạng thái tinh thần và khả năng nhận thức. Có thể giảm khi tiếp xúc với thực thể hoặc sử dụng vật phẩm dị thường. Khi thấp, có thể gây nhiễu hình ảnh, âm thanh hoặc nhận thức. Không nên khiến người chơi mất khả năng kiểm soát nhân vật một cách tùy tiện.

### Stamina

Tiêu hao khi chạy, né tránh hoặc thực hiện hành động nặng. Hồi phục theo điều kiện gameplay và có thể bị giảm giới hạn tối đa do một số cái giá dị thường.

# PHẦN V. HỆ THỐNG TIỀN TỆ VÀ CỬA HÀNG

## 5.1. Tiền xu

Tiền xu là tài nguyên kinh tế được người chơi thu thập thông qua quá trình khám phá phó bản. Định hướng hiện tại là sử dụng tiền xu dị thường làm đơn vị trao đổi chính.

- Khám phá các khu vực bí mật.

- Tìm thấy đồng xu dị thường.

- Hoàn thành câu đố phụ.

- Tìm kiếm vật thể có giá trị.

- Nhận thưởng khi thông quan.

Tiền xu không nên chỉ là phần thưởng cuối phó bản. Người chơi cần có cơ hội kiếm được chúng trong quá trình khám phá.

## 5.2. Công thức phần thưởng

Total Reward = Exploration Reward + Puzzle Reward + Completion Reward + Special Reward

- Exploration Reward: Thưởng khám phá.

- Puzzle Reward: Thưởng giải đố.

- Completion Reward: Thưởng thông quan.

- Special Reward: Thưởng cho các điều kiện đặc biệt.

Giá trị cụ thể cần được cân bằng sau khi có prototype.

## 5.3. Cửa hàng – The Unseen Merchant

Cửa hàng được vận hành bởi một thương nhân dị thường. Chức năng chính là cung cấp vật phẩm tiêu hao để hỗ trợ người chơi trong quá trình sinh tồn và khám phá.

Nguyên tắc quan trọng: Cửa hàng không bán vật phẩm vĩnh viễn.

- Vật phẩm bảo hộ.

- Vật phẩm hỗ trợ nhận thức.

- Vật phẩm can thiệp quy tắc.

- Vật phẩm cứu mạng.

Các vật phẩm đều có giới hạn sử dụng và cái giá tương ứng. Vị trí thương nhân, tần suất xuất hiện và danh mục cửa hàng vẫn cần thiết kế chi tiết.

## 5.4. Vật phẩm tiêu hao – ví dụ

| **Vật phẩm** | **Công dụng** |
| --- | --- |
| Bùa Trấn Hồn | Ngăn một lần ảnh hưởng dị thường. |
| Nến Dẫn Hồn | Phát hiện thực thể vô hình. |
| Đồng Hồ Câm | Ngăn một hiệu ứng thời gian trong thời gian ngắn. |
| Búp Bê Thế Mạng | Hấp thụ một đòn chí mạng. |
| Gương Hồi Ảnh | Quan sát dấu vết sự kiện trong quá khứ. |

Đây là các ý tưởng mẫu, chưa phải danh mục vật phẩm cuối cùng.

# PHẦN VI. HỆ THỐNG VẬT PHẨM VĨNH VIỄN

## 6.1. Nguyên tắc cốt lõi

Vật phẩm vĩnh viễn phải trực tiếp liên quan đến cốt truyện ẩn của phó bản. Chúng không phải phần thưởng được tạo ra ngẫu nhiên sau khi hoàn thành nhiệm vụ, mà là những vật thể vốn tồn tại trong thế giới và đóng vai trò quan trọng trong bí mật của khu vực.

Người chơi có thể tìm thấy chúng trong phó bản, nhưng không thể tự do mang ra ngoài. Chỉ khi hoàn thiện cốt truyện ẩn và đáp ứng điều kiện giải phóng, người chơi mới có thể thu hồi vật phẩm.

## 6.2. Vai trò cốt truyện của di vật

| **Vai trò** | **Ý nghĩa** |
| --- | --- |
| Relic – Di vật | Vật thể còn sót lại từ quá khứ. |
| Seal – Vật phong ấn | Chứa hoặc giam giữ một thực thể. |
| Witness – Nhân chứng | Vật chứng kiến hoặc lưu giữ sự kiện. |
| Origin – Nguyên nhân | Vật phẩm tạo ra hoặc duy trì dị thường. |
| Sacrifice – Vật hiến tế | Vật được tạo ra từ một sự đánh đổi trong quá khứ. |

## 6.3. Quy trình thu hồi di vật

Discovered → Investigated → Hidden Story Completed → Unlocked → Extracted

| **Trạng thái** | **Ý nghĩa** |
| --- | --- |
| Unknown | Chưa phát hiện. |
| Discovered | Đã tìm thấy vật phẩm. |
| Investigated | Đã khám phá mối liên hệ. |
| Unlocked | Đã hoàn thiện cốt truyện ẩn và đủ điều kiện giải phóng. |
| Extracted | Đã mang vật phẩm ra khỏi phó bản. |

Không nên gộp Unlocked và Extracted thành một trạng thái. Hoàn thiện cốt truyện ẩn có thể chỉ mở ra khả năng thu hồi; người chơi vẫn cần thực hiện nghi thức hoặc hành động cuối cùng.

## 6.4. Tác dụng của vật phẩm vĩnh viễn

- Nhìn thấy vật thể thuộc thế giới đối diện.

- Quan sát dấu vết của sự kiện trong quá khứ.

- Tác động đến trạng thái vật thể.

- Nhận biết một số quy tắc dị thường.

- Mở ra cách giải quyết mới cho các thử thách.

Không nên để vật phẩm vĩnh viễn chỉ tăng chỉ số nhân vật. Chúng nên mở rộng cách người chơi tương tác với thế giới.

# PHẦN VII. NGUYÊN TẮC CÁI GIÁ CỦA VẬT PHẨM

## 7.1. Quy tắc bắt buộc

Mọi vật phẩm dị thường, dù là tiêu hao hay vĩnh viễn, đều phải có cái giá phải trả. Không tồn tại vật phẩm mang lại lợi ích mà không có đánh đổi.

## 7.2. Năm nhóm cái giá

| **Nhóm** | **Biểu hiện** |
| --- | --- |
| Physical Cost | Mất Health, giảm thể lực, tổn thương. |
| Mental Cost | Giảm Sanity, nhiễu nhận thức. |
| Temporal Cost | Mất thời gian, thay đổi sự kiện. |
| Memory Cost | Mất ký ức hoặc thông tin. |
| Rule Cost | Phải tuân thủ quy tắc mới, bị thực thể theo dõi. |

## 7.3. Ba tầng chi phí

### Acquisition Cost

Cái giá để sở hữu vật phẩm. Ví dụ: tiền xu, Health, ký ức hoặc một vật phẩm khác.

### Usage Cost

Cái giá khi sử dụng vật phẩm. Ví dụ: giảm Sanity, tiêu hao Stamina hoặc thu hút thực thể.

### Ownership Consequence

Hệ quả trong thời gian sở hữu vật phẩm. Ví dụ: bị theo dõi, thay đổi nhận thức hoặc chịu ảnh hưởng của một quy tắc mới.

Không bắt buộc mọi vật phẩm phải có đủ ba tầng, nhưng tất cả đều phải có ít nhất một cái giá thực sự.

## 7.4. Quy tắc cân bằng

22. Cái giá phải tạo ra ảnh hưởng gameplay thực tế.

23. Cái giá phải tương xứng với lợi ích.

24. Cái giá không nhất thiết phải cùng loại với lợi ích.

25. Một số hậu quả có thể được giải trừ.

26. Một số hậu quả phải tồn tại vĩnh viễn.

27. Người chơi cần có cơ hội nhận biết hoặc suy luận về cái giá thông qua manh mối.

# PHẦN VIII. CÁC HỆ THỐNG KỸ THUẬT CẦN XÂY DỰNG

| **Module** | **Trách nhiệm** |
| --- | --- |
| World System | Quản lý khu vực và trạng thái thế giới. |
| Rule System | Quản lý quy tắc dị thường. |
| Narrative System | Quản lý câu chuyện và sự kiện. |
| Dungeon System | Quản lý vòng đời phó bản. |
| Puzzle System | Quản lý câu đố. |
| Clue System | Quản lý manh mối. |
| Character System | Quản lý Health, Sanity, Stamina. |
| Survival System | Quản lý các mối nguy hiểm và sinh tồn. |
| Artifact System | Quản lý vật phẩm dị thường. |
| Economy System | Quản lý tiền xu và giao dịch. |
| Merchant System | Quản lý cửa hàng. |
| Inventory System | Quản lý vật phẩm. |
| Hidden Story System | Quản lý tiến độ cốt truyện ẩn. |
| Artifact Extraction System | Quản lý điều kiện thu hồi di vật. |
| Reward System | Quản lý phần thưởng. |
| Death System | Quản lý tử vong và hậu quả. |

## 8.1. Quan hệ giữa các hệ thống

- Puzzle System có thể yêu cầu Rule System kiểm tra một quy tắc.

- Narrative System có thể phát sự kiện khi người chơi tìm được manh mối.

- Hidden Story System theo dõi tiến độ các điều kiện bí mật.

- Artifact Extraction System kiểm tra điều kiện giải phóng di vật.

- Reward System xử lý phần thưởng thông quan.

- Economy System cập nhật tiền xu sau khi nhận thưởng.

Các hệ thống không nên chứa toàn bộ logic của nhau. Nên sử dụng Event System hoặc cơ chế giao tiếp trạng thái chung để giảm sự phụ thuộc trực tiếp giữa các module.

# PHẦN IX. CÂN BẰNG GAMEPLAY

## 9.1. Kiến thức quan trọng hơn cấp độ

Người chơi không nên giải quyết mọi vấn đề bằng cách tăng chỉ số hoặc mua vật phẩm mạnh. Việc hiểu đúng quy tắc phải là lợi thế quan trọng nhất.

## 9.2. Không bắt buộc sử dụng vật phẩm để giải đố

Một câu đố không nên có duy nhất một lời giải yêu cầu vật phẩm mua từ cửa hàng. Người chơi nên có khả năng giải quyết bằng kiến thức về quy tắc, quan sát môi trường, tương tác vật thể, kỹ năng di chuyển và sinh tồn; vật phẩm chỉ là lựa chọn hỗ trợ.

## 9.3. Hậu quả của thất bại

Tử vong và thất bại phải tạo ra áp lực nhưng không nên khiến toàn bộ tiến trình khám phá trở nên vô nghĩa.

- Tiến trình câu chuyện đã khám phá.

- Quy tắc đã xác nhận.

- Vật phẩm đã thu thập.

- Tiền xu đang sở hữu.

- Trạng thái hiện tại của phó bản.

Việc lưu giữ thông tin đã khám phá giúp người chơi không phải thực hiện lại toàn bộ quá trình suy luận.

# PHẦN X. ĐỊNH HƯỚNG MỸ THUẬT VÀ TRÌNH BÀY

## 10.1. Phong cách

Full 3D Pixel Art. Môi trường và nhân vật được xây dựng bằng không gian 3D, nhưng giữ ngôn ngữ tạo hình pixel rõ ràng.

## 10.2. Nguyên tắc hình ảnh

- Hình khối dễ nhận diện.

- Màu sắc có chủ đích.

- Ánh sáng và bóng tối đóng vai trò quan trọng trong khám phá.

- Các vật thể quan trọng cần có dấu hiệu thị giác riêng.

- Không lạm dụng chi tiết khiến người chơi khó nhận biết manh mối.

- Mỗi phó bản có bảng màu và ngôn ngữ kiến trúc riêng.

## 10.3. Ánh sáng và âm thanh

Ánh sáng và âm thanh không chỉ phục vụ bầu không khí mà còn có thể là một phần của quy tắc. Ví dụ: một thực thể chỉ xuất hiện khi nguồn sáng bị tắt; tiếng chuông báo hiệu một quy tắc sắp thay đổi; tiếng bước chân giúp người chơi xác định vị trí thực thể; ánh sáng có thể làm thay đổi trạng thái của một vật thể.

# PHẦN XI. LỘ TRÌNH PHÁT TRIỂN ĐỀ XUẤT

| **Giai đoạn** | **Công việc chính** |
| --- | --- |
| 1 – World & Narrative Foundation | Xác định cốt truyện tổng thể, bản chất thế giới, lịch sử, nguồn gốc hiện tượng, cấu trúc phó bản và một phó bản mẫu. |
| 2 – Rule & Puzzle Prototype | Xây dựng Rule System, phát hiện và thử nghiệm quy tắc, tạo câu đố và kiểm tra khả năng suy luận. |
| 3 – Survival Prototype | Triển khai Health, Sanity, Stamina, thực thể nguy hiểm, vòng lặp sinh tồn, tử vong và hậu quả. |
| 4 – Artifact & Economy Prototype | Xây dựng tiền xu, cửa hàng, vật phẩm tiêu hao, hệ thống cái giá, di vật vĩnh viễn và quy trình thu hồi. |
| 5 – Dungeon Completion Prototype | Xây dựng ba cách thông quan, đánh giá, lưu tiến trình câu chuyện và khám phá, kiểm tra chơi lại. |
| 6 – Vertical Slice | Hoàn thiện một phó bản đại diện với câu chuyện, quy tắc, câu đố, sinh tồn, kinh tế, vật phẩm, thu hồi di vật và các kết quả thông quan. |

Đối với dự án solo developer, nên phát triển theo từng nguyên mẫu có thể kiểm chứng. Chỉ nên mở rộng quy mô thế giới sau khi vertical slice hoạt động tốt.

# PHẦN XII. NHỮNG QUYẾT ĐỊNH CẦN TIẾP TỤC HOÀN THIỆN

| **Hạng mục** | **Nội dung cần quyết định** |
| --- | --- |
| Main Story | Cốt truyện tổng thể và mục tiêu cuối cùng của nhân vật. |
| World Structure | Cấu trúc liên kết giữa các phó bản. |
| Dungeon Progression | Thứ tự và điều kiện mở khóa phó bản. |
| Rule Scope | Quy tắc chỉ tồn tại trong một khu vực hay có ảnh hưởng rộng. |
| Merchant | Vị trí, tần suất xuất hiện và danh mục cửa hàng. |
| Currency Balance | Giá vật phẩm và mức thưởng tiền xu. |
| Artifact Limits | Giới hạn sở hữu và sử dụng di vật. |
| Death Consequences | Hậu quả cụ thể khi tử vong. |
| Hidden Story | Điều kiện hoàn thiện từng cốt truyện ẩn. |
| Extraction | Cách giải phóng và mang di vật ra ngoài. |
| Save System | Cách lưu trạng thái phó bản và tiến trình khám phá. |

# KẾT LUẬN

Dự án được định hướng là một trò chơi kết hợp Puzzle, Exploration và Survival trong một thế giới quỷ dị vận hành theo các quy tắc nhất quán.

## Ba trụ cột quan trọng nhất

### 1. Rule-Based World

Thế giới được xây dựng bằng các quy tắc dị thường có logic nội tại và nguồn gốc cốt truyện.

### 2. Story-Driven Puzzle

Câu chuyện là nền tảng của phó bản. Các câu đố, manh mối và thử thách đều phục vụ việc khám phá câu chuyện.

### 3. Cost-Based Artifact System

Mọi vật phẩm dị thường đều có cái giá. Vật phẩm tiêu hao được mua hoặc tìm thấy để hỗ trợ sinh tồn. Vật phẩm vĩnh viễn là di vật gắn với cốt truyện ẩn, chỉ được thu hồi khi người chơi hiểu và hoàn thiện bí mật của phó bản.

Mục tiêu thiết kế cuối cùng là khiến người chơi cảm thấy rằng họ không chỉ đang vượt qua những màn chơi, mà đang từng bước học cách tồn tại trong một thế giới mà bản chất của nó vượt ngoài nhận thức thông thường.

**NGƯỜI CHƠI CÀNG HIỂU THẾ GIỚI, HỌ CÀNG CÓ KHẢ NĂNG KIỂM SOÁT NÓ; NHƯNG CÀNG HIỂU SÂU, HỌ CÀNG PHẢI ĐỐI MẶT VỚI NHỮNG SỰ THẬT VÀ CÁI GIÁ MÀ THẾ GIỚI YÊU CẦU.**

Tài liệu thiết kế nội bộ • Phiên bản 1.0
