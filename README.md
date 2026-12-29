# CurrencyMate

A currency converter for travellers, made with Flutter. It uses the daily rates of the European Central Bank and keeps working offline with the last rates it downloaded.

| Convert | Rates | 30-day chart |
|---|---|---|
| ![Convert](docs/convert.png) | ![Rates](docs/rates.png) | ![Chart](docs/chart.png) |

## Features

- Converts while you type, with a button to swap the two currencies. Invalid amounts are refused.
- Rates list for any base currency. Starred currencies stay on top.
- Chart of the last 30 days for each rate, with the highest and lowest values.
- History of the last 20 conversions you save.
- Shows the date of the rates, and says so when there is no connection.
- Light and dark themes.

## Run it

Needs Flutter 3.50 or later.

```sh
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## APK

GitHub Actions builds an APK on every push. Open the **Actions** tab, pick the latest run and download `currency-mate-apk`.

## Structure

| Folder | Role |
|---|---|
| `lib/models` | Rates, conversions, and reading and formatting amounts |
| `lib/services` | Downloads rates with `http`, saves data with `shared_preferences` |
| `lib/providers` | App state with `provider` |
| `lib/screens` | Converter, rates, 30-day chart, history |
| `lib/widgets` | Currency picker, chart, loading and error states |

## Data

Rates come from the free [Frankfurter API](https://frankfurter.dev). They change on working days and cover 30 currencies. The Tunisian dinar is not one of them.
