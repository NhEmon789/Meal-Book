# Meal Book tests

Copy this `test/` folder into the project root (merge with the existing one).

    flutter gen-l10n
    flutter analyze
    flutter test                       # everything
    flutter test test/unit             # fast logic tests only
    flutter test test/widget           # screen tests
    flutter test --coverage            # coverage/lcov.info

test/
  helpers/     memory_fixture.dart (small mess + month), pump_app.dart (phone-size app + tap helpers)
  unit/        amount parser, formatting + dates, MonthSummary (two Excel fixtures + random property test),
               duty split / assignRange, models, ARB files + error texts
  data/        every rule of the in-memory repositories (permissions, settled month, history, soft delete)
  providers/   demo seed, Riverpod providers, settings
  widget/      navigation + Home, Settings, Meals, Bazar, Members, Duty, Summary
