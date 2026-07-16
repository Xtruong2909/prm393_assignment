<div align="center">
  <img src="docs/assets/hero.svg" alt="Beverage Manager — from table to takeaway, one smooth workflow" width="100%" />

  <br />

  <p>
    <strong>Nền tảng quản lý quán nước local-first, kết nối vận hành tại bàn, quầy pha chế, đơn online và báo cáo trong một ứng dụng Flutter.</strong>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.44.6-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.44.6" />
    <img src="https://img.shields.io/badge/Dart-%5E3.10.7-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.10.7 or later" />
    <img src="https://img.shields.io/badge/SQLite-Local--first-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite local-first" />
    <img src="https://img.shields.io/badge/Material-3-6750A4?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3" />
  </p>

  <p>
    <a href="#-tổng-quan">Tổng quan</a> ·
    <a href="#-tính-năng-nổi-bật">Tính năng</a> ·
    <a href="#-kiến-trúc-hệ-thống">Kiến trúc</a> ·
    <a href="#-bắt-đầu-nhanh">Cài đặt</a> ·
    <a href="#-tài-khoản-demo">Demo</a>
  </p>
</div>

---

## ✨ Tổng quan

**Beverage Manager** mô phỏng trọn vẹn vòng đời vận hành của một quán nước: nhân viên chọn bàn và tạo đơn, bartender tiếp nhận hàng đợi, khách theo dõi trạng thái, nhân viên xác nhận thanh toán, còn quản trị viên quản lý dữ liệu và xem doanh thu.

Dữ liệu được lưu trực tiếp bằng SQLite, không cần dựng backend hay cấu hình biến môi trường. Dự án phù hợp cho bài tập Flutter, prototype POS nhỏ và demo kiến trúc ứng dụng local-first.

<table>
  <tr>
    <td width="25%" align="center">🪑<br /><strong>Quản lý bàn</strong><br /><sub>Empty · Reserved · Occupied</sub></td>
    <td width="25%" align="center">🧋<br /><strong>Gọi món linh hoạt</strong><br /><sub>Tại bàn hoặc đơn online</sub></td>
    <td width="25%" align="center">⚡<br /><strong>Hàng đợi pha chế</strong><br /><sub>Pending · Preparing · Ready</sub></td>
    <td width="25%" align="center">📈<br /><strong>Báo cáo tức thời</strong><br /><sub>Doanh thu và món bán chạy</sub></td>
  </tr>
</table>

## 🚀 Tính năng nổi bật

- **Xác thực và phân quyền:** điều hướng giao diện riêng cho `Admin`, `Waiter`, `Bartender` và `Customer`.
- **Sơ đồ bàn trực quan:** theo dõi trạng thái bàn, mở chi tiết bàn, gọi món và giải phóng bàn sau thanh toán.
- **Thực đơn có tìm kiếm:** lọc theo danh mục, hiển thị ảnh sản phẩm, tăng/giảm số lượng và ghi chú món.
- **Hai kênh đặt hàng:** nhân viên phục vụ tạo đơn tại bàn; khách hàng tự đặt đơn online.
- **Kitchen display workflow:** bartender xem hàng đợi theo tab và chuyển trạng thái đơn theo từng bước.
- **Theo dõi và thanh toán:** xem tiến trình đồ uống, chi tiết hóa đơn và cập nhật bàn về `Empty` trong cùng transaction.
- **Quản trị dữ liệu:** quản lý sản phẩm; xem, phân vai trò và xóa tài khoản với kiểm tra quyền ở từng màn hình.
- **Báo cáo kinh doanh:** tổng số đơn, tổng doanh thu, số lượng bán và doanh thu theo sản phẩm.
- **Dữ liệu khởi tạo sẵn:** tài khoản, 8 bàn và danh mục đồ uống mẫu để chạy demo ngay.

## 👥 Phân quyền

| Vai trò | Không gian làm việc | Quyền chính |
| :-- | :-- | :-- |
| **Admin** | Admin Dashboard | Quản lý tài khoản, sản phẩm, báo cáo và xem hàng đợi |
| **Waiter** | Table Map | Chọn bàn, tạo đơn, xem món đang phục vụ và thanh toán |
| **Bartender** | Order Queue | Nhận đơn, bắt đầu pha chế và đánh dấu hoàn thành |
| **Customer** | Beverage Online | Đăng ký, tự đặt món online và xem lịch sử đơn |

