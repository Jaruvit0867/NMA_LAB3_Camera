# Flutter Camera App

แอปกล้องถ่ายรูปสำหรับ Android/iOS พัฒนาด้วย Flutter

## Features

- ถ่ายรูปและบันทึกลง Gallery อัตโนมัติ
- สลับกล้องหน้า-หลัง
- เลือก Filter แบบ real-time (6 แบบ)

## Screenshots

| Normal | Grayscale Filter |
|--------|------------------|
| ![preview](assets/app_preview.png) | ![filter](assets/filter_demo.png) |

## Filters

- None (ไม่ใช้ filter)
- Grayscale (ขาวดำ)
- Sepia (โทนน้ำตาล)
- Vintage (โทน retro)
- Cold (โทนเย็น)
- Warm (โทนอุ่น)

## Getting Started

```bash
# ติดตั้ง dependencies
flutter pub get

# รันแอป
flutter run
```

## Dependencies

- `camera` - เข้าถึงกล้อง
- `gallery_saver_plus` - บันทึกรูปลง Gallery
- `path_provider` - จัดการ path ไฟล์

## Notes

- iOS Simulator ไม่รองรับกล้อง ต้องทดสอบบนอุปกรณ์จริง
- Android Emulator ใช้ VirtualScene หรือ Webcam ได้

## License

MIT
