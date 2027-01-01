---
title: "Màu sơn và bảng màu sơn mài"
category: "mau-sac"
tags: ["son-mai", "mau-son", "bang-mau", "css-tokens", "hex"]
source:
  - "national-gallery-singapore-lacquer-2019"
  - "ichcap-vietnam-lacquer-villages-2017"
status: "published"
updated: "2027-01-01"
---

# Màu sơn và bảng màu sơn mài

**Tóm tắt:** Tổng hợp 10 sắc độ tham chiếu cốt lõi của sơn mài Việt Nam, thẻ màu trực quan và bộ biến CSS tương ứng để tái sử dụng trong thiết kế kỹ thuật số.

## 2. Core color palette

Lacquer colors are especially hard to approximate in hex. The depth comes from multiple translucent layers, polishing, and the way light interacts with the surface. Gold and silver are metallic and change with light; eggshell white is a material, not a flat color.

| Vietnamese name | English name | Hex | Natural pigment / material |
|---|---|---|---|
| Đen | Black | `#1B1713` | Natural black lacquer (sơn then) |
| Đỏ son | Vermilion Red | `#A62B24` | Natural red pigments mixed into lacquer; the cited source does not name one universal pigment |
| Đỏ cánh gián | Cockroach-Wing Brown / Deep Reddish Brown | `#6E2A1E` | Cánh gián brown lacquer tone; a warm brown produced by working lacquer |
| Vàng | Gold | `#C9A227` | Gold leaf and gold powder |
| Vàng đồng | Bronze Gold | `#A67C37` | Digital interpretation of metallic gold/silver effects; not a documented historical pigment recipe |
| Bạc | Silver | `#C0C0C0` | Silver leaf and silver powder |
| Trắng vỏ trứng | Eggshell White | `#EDE6D6` | Crushed duck eggshell inlay |
| Xanh lá | Green | `#2F5D3A` | Contemporary colored lacquer pigment; exact historical recipe not established |
| Xanh dương | Blue | `#2E4A6B` | Contemporary colored lacquer pigment; exact historical recipe not established |
| Nâu | Brown | `#5C3A28` | Natural lacquer tones and wood |

![Son mai palette](../../assets/palettes/son-mai.png)

## Phân nhóm sắc độ tham chiếu

```mermaid
flowchart LR
    Palette["Bảng màu Sơn mài (10 màu)"]
    Palette --> Base["Nền ấm & tự nhiên: Đen, Nâu"]
    Palette --> Red["Tông đỏ & cánh gián: Đỏ son, Đỏ cánh gián"]
    Palette --> Metal["Kim loại: Vàng, Vàng đồng, Bạc"]
    Palette --> Shell["Chất liệu khảm: Trắng vỏ trứng"]
    Palette --> Modern["Sắc đương đại: Xanh lá, Xanh dương"]
```

<figure>
  <img src="../../images/swatches/mau-son-mai-tham-khao.png" alt="Thẻ bảng màu sơn mài Việt Nam gồm 10 sắc độ tham chiếu từ kho mẫu gốc">
  <figcaption>Hình 1: Thẻ bảng màu sơn mài Việt Nam gồm 10 sắc độ kỹ thuật số xấp xỉ (bản sao từ <code>assets/palettes/son-mai.png</code>, giấy phép MIT).</figcaption>
</figure>

> **Gợi ý:** Tránh dùng màu đỏ tươi phẳng `#FF0000` hoặc phủ màu vàng `#C9A227` làm nền diện rộng. Hãy giữ nền đen ấm `#1B1713`, tạo chiều sâu bằng lớp chuyển nhẹ và dùng kim loại, trắng vỏ trứng làm điểm nhấn tiết chế.

## 8. Tokens

```css
:root {
  --son-mai-den: #1B1713;
  --son-mai-do-son: #A62B24;
  --son-mai-do-canh-gian: #6E2A1E;
  --son-mai-vang: #C9A227;
  --son-mai-vang-dong: #A67C37;
  --son-mai-bac: #C0C0C0;
  --son-mai-trang-vo-trung: #EDE6D6;
  --son-mai-xanh-la: #2F5D3A;
  --son-mai-xanh-duong: #2E4A6B;
  --son-mai-nau: #5C3A28;
}
```

## Liên kết mở rộng

- Quay về tổng quan: [_index.md](_index.md)
- Xem họa tiết đi kèm bảng màu: [hoatiet.md](hoatiet.md)
- Đặc tính vật liệu và bề mặt: [ky-thuat-can.md](ky-thuat-can.md)
- Dữ liệu token chuẩn DTCG: [tokens/groups/son-mai.json](../../tokens/groups/son-mai.json)
- Tệp CSS nhóm sơn mài: [tokens/groups/son-mai.css](../../tokens/groups/son-mai.css)
- Bản quyền và nguồn ảnh: [images/CREDITS.md](../../images/CREDITS.md)
