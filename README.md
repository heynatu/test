# TinEdu AI — bản 1.1 (Vercel + Netlify, MVP có mã nguồn chạy được)

**Chuẩn kiến thức · Công bằng đánh giá · Bảo mật dữ liệu**

Dự án dành cho một giáo viên Tin học lớp 3–12. Studio biên soạn hồ sơ; Private chấm bài tại máy. Bản này là phiên bản triển khai đầu tiên, không phải chứng nhận sản phẩm đã sẵn sàng dùng cho kỳ kiểm tra chính thức. Đọc `docs/KNOWN_ISSUES.md` và `docs/TEST_REPORT.md` trước khi sử dụng dữ liệu thật.

## Triển khai Vercel (mới trong v1.1)

Bản này bổ sung `vercel.json`, 6 API Node.js trong `api/`, adapter `server/vercel.mjs`, Node 22.x và công cụ kiểm tra. Đọc **[Hướng dẫn triển khai Vercel từng bước](docs/DEPLOY_VERCEL.md)**. Không cần sửa code để chuyển host.

1. Chạy `Kiem_tra_Vercel.bat` hoặc `npm run verify:vercel`.
2. Đưa toàn bộ mã nguồn an toàn lên GitHub; import repository vào Vercel.
3. Framework Other; Root `.`; Build `npm run build:studio`; Output `dist/studio`; Node 22.x.
4. Tạo hash/secret bằng `node scripts/setup-auth.mjs`; đặt `APP_ORIGIN`, `OWNER_PASSWORD_HASH`, `SESSION_SECRET`, `ANTHROPIC_API_KEY` trong Vercel → Settings → Environment Variables (Production), redeploy.
5. Kiểm tra `/api/status` và đăng nhập. Dùng `node scripts/check-vercel-live.mjs https://TEN-SITE.vercel.app` để kiểm tra sau deploy.

Private tiếp tục chạy tại máy, không deploy trên Vercel. Kho Studio không tự chuyển sang domain mới: sao lưu `.enc` rồi khôi phục theo hướng dẫn. Chưa kiểm thử deploy live trên tài khoản Vercel của bạn.

## 1. Chạy thử nhanh trên Windows

1. Giải nén ZIP. Cài Node.js 22.x LTS từ https://nodejs.org/.
2. Nhấp đúp `Start_TinEdu_Studio.bat`. Trình duyệt mở `http://127.0.0.1:4780`.
3. Tạo mật khẩu kho cục bộ (ít nhất 10 ký tự). Để thử ngay khi chưa có API Key, vào Tổng quan → **Mở dự án minh họa** → Xuất hồ sơ.
4. Tải ZIP giáo viên hoặc từng file Word. Bộ minh họa chỉ để thử trình xuất, không phải đề đã đối chiếu SGK.
5. Mở `Start_TinEdu_Private.bat` để chạy phòng chấm riêng tại `http://127.0.0.1:4781`. Hai kho dữ liệu tách nhau. Xuất file `Rubric_01.tinedu` từ Studio rồi nhập tại Private. Có thể chấm thủ công mà không cài model.

Nếu không dùng file BAT, mở terminal tại thư mục dự án:

```bash
npm run build
node server/local.mjs studio
# Mở terminal khác
node server/local.mjs private
```

Ứng dụng dùng JavaScript ES modules, CSS, Node.js chuẩn, không có dependency npm và không cần CDN. `npm install` là tùy chọn (đã có lockfile). Dùng Chrome/Edge hiện đại (Web Crypto, DecompressionStream deflate-raw). Đóng cửa sổ terminal để dừng server. Mở đúng IP `127.0.0.1`, không dùng hostname khác. Không tự mở cổng firewall.

Có thể thử xuất tài liệu không cần mở giao diện: `npm run demo:export` → `demo-output/TinEdu_Minh_hoa.zip`.

## 2. Triển khai Studio trên GitHub và Netlify

