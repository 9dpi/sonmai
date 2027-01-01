# Mẫu nhúng ảnh trong Markdown

Tất cả đường dẫn ảnh trong repo phải dùng **đường dẫn tương đối** tính từ tệp Markdown chứa ảnh, và `alt text` / `figcaption` phải dùng **tiếng Việt có dấu**. Mọi ảnh đều phải được ghi công tại [images/CREDITS.md](../images/CREDITS.md).

## 1. Nhúng ảnh đơn giản (Markdown chuẩn)

Dùng khi không cần chú thích riêng bên dưới ảnh.

```markdown
![Thẻ bảng màu sơn mài Việt Nam gồm 10 sắc độ tham chiếu](../../images/swatches/mau-son-mai-tham-khao.png)
```

## 2. Nhúng ảnh có chú thích (`<figure>` / `<figcaption>`)

Dùng cho ảnh tư liệu, sơ đồ hoặc tác phẩm cần ghi rõ tên hình, nguồn và giấy phép.

```markdown
<figure>
  <img src="../../images/swatches/mau-son-mai-tham-khao.png" alt="Thẻ bảng màu sơn mài Việt Nam gồm 10 sắc độ tham chiếu">
  <figcaption>Hình 1: Thẻ bảng màu sơn mài Việt Nam (nguồn: repo mẫu gốc, giấy phép MIT).</figcaption>
</figure>
```

## 3. Nhúng ảnh trong bảng so sánh

Dùng khi đối chiếu nhiều sắc độ, kỹ thuật hoặc họa tiết cạnh nhau.

```markdown
| Hạng mục | Hình minh họa | Ghi chú |
|---|---|---|
| Bảng màu sơn mài | ![Bảng màu sơn mài tham chiếu](../../images/swatches/mau-son-mai-tham-khao.png) | 10 sắc độ kỹ thuật số xấp xỉ |
| Họa tiết hoa sen | ![Họa tiết hoa sen SVG](../../patterns/lotus-tile.svg) | Hoa văn vector tái sử dụng |
```

## 4. Nhúng ảnh kết hợp thẻ gợi ý

Dùng khi muốn nhấn mạnh lưu ý quan sát chất liệu hoặc bản quyền ngay cạnh ảnh.

```markdown
![Mẫu họa tiết hoa sen tham chiếu dạng SVG](../../patterns/lotus-tile.svg)

> **Gợi ý:** Khi dùng họa tiết hoa sen cho giao diện lấy cảm hứng sơn mài, hãy kết hợp với nền đen ấm `#1B1713` và giữ khoảng trống thoáng để nổi bật độ sâu chất liệu.
```

## Ví dụ hiển thị thực tế

<figure>
  <img src="../images/swatches/mau-son-mai-tham-khao.png" alt="Ảnh minh họa thẻ bảng màu sơn mài Việt Nam trong mẫu nhúng ảnh">
  <figcaption>Hình minh họa: Thẻ bảng màu sơn mài Việt Nam được nhúng bằng đường dẫn tương đối <code>../images/swatches/mau-son-mai-tham-khao.png</code>.</figcaption>
</figure>
