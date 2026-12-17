# BreakFastTimeApp — Flutter food-ordering UI demo

Screens: 點餐 menu (category circles, promo banner, product list, floating cart button),
store picker sheet, product detail with quantity, cart & checkout, search, 首頁, 會員.
State: provider (StoreState, CartState). Data: lib/data/mock_data.dart (swap for an API later).

## Run
    flutter create . --project-name order_app --platforms ios,android
    flutter pub get
    flutter run