1. Tạo repository **private**, tải nội dung thư mục dự án lên. Không tải `.env`, mẫu gốc có dữ liệu nội bộ, đề thực tế, bản sao mã hóa, rubric thật hoặc bài học sinh lên GitHub.
2. Trong Netlify chọn Add new project → Import an existing project → GitHub → repository. Build command `npm run build`; publish `dist/studio`; functions `netlify/functions`. File `netlify.toml` đã cấu hình.
3. Trên máy, chạy `node scripts/setup-auth.mjs`; nhập mật khẩu đăng nhập Studio dài ít nhất 12 ký tự. Terminal hiển thị khi gõ, nên thực hiện riêng tư. Script sinh hash mật khẩu scrypt và SESSION_SECRET.
4. Trong Netlify → Project configuration → Environment variables, thêm:
   - `APP_ORIGIN`: URL chính xác của website, ví dụ `https://tinedu-ai-example.netlify.app` (không dấu / cuối).
   - `OWNER_PASSWORD_HASH`: dòng giá trị scrypt vừa sinh.
   - `SESSION_SECRET`: khóa ngẫu nhiên vừa sinh.
   - `ANTHROPIC_API_KEY`: khóa lấy từ https://platform.claude.com/ (đăng ký và thanh toán API riêng; không phải tài khoản Claude Chat).
   - Nếu muốn dùng model khác: `OPENAI_API_KEY`, `GEMINI_API_KEY`, `DEEPSEEK_API_KEY`, `OPENROUTER_API_KEY` tương ứng. Tìm nguồn khi không dùng Claude cần `BRAVE_API_KEY`.
   - Khuyến nghị đặt `AI_ALLOWLIST` là danh sách `provider:model` cách nhau dấu phẩy. Ví dụ `anthropic:claude-fable-5-2,anthropic:claude-opus-5-5,anthropic:claude-sonnet-5-5`.
   - `AI_MAX_OUTPUT`: giới hạn tối đa token đầu ra mỗi yêu cầu, mặc định 7000.
5. Redeploy. Truy cập URL đúng, đăng nhập bằng mật khẩu Studio, tạo mật khẩu kho cục bộ. Nếu không cấu hình xác thực, API bị khóa và giao diện chỉ có chế độ làm việc cục bộ/minh họa.
6. Trong Cài đặt AI, lưu provider/model, giá token, ngân sách ước tính, xác nhận chỉ gửi dữ liệu công khai được phép. Kiểm tra danh sách model qua API trước khi tạo đề.

Netlify không được deploy dữ liệu Private. Frontend tĩnh có thể truy cập công khai như website thông thường nhưng API AI có xác thực. Nếu cần giới hạn cả truy cập trang tĩnh, dùng cơ chế access control của nhà cung cấp. Giới hạn chi phí trong app chỉ là ước tính; đặt spending limit ở tài khoản API và kiểm tra hóa đơn. Rate limit trong memory mỗi instance, chưa thay thế rate limit bền vững khi triển khai serverless phân tán.

Để chạy Studio có API trên máy cá nhân, tạo `.env` cục bộ từ `.env.example`, cấu hình hash/secret/key, sau đó `node --env-file=.env server/local.mjs studio`. Không commit `.env`.

## 3. Quy trình biên soạn thật

- Tạo bộ đề → chọn lớp, sách, bài học, phạm vi, thời gian và môi trường thực hành; mặc định 3 đề lý thuyết + TH01.
- Kho kiến thức → Tìm kiếm Internet. Claude dùng web search thực sự; provider khác dùng Brave Search. Mở URL, đối chiếu SGK/SBT hợp pháp, nhập/chỉnh trích đoạn rồi xác nhận nguồn. Không tìm được nguồn thì nhập tài liệu được phép. Hệ thống không tự xác nhận SGK.
- AI lập hồ sơ → giáo viên kiểm tra nội dung, yêu cầu cần đạt, năng lực, khóa hồ sơ.
- Ma trận → mặc định 3–4–3, độ khó 6–2–1–1, Biết/Hiểu/Vận dụng 40–30–30. AI phân bổ slot theo hồ sơ hoặc chỉnh bài học/mức độ từng slot. Duyệt trước khi tạo đề. Kiểm tra tính phù hợp của cấu hình với cấp học (tiểu học có quy định đánh giá riêng).
- Quy trình AI → Chạy các bước còn thiếu. Mỗi phần đề gọi riêng, có checkpoint và nút dừng sau bước hiện tại. Nếu lỗi, sửa/rerun phần liên quan. Dự án lưu cục bộ sau mỗi bước.
- Đề lý thuyết / thực hành → xem và chỉnh câu, phương án, đáp án, rubric. Có thể tạo lại một câu bằng AI.
- Kiểm định → kiểm tra số câu/điểm/trùng nguyên văn; giải độc lập trắc nghiệm và đúng/sai; AI phản biện kiến thức, rubric và độ khó. Giáo viên vẫn phải xác minh nội dung và tài liệu trước khi đánh dấu đề chính thức.
- Xuất hồ sơ → 11 Word cốt lõi, thêm 3 K12Online; Excel ma trận; ZIP giáo viên; gói học sinh không có đáp án; rubric `.tinedu` chuyển sang Private. Tài liệu chưa duyệt được coi là bản nháp/tham khảo.

## 4. K12Online

