# BreakFastTimeApp — Flutter food-ordering UI demo

Screens: 點餐 menu (category circles, promo banner, product list, floating cart button),
store picker sheet, product detail with quantity, cart & checkout, search, 首頁, 會員.
State: provider (StoreState, CartState). Data: lib/data/mock_data.dart (swap for an API later).

## Run
    flutter create . --project-name order_app --platforms ios,android
    flutter pub get
    flutter run

## Announcements backend (活動公告)
The home page's 最新消息 comes from a small Dart server in `server/`.

    cd server
    dart pub get
    dart run bin/server.dart

- Admin page: http://localhost:8080/admin — add / edit / delete announcements.
  The admin token is printed when the server starts (saved in `server/data/.admin_token`,
  or set your own with `ADMIN_TOKEN=... dart run bin/server.dart`).
- API: `GET /api/announcements` (public); POST / PUT / DELETE need `Authorization: Bearer <token>`.
- Data is stored in `server/data/announcements.json`.
- Simulator uses `http://localhost:8080` by default. For a real iPhone on the same Wi-Fi:
  `flutter run --dart-define=API_BASE_URL=http://<your-Mac-IP>:8080`
