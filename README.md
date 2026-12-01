1. Tạo project Godot 4.7, dán `project.godot`, tạo đủ folder theo cây.
2. Dán tất cả file .gd / .gdshader / .tscn đúng đường dẫn.
3. Sửa 2 chỗ đã đánh dấu trong dump:
   - `player_state.gd`: thêm `@export var save_key: StringName = &"player_state"`, bỏ `get_save_key()`.
   - `interactable_base.gd`: thêm `@export var note_body: String`, xử lý `_after_interact()` theo verb;
     `level_builder.gd`: bỏ 2 dòng gán lambda, thay bằng `area.note_body = ...`.
4. Tạo bus audio: Project Settings → Audio → Buses, thêm `SFX` và `Ambience`.
5. Tạo folder `res://audio/sfx` và `res://audio/amb` (rỗng vẫn chạy).
6. F5. Kỳ vọng: console in `[Art][WCAG OK] ...`, không có error đỏ.
7. F9 → kiểm value structure. F10 → xem palette + số contrast + GPU ms.
8. Gửi screenshot cả 2 chế độ. Lúc đó mới chấm thẩm mỹ.

## Export Android
- Renderer: Mobile (tự động qua feature override)
- Textures: ETC2/ASTC bật
- Architectures: arm64-v8a
- Min SDK 24, Target SDK mới nhất
- Permissions: không cần gì

## Chưa có trong bản này (cố ý)
- Mesh asset thật (đang là primitive blockout — geometry là placeholder, hệ màu là thật)
- Audio asset
- Enemy / combat (mới có dodge + i-frame)
- LightmapGI bake (MultiMesh không bake được; xem ghi chú trong level_builder.gd)
- Menu chính / pause UI