Bộ chuyển đổi tái tạo định dạng Word của mẫu `Nhap_tay_dang_2 (2).docx`: gạch chân thuộc tính thật của ký tự A/B/C/D và ý đúng; câu tự luận `[EQ]`; đánh số liên tục. Có tùy chọn `[TF4]` để giáo viên thử nếu nền tảng hỗ trợ. Không nhầm gạch chân chữ trong câu dẫn là đáp án. Có thể nhập lại DOCX đề giấy đã sửa và DOCX HDC đúng cấu trúc mẫu. Kiểm tra nội dung nhận diện, sửa JSON nếu cần. Bộ chuyển đổi **chưa được import live vào K12Online**. Sau khi nhập, kiểm tra loại câu, đáp án, 0,25 điểm/câu hoặc ý và rubric tự luận. Không tự đồng bộ lên K12Online. Không dùng bản có đáp án để phát học sinh.

## 5. TinEdu Private — chấm tại máy

1. Cài Ollama từ https://ollama.com/ và tải một model văn bản tiếng Việt phù hợp RAM/GPU. Chọn model đã tải cục bộ; không dùng hậu tố cloud. Bật chế độ không cloud trong **tiến trình Ollama** theo tài liệu chính thức https://docs.ollama.com/faq; `OLLAMA_NO_CLOUD=1` trong terminal chạy TinEdu không tự thay đổi một Ollama đang chạy ở tiến trình khác.
2. Cài Tesseract OCR cùng language data `vie` và `eng` nếu cần đọc ảnh; cài Poppler `pdftotext` nếu đọc PDF có chữ. Thêm công cụ vào PATH. Không bắt buộc nếu chấm văn bản/DOCX/XLSX/PPTX.
3. Tải model và công cụ trước khi chấm. **Ngắt Wi-Fi, Ethernet, VPN và adapter mạng ảo có IP**. Bản Private có chốt kiểm tra networkInterfaces, từ chối gọi model/OCR nếu còn địa chỉ ngoài loopback/link-local. Đây là lớp phòng ngừa bổ sung, không phải chứng nhận air-gap. Kiểm tra firewall và không chạy phần mềm đồng bộ từ xa.
4. Nhấp `Start_TinEdu_Private.bat`, tạo mật khẩu kho. Cài đặt AI → Danh sách model đã cài → chọn/lưu. Tạo phiên chấm → nhập `.tinedu` hoặc nhập đề, HDC DOCX/TXT và dùng AI cục bộ trích xuất rubric; có thể nhập JSON thủ công. Đối chiếu và khóa rubric, model/digest.
5. Chatbot chấm bài → nhập mã ẩn danh, văn bản hoặc file. Với OCR, phải kiểm tra văn bản trước. Với bài thực hành, parser đọc dữ liệu/công thức và văn bản; các yêu cầu quan sát sản phẩm, chạy chương trình hoặc kiểu định dạng chưa kiểm tra tự động phải do giáo viên đánh giá.
6. AI đề xuất điểm → Danh sách bài → mở bài, sửa điểm và lý do, xác nhận. Không tự cấp điểm chính thức. Chấm lần hai có cảnh báo chênh lệch từng tiêu chí từ 0,25 điểm. Tập hiệu chuẩn từ bài giáo viên đã xác nhận; thay đổi hiệu chuẩn đánh dấu bài cũ cần xem lại.
7. Xuất Excel điểm chi tiết, áp dụng quy định làm tròn theo cấp học khi ghi điểm chính thức. Không cộng điểm lý thuyết và thực hành mặc định. Sao lưu mã hóa định kỳ; file Word/Excel/ZIP xuất ra không được mã hóa tự động.

## 6. Lưu trữ và giới hạn

Kho mã hóa AES-GCM, PBKDF2 600.000 vòng; bản này sử dụng `localStorage` chứa **ciphertext** (không phải dữ liệu rõ) để giảm dependency. Dung lượng có giới hạn tùy trình duyệt, nên xuất sao lưu định kỳ và xóa phiên cũ đã lưu trữ an toàn. Không lưu dữ liệu học sinh trên cloud. Dùng máy được bảo vệ, mã hóa ổ đĩa nếu có thể. Mất mật khẩu không thể khôi phục bằng nhà cung cấp. Không dùng kho thật trên máy dùng chung. Đọc `docs/SECURITY.md`.

## 7. Kiểm thử

```bash
npm run lint
npm run test
npm run build
npm run demo:export
```

`lint` và `typecheck` của bản JS là kiểm tra cú pháp Node, không phải ESLint/TypeScript compiler. Xem `docs/TEST_REPORT.md` để biết nội dung đã kiểm chứng và chưa kiểm chứng. Bản 1.0 chưa hoàn tất tất cả tính năng nâng cao của Super Prompt V4.0; xem `docs/KNOWN_ISSUES.md`.