## 🔄 Vòng đời một đơn hàng

```mermaid
flowchart LR
    A{Nguồn đơn hàng}
    A -->|Tại quán| B[Waiter chọn bàn]
    A -->|Online| C[Customer chọn món]
    B --> D[Menu và giỏ hàng]
    C --> D
    D --> E["Tạo đơn • Pending"]
    E --> F["Bartender nhận đơn • Preparing"]
    F --> G["Pha chế xong • Ready"]
    G --> H["Xác nhận thanh toán • Paid"]
    H --> I{Có bàn?}
    I -->|Có| J["Cập nhật bàn • Empty"]
    I -->|Không| K[Hoàn tất đơn online]

    classDef teal fill:#D9FFF8,stroke:#00A68F,color:#063F3A,stroke-width:2px;
    classDef orange fill:#FFF0DF,stroke:#FF7A00,color:#663100,stroke-width:2px;
    class E,F,G teal;
    class H,J,K orange;
```

## 🏗 Kiến trúc hệ thống

Ứng dụng dùng kiến trúc gọn nhẹ theo hướng **UI → state/session → repository → local database**. Các thao tác tạo đơn và thanh toán chạy trong SQLite transaction để giữ nhất quán giữa đơn hàng, chi tiết đơn và trạng thái bàn.

```mermaid
flowchart TB
    subgraph Actors[Người dùng]
        A1[Admin]
        A2[Waiter]
        A3[Bartender]
        A4[Customer]
    end

    subgraph App[Flutter Application]
        UI["Presentation • Material 3 screens"]
        ST["State • Screen state + AuthSession"]
        CP["CartProvider • ChangeNotifier"]
        REPO["Repository • DatabaseHelper"]
        MODEL["Domain entities"]
    end

    DB[(SQLite database)]
    IMG[Remote product images]

    A1 --> UI
    A2 --> UI
    A3 --> UI
    A4 --> UI
    UI --> ST
    CP -. registered provider .-> UI
    ST --> REPO
    UI --> MODEL
    REPO --> MODEL
    REPO --> DB
    IMG --> UI
```

### Mô hình dữ liệu

```mermaid
erDiagram
    USERS ||--o{ MEAL_ORDERS : "serves as waiter"
    USERS ||--o{ MEAL_ORDERS : "places as customer"
    DINING_TABLES ||--o{ MEAL_ORDERS : hosts
    MEAL_ORDERS ||--|{ ORDER_DETAILS : contains
    PRODUCTS ||--o{ ORDER_DETAILS : appears_in

    USERS {
        int UserID PK
        string Username UK
        string Password
        string FullName
        string Role
    }
    DINING_TABLES {
        int TableID PK
        string TableName
        string Status
    }
    PRODUCTS {
        int ProductID PK
        string ProductName
        string Category
        double Price
        string Description
        string ImageUrl
    }
    INGREDIENTS {
        int IngredientID PK
        string IngredientName
        double StockQuantity
        string Unit
    }
    MEAL_ORDERS {
        int OrderID PK
        int TableID FK
        int WaiterID FK
        int CustomerID FK
        double TotalAmount
        string Status
        datetime CreatedAt
    }
    ORDER_DETAILS {
        int OrderDetailID PK
        int OrderID FK
        int ProductID FK
        int Quantity
        string Note
    }
```

> `Ingredients` đã có trong schema và domain model, sẵn sàng cho giai đoạn mở rộng quản lý tồn kho.

## 🧰 Công nghệ sử dụng

| Thành phần | Công nghệ | Vai trò |
| :-- | :-- | :-- |
| UI framework | Flutter + Material 3 | Giao diện đa nền tảng |
| Ngôn ngữ | Dart | Toàn bộ application code |
| Local database | `sqflite` | Lưu tài khoản, bàn, sản phẩm và đơn hàng |
| Web database | `sqflite_common_ffi_web` | SQLite-compatible storage trên web |
| State management | `provider` | Đăng ký `CartProvider` bằng `ChangeNotifier` |
| Path utilities | `path` | Tạo đường dẫn database nhất quán |
| Notifications | `flutter_local_notifications` | Nền tảng cho thông báo cục bộ |
| Testing | `flutter_test` | Widget smoke test cho màn hình đăng nhập |

