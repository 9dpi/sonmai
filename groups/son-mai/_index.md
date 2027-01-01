---
title: "Sơn mài Việt Nam - Tổng quan"
category: "tong-quan"
tags: ["son-mai", "viet-nam", "mau-sac", "van-hoa", "di-san"]
source:
  - "national-gallery-singapore-lacquer-2019"
  - "ichcap-vietnam-lacquer-villages-2017"
status: "published"
updated: "2027-01-01"
---

# Vietnamese Lacquerware (Sơn Mài)

> Luxurious, contemplative, and refined. Vietnamese lacquer expresses patience, craftsmanship, and the beauty of slow, layered making.

**Tóm tắt:** Chuyên trang tổng hợp kiến thức nền tảng, bảng màu tham chiếu, họa tiết, vật liệu, quy trình, làng nghề và nghệ nhân sơn mài Việt Nam trên cơ sở bảo toàn nguyên bản tài liệu gốc và ghi rõ trạng thái xác minh nguồn.

## Cấu trúc chuyên đề sơn mài

| Chuyên đề | Tệp tài liệu | Nội dung chính | Trạng thái |
|---|---|---|---|
| Bảng màu và token | [mau-son.md](mau-son.md) | Bảng 10 màu tham chiếu, ảnh thẻ màu và biến CSS | `published` |
| Họa tiết và mô-típ | [hoatiet.md](hoatiet.md) | Bảng 9 nhóm họa tiết và hiệu ứng bề mặt đặc trưng | `published` |
| Kỹ thuật cẩn và vật liệu | [ky-thuat-can.md](ky-thuat-can.md) | Đặc tính cốt nền, kỹ thuật lớp và cảm giác bề mặt | `published` |
| Quy trình chế tác | [quy-trinh.md](quy-trinh.md) | Sơ đồ các công đoạn làm sơn mài theo tài liệu hiện có | `draft` |
| Làng nghề truyền thống | [lang-nghe.md](lang-nghe.md) | Khung khảo cứu các làng nghề sơn mài Việt Nam | `draft` |
| Nghệ nhân và họa sĩ | [nghe-nhan.md](nghe-nhan.md) | Khung khảo cứu nghệ nhân thủ công và hội họa sơn mài | `draft` |

```mermaid
flowchart TD
    Root["Sơn mài Việt Nam (_index.md)"]
    Root --> Mau["Màu sơn & Tokens (mau-son.md)"]
    Root --> HoaTiet["Họa tiết đặc trưng (hoatiet.md)"]
    Root --> KyThuat["Kỹ thuật cẩn & Vật liệu (ky-thuat-can.md)"]
    Root --> QuyTrinh["Quy trình chế tác (quy-trinh.md)"]
    Root --> LangNghe["Làng nghề (lang-nghe.md)"]
    Root --> NgheNhan["Nghệ nhân & Họa sĩ (nghe-nhan.md)"]
```

> **Gợi ý:** Khi trích dẫn màu sắc hoặc kỹ thuật sơn mài, luôn kiểm tra trạng thái xác minh trong [docs/PROVENANCE.md](../../docs/PROVENANCE.md) và [research/sources.json](../../research/sources.json). Giá trị HEX là bản xấp xỉ kỹ thuật số, chưa phải công thức sắc tố lịch sử được kiểm chứng.

## 1. Cultural background

Vietnamese lacquer (sơn mài) uses the sap of the lacquer tree (cây sơn, Rhus succedanea). It developed as both a functional craft and a fine art, particularly in the 20th century, when artists combined traditional lacquer techniques with modern painting.

> **Research status:** Palette hexes and pigment or material-origin descriptions in this guide are working references. Material/process notes are now linked to museum and heritage sources. Exact pigment recipes and all HEX values remain unverified. See [docs/PROVENANCE.md](../../docs/PROVENANCE.md) and [the source registry](../../research/sources.json).

## 5. Modern design applications

