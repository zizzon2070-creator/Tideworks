# TIDEWORKS — COLOR DIRECTION

## Value Structure (kiểm bằng F9)
| Layer            | Role                  | OKLCH L |
|------------------|-----------------------|---------|
| Background       | sky / horizon         | 0.80 / 0.70 |
| Secondary bg     | far                   | 0.62 |
| Surface          | stone / stone_wet     | 0.52 / 0.40 |
| Foreground       | stone_dark / wood     | 0.33 / 0.41 |
| Primary focal    | amber                 | 0.79 |
| Secondary focal  | beacon                | 0.70 |
| Shadow           | shadow                | 0.11 |

Focal SÁNG hơn nền, không tối hơn — vì thế giới tối, ánh sáng là thứ dẫn đường.
Nếu F9 mà không biết đi đâu: sửa L trước, tuyệt đối không thêm màu.

## Chroma Budget
- Low  (C ≤ 0.035): sky, horizon, far, stone*, shadow, ui*  → ~80% diện tích
- Med  (C 0.04–0.09): moss, wood, brass, water*             → ~15%
- High (C ≥ 0.10)   : amber, beacon, danger, success        → ≤ 8%

## Hue Strategy
Analogous lạnh 200–250 (đá, nước, trời) + lệch 152 (rêu).
Accent nóng 72 (amber) = tương phản nóng/lạnh, không phải bổ túc bánh xe.
Lý do: trong thế giới lạnh, nguồn sáng ấm là tín hiệu "có người / có đường".

## Semantic Roles
primary=amber (dẫn đường) · secondary=beacon (tương tác) · danger · success · warning
text / text_muted / ui_surface / ui_outline
KHÔNG dùng semantic role cho trang trí.

## Lighting
Sun lạnh (L .93 C .018 H 232) + đèn ấm amber. AgX tonemap giữ hue khi nén highlight.
Mood đổi theo region: dock → yard → pump (tối, ấm) → tower (loãng, sáng) → crypt (đặc, lạnh).

## Trạng thái validation
- [x] WCAG tính tự động lúc boot, log ra console
- [x] Công cụ grayscale (F9) và palette panel (F10)
- [ ] CHƯA xem render thật → chưa được kết luận đẹp/xấu
