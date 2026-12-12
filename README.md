# Travel Explorer

A Flutter app to explore countries, check the live weather of a destination,
save favorites, plan trips and convert a daily travel budget.

Polytech INTL 2026/2027 · Licence Informatique 3 · Atelier Flutter

## Screenshots

| Explore | Detail | My Trips |
|---|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) | ![My Trips](screenshots/my_trips.png) |

| Trip budget (JPY) | Currency not supported |
|---|---|
| ![Budget](screenshots/budget_jpy.png) | ![Not supported](screenshots/budget_unsupported.png) |

## Features

- **Explore**: grid of ~250 countries (flag, name, capital), search as you type,
  filter by region, sort by name or population, pull to refresh
- **Detail**: country info, live weather, favorite button, "Plan a trip"
- **My Trips**: favorites and planned trips (destination, dates, notes)
- **Persistence**: favorites and trips survive an app restart (shared_preferences)
- **Errors**: no internet, server down, invalid key, quota reached:
  a clear message, and a Retry button only when retrying can help
- **Bonus**: Hero animation on flags, unit tests

## Personal twist: Trip budget

[En 3-4 phrases, avec tes mots : ce que fait la carte, d'où vient le nombre
de jours (trip.days), pourquoi le taux est chargé une seule fois, et ce qui
se passe pour une monnaie non supportée comme TND ou DZD.]

## APIs used

| API | Used for | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Country list (3 pages of 100) | Yes |
| [Open-Meteo](https://open-meteo.com) | Current weather from the country's coordinates | No |
| [Frankfurter](https://frankfurter.dev) | Exchange rates for the trip budget | No |

Note: the weather uses the coordinates of the **center** of the country,
not of the capital.

## How to run

1. Get a free API key on [restcountries.com](https://restcountries.com).
2. Copy `env.example.json` to `env.json` and put your key in it:
   ```json
   { "RC_API_KEY": "your_key_here" }
   ```
   `env.json` is in `.gitignore`: the key is never committed.
3. Run:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```
4. On Chrome, add `localhost` to your key's allowed origins, and use a fixed
   port so favorites and trips are kept between runs:
   ```bash
   flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
   ```

Run the tests:
```bash
flutter test
```

## Project structure

```
lib/
  models/      Country, Weather, Trip
  services/    CountryService, WeatherService, CurrencyService, ApiException
  providers/   CountryProvider, FavoritesProvider, TripsProvider
  screens/     Explore, Detail, My Trips, Trip form
  widgets/     CountryCard, CountryFlag, WeatherCard, TripBudgetCard
```

## AI usage

See [AI_LOG.md](AI_LOG.md).