| Application | Recommended use | Design direction |
|---|---|---|
| Web and UI | Black, deep red, and gold as a premium palette for hero sections and branding | Dark backgrounds, gold accents, generous whitespace, restrained motifs. Do not cover the whole interface in lacquer texture |
| Print | Luxury packaging, book covers, invitations | Deep black backgrounds, gold foil, eggshell-white details. Spot UV or foil to suggest depth |
| Interior | Lacquer panels, furniture, decorative objects as focal points | Black lacquer with wood, stone, brass. One feature wall or a set of panels, not every surface |
| Fashion | Lacquer colors and mother-of-pearl effects in accessories and evening wear | Black and deep red garments with gold or shell accents. Avoid literal lacquer textures on fabric |

**Harmonious pairings:** Black + Gold (luxury branding); Vermilion Red + Eggshell White (ceremonial design); Deep Reddish Brown + Bronze Gold (interior accents); Black + Vermilion Red + Gold (heritage identities); Green + Silver (contemporary lacquer-inspired design).

**Colors to avoid:** bright flat red `#FF0000` as a substitute for lacquer red; gold as a large background (accent only); black lacquer with neon colors or pastel gradients; pure white for eggshell inlay (it is warm and slightly irregular).

**Texture and finish:** polished lacquer as deep gloss with layered depth; gold leaf metallic and slightly irregular, not flat yellow; eggshell inlay as fine crackle in warm white; mother-of-pearl iridescent and sparing; matte black deep and warm. For digital design, suggest depth with subtle layering and soft highlights, not heavy drop shadows or 3D effects.

## 6. Do's and don'ts

**Do**

1. Respect the slow, layered nature of lacquer. Use depth, restraint, and high-quality materials in modern interpretations.
2. Distinguish between black lacquer, red lacquer, and gold-leaf work. They are different techniques with different visual effects.
3. Use lacquer motifs, lotus, landscapes, village scenes, with their cultural meanings in mind.

**Don't**

1. Don't imitate lacquer with a simple black-and-gold gradient. That erases the material depth that defines sơn mài.
2. Don't use lacquer imagery as generic "Asian luxury" decoration without identifying it as Vietnamese.
3. Don't overload a design with gold, shell, and red at once. Lacquer works through contrast and negative space.

## 7. Agent prompt guide

When generating a design in the sơn mài tradition: build on deep warm black `#1B1713`, layer vermilion red `#A62B24` so it appears to glow from beneath the surface, use gold `#C9A227` only as a selective accent, keep generous negative space, and suggest depth through translucent layering and soft highlights. Never flatten it into a black-and-gold gradient. Load `tokens/tokens.css` for exact values.

## 9. Research sources and limitations

- [National Gallery Singapore: Vietnamese Lacquer Painting - Between Materiality and History](https://www.nationalgallery.sg/sg/en/learn-about-art/magazine/vietnamese-lacquer-painting-between-materiality-and-history.html) documents sơn ta, black lacquer, cánh gián brown, natural red pigment families, shell and eggshell inlay, metal leaf, layering, sanding and polishing. It does not identify cinnabar as a universal red pigment.
- [UNESCO ICHCAP: Traditional Lacquerware Villages of Vietnam](https://ichcourier.unesco-ichcap.org/board.es?act=view&b_list=12&bid=A102&list_no=304&mid=a10101000000) provides additional craft-material and village context.

The palette is a digital design reference. Metallic leaf, shell inlay and layered lacquer cannot be represented faithfully by a single HEX value. All HEX values remain unverified approximations; green and blue swatches are not presented as fixed historical recipes.

## Liên kết mở rộng

- Bảng màu và biến CSS: [mau-son.md](mau-son.md) | [tokens/groups/son-mai.css](../../tokens/groups/son-mai.css) | [tokens/groups/son-mai.json](../../tokens/groups/son-mai.json)
- Trang minh họa mẫu: [examples/son-mai-lotus-page.html](../../examples/son-mai-lotus-page.html)
- Danh sách chủ đề cần bổ sung: [TODO.md](../../TODO.md)
- Tài liệu nguồn và phương pháp xác minh: [docs/PROVENANCE.md](../../docs/PROVENANCE.md) | [research/sources.json](../../research/sources.json)
