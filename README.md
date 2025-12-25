# 🎮 Task Manager - Cyberpunk Edition

Aplikasi Task Manager dengan tema **Cyberpunk/Neon** yang futuristik dan eye-catching.

## ✨ Preview

```
┌─────────────────────────────────────┐
│  ▓▓ TASK MANAGER                 ⋮ │
│  4 tasks pending                    │
├─────────────────────────────────────┤
│  ┌─────────┐┌─────────┐┌─────────┐  │
│  │ ◉ 3     ││ ◉ 1     ││ ◉ 1     │  │
│  │ PENDING ││COMPLETED││ OVERDUE │  │
│  └─────────┘└─────────┘└─────────┘  │
├─────────────────────────────────────┤
│  🔍 Search tasks...                 │
│  [All] [Pending] [Completed]        │
├─────────────────────────────────────┤
│  ┌─────────────────────────────┐    │
│  │ ◉ Urgent          ☐        │    │
│  │ Fix Critical Bug            │    │
│  │ Database connection issue   │    │
│  │ ⏱ Today       Dec 25, 14:30│    │
│  └─────────────────────────────┘    │
│                                     │
│                              [+]    │
└─────────────────────────────────────┘
```

## 🎨 Tema & Design

**Cyberpunk/Neon Aesthetic:**
- 🌑 Dark background (#0A0A0F)
- 💎 Neon Cyan (#00F5FF) - Primary
- 💗 Neon Pink (#FF00E5) - Secondary  
- 💜 Neon Purple (#BF00FF) - Accent
- 💚 Neon Green (#00FF9F) - Success
- 💛 Neon Yellow (#FFE600) - Warning
- 🧡 Neon Orange (#FF6B00) - High Priority
- ❤️ Neon Red (#FF0055) - Urgent/Error

## 📱 Fitur

### CRUD Operations
- **Create** - Tambah task baru dengan title, description, priority, due date
- **Read** - Lihat daftar task dengan statistik dan filter
- **Update** - Edit task yang sudah ada
- **Delete** - Hapus task dengan swipe gesture

### Fitur Tambahan
- 🔍 **Search** - Cari task berdasarkan title/description
- 🏷️ **Priority Levels** - Low, Medium, High, Urgent
- 📅 **Due Dates** - Set dan track deadline
- ✅ **Completion Toggle** - Tandai task selesai/pending
- 📊 **Statistics** - Dashboard pending/completed/overdue
- 🎯 **Filters** - Filter by All/Pending/Completed
- ⚡ **Overdue Detection** - Otomatis deteksi task terlambat
- 🗑️ **Bulk Delete** - Hapus semua completed tasks

## 📁 Struktur Project

```
lib/
├── main.dart                    # Entry point
├── models/
│   └── task.dart               # Model Task
├── services/
│   └── database_helper.dart    # Hive database service
├── screens/
│   ├── home_screen.dart        # Dashboard utama
│   └── task_editor_screen.dart # Create/Edit task
├── widgets/
│   ├── task_card.dart          # Card component
│   └── common_widgets.dart     # Stats, Empty state
└── utils/
    └── app_theme.dart          # Cyberpunk theme
```

## 🚀 Cara Menjalankan

```bash
# Masuk ke folder project
cd flutter_task_app

# Generate platform files
flutter create .

# Install dependencies
flutter pub get

# Jalankan di browser
flutter run -d chrome

# Atau di Edge
flutter run -d edge
```

## 🛠️ Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  hive: ^2.2.3           # NoSQL database (web-compatible)
  hive_flutter: ^1.1.0   # Hive Flutter integration
  uuid: ^4.2.1           # Generate unique IDs
  intl: ^0.18.1          # Date formatting
```

## 🎯 Priority System

| Priority | Color | Description |
|----------|-------|-------------|
| 🟢 Low | Neon Green | Nice to have |
| 🟡 Medium | Neon Yellow | Normal priority |
| 🟠 High | Neon Orange | Important |
| 🔴 Urgent | Neon Red | Critical/ASAP |

## 💡 Tips

- Swipe task ke kiri untuk menghapus
- Tap checkbox untuk toggle completion
- Tap card untuk edit task
- Pull down untuk refresh
- Gunakan filter untuk fokus pada pending tasks

---

Made with 💜 & ☕ | Cyberpunk Theme 2024