## ⚡ Bắt đầu nhanh

### Yêu cầu

- [Flutter SDK](https://docs.flutter.dev/get-started/install) tương thích với Dart `^3.10.7`.
- Android Studio, Xcode hoặc trình duyệt Chrome tùy thiết bị đích.
- Git.

### Cài đặt và chạy

```bash
git clone <repository-url>
cd prm393_assignment
flutter pub get
flutter run
```

Chọn thiết bị cụ thể khi cần:

```bash
flutter devices
flutter run -d chrome
flutter run -d <device-id>
```

Database `cafeteria_system.db` được tạo tự động ở lần chạy đầu tiên và được seed sẵn dữ liệu demo.

## 🔐 Tài khoản demo

| Vai trò | Username | Password | Màn hình sau đăng nhập |
| :-- | :-- | :--: | :-- |
| Admin | `admin` | `123` | Quản trị quán nước |
| Waiter | `waiter1` | `123` | Sơ đồ bàn |
| Bartender | `bar1` | `123` | Hàng đợi pha chế |
| Customer | `truong` | `123` | Đặt món online |

> [!WARNING]
> Tài khoản trên chỉ dành cho demo. Mật khẩu đang được lưu dạng plain text trong SQLite; không sử dụng mô hình xác thực này cho production.

## 🗂 Cấu trúc dự án

```text
prm393_assignment/
├── lib/
│   ├── entity/              # User, product, table, order và ingredient models
│   ├── provider/            # ChangeNotifier state cho giỏ hàng
│   ├── repository/          # SQLite access và phiên đăng nhập
│   ├── view/                # Các màn hình theo vai trò/nghiệp vụ
│   └── main.dart            # Bootstrap, database init và Material theme
├── docs/
│   └── assets/              # Logo và hero artwork cho tài liệu
├── test/
│   └── widget_test.dart     # Login screen smoke test
├── android/ · ios/ · web/   # Platform runners chính
├── linux/ · macos/ · windows/
├── pubspec.yaml
└── README.md
```

## 🧪 Kiểm tra chất lượng

```bash
# Phân tích static code
flutter analyze

# Chạy toàn bộ test
flutter test

# Tự động format Dart source
dart format lib test
```

Widget smoke test hiện kiểm tra ứng dụng render đúng màn hình đăng nhập và CTA chính.

## 📱 Nền tảng

| Platform | Trạng thái | Ghi chú |
| :-- | :--: | :-- |
| Android | ✅ | Flutter runner + `sqflite` |
| iOS | ✅ | Flutter runner + `sqflite` |
| macOS | ✅ | Được `sqflite` hỗ trợ |
| Web | 🧪 | Dùng `sqflite_common_ffi_web` |
| Windows / Linux | ⚙️ | Đã có runner; cần cấu hình SQLite FFI trước khi dùng database |

## 🛣 Roadmap

- [ ] Mã hóa mật khẩu và bổ sung secure session storage.
- [ ] Hoàn thiện quản lý nguyên liệu, tồn kho và cảnh báo sắp hết hàng.
- [ ] Đồng bộ dữ liệu thời gian thực giữa nhiều thiết bị trong quán.
- [ ] Tích hợp thanh toán QR và xuất hóa đơn.
- [ ] Thông báo local khi bartender cập nhật trạng thái đơn.
- [ ] Bổ sung test cho repository, phân quyền và transaction thanh toán.
- [ ] Chuẩn hóa localization tiếng Việt/tiếng Anh.

## 🤝 Đóng góp

1. Fork repository và tạo branch từ `main`.
2. Thực hiện thay đổi nhỏ, tập trung vào một mục tiêu.
3. Chạy `dart format lib test`, `flutter analyze` và `flutter test`.
4. Mở Pull Request, mô tả rõ hành vi trước/sau và đính kèm ảnh nếu thay đổi UI.

## ⚠️ Lưu ý kỹ thuật

- Dự án hiện là **demo local-first**; chưa có backend hoặc cơ chế đồng bộ đa thiết bị.
- Nâng database từ version cũ hơn `5` sẽ tạo lại schema và có thể xóa dữ liệu cục bộ cũ.
- Ảnh sản phẩm mẫu được tải từ URL bên ngoài nên cần kết nối mạng để hiển thị đầy đủ.
- Repository chưa có file giấy phép; mọi quyền được bảo lưu cho đến khi một license được bổ sung.

## 👥 Đội ngũ phát triển

Dự án được thực hiện bởi nhóm sinh viên lớp PRM393.

### Contributors

<a href="https://github.com/Xtruong2909">
  <img src="https://github.com/Xtruong2909.png" width="60px;" alt="Nguyễn Xuân Trường"/>
</a>
<a href="https://github.com/KhoaVNG">
  <img src="https://github.com/KhoaVNG.png" width="60px;" alt="Nguyễn Đăng Khoa"/>
</a>
<a href="https://github.com/zienk">
  <img src="https://github.com/zienk.png" width="60px;" alt="Nguyễn Ngọc Viên"/>
</a>
<a href="https://github.com/MingoUwU">
  <img src="https://github.com/MingoUwU.png" width="60px;" alt="Nguyễn Trung Nam"/>
</a>
<a href="https://github.com/huystp">
  <img src="https://github.com/huystp.png" width="60px;" alt="Lê Minh Huy"/>
</a>

### Chi tiết đóng góp

| Thành viên | Vai trò | Trách nhiệm | Đóng góp chính |
| :---: | :--- | :--- | :--- |
| <a href="https://github.com/Xtruong2909"><img src="https://github.com/Xtruong2909.png?size=96" width="48" height="48" alt="Avatar GitHub của Nguyễn Xuân Trường" /></a><br />**Nguyễn Xuân Trường**<br />[@Xtruong2909](https://github.com/Xtruong2909) | **Leader** | Lập kế hoạch, điều phối, thiết kế kiến trúc hệ thống, tích hợp module và quản lý GitHub. | Dẫn dắt phát triển, review code, kiểm soát chất lượng và tích hợp tính năng. |
| <a href="https://github.com/KhoaVNG"><img src="https://github.com/KhoaVNG.png?size=96" width="48" height="48" alt="Avatar GitHub của Nguyễn Đăng Khoa" /></a><br />**Nguyễn Đăng Khoa**<br />[@KhoaVNG](https://github.com/KhoaVNG) | Member | Phát triển tính năng khách hàng, xác thực, thiết kế DB và chuẩn bị tài liệu kỹ thuật. | Đăng nhập/đăng ký, đặt hàng và đóng góp báo cáo kỹ thuật. |
| <a href="https://github.com/zienk"><img src="https://github.com/zienk.png?size=96" width="48" height="48" alt="Avatar GitHub của Nguyễn Ngọc Viên" /></a><br />**Nguyễn Ngọc Viên**<br />[@zienk](https://github.com/zienk) | Member | Quản lý sản phẩm, thực đơn, thiết kế UI/UX và tối ưu hiệu năng. | CRUD sản phẩm, cải thiện giao diện và fix bug. |
| <a href="https://github.com/MingoUwU"><img src="https://github.com/MingoUwU.png?size=96" width="48" height="48" alt="Avatar GitHub của Nguyễn Trung Nam" /></a><br />**Nguyễn Trung Nam**<br />[@MingoUwU](https://github.com/MingoUwU) | Member | Quản lý đơn hàng, xác nhận thanh toán và báo cáo. Hỗ trợ test và DB. | Workflow xử lý đơn, báo cáo doanh thu và unit test. |
| <a href="https://github.com/huystp"><img src="https://github.com/huystp.png?size=96" width="48" height="48" alt="Avatar GitHub của Lê Minh Huy" /></a><br />**Lê Minh Huy**<br />[@huystp](https://github.com/huystp) | Member | Thiết kế schema DB, triển khai SQLite operations và thực hiện testing. | Phát triển database helper và kiểm thử chức năng. |

---

<div align="center">
  <img src="docs/assets/logo.svg" alt="Beverage Manager logo" width="72" />
  <br />
  <strong>Made for smoother beverage operations.</strong>
  <br />
  <sub>PRM393 Assignment · Flutter · SQLite · Material 3</sub>
</div>
