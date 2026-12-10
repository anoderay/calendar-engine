# Typst Monthly Calendar

A printable monthly calendar written in [Typst](https://typst.app): 12 pages, one per month,
20 × 8 cm by default. Sundays and holidays are highlighted, and each month lists its holidays
along the bottom. Holidays are calculated for any year, and you can add your own days
such as birthdays.

Two layouts are available:

- **grid**: one week per row (classic month sheet)
- **line**: all days of the month in a single row

## Files

| File | Purpose |
|---|---|
| `calendar.typ` | The calendar. All settings are at the top. |
| `months.csv` | Month names |
| `weekdays.csv` | Weekday names (full and short) |
| `holidays.csv` | Holiday rules |
| `extra_days.csv` | Your own days (birthdays, anniversaries, …) |

## Build

```sh
typst compile calendar.typ                     # grid layout
typst compile --input layout=line calendar.typ # line layout
```

This writes `calendar.pdf`. Add a second filename to choose a different output name.

### Font

The default font is Source Sans Pro, or Source Sans 3 if that is installed instead. Both are free
([Source Sans on GitHub](https://github.com/adobe-fonts/source-sans)). If neither is installed
system-wide, point Typst to a folder that has the font files:

```sh
typst compile --font-path path/to/fonts calendar.typ
```

To use a different font, change `font` in the settings.

## Data files

All data files use `;` as the separator. Lines that start with `#` are comments, and empty lines
are ignored. Save the files as UTF-8.

### `months.csv`

```
01;Januar
02;Februar
...
```

There must be exactly 12 entries. To translate the calendar, replace the names.

### `weekdays.csv`

```
1;Montag;Mo
2;Dienstag;Di
...
7;Sonntag;So
```

Number, full name (used by the grid layout), and short name (used by the line layout). If you
leave out the short name, the first two letters of the full name are used. There must be exactly
7 entries, starting with Monday. Day 7 is treated as Sunday.

### `holidays.csv` and `extra_days.csv`

Each line is `rule;label`. A rule can be:

| Rule | Meaning | Example |
|---|---|---|
| `MM-DD` | same date every year | `12-25;Erster Weihnachtstag` |
| `easter+N` / `easter-N` | N days after/before Easter Sunday | `easter+39;Christi Himmelfahrt` |
| `easter` | Easter Sunday itself | `easter;Ostersonntag` |
| `YYYY-MM-DD` | one-off date, shown only in that year | `2026-09-12;Hochzeit` |

Easter is calculated with the Gregorian algorithm, so the moving holidays are correct for any
year. A yearly `02-29` only appears in leap years. If a rule is invalid (for example `13-01`,
`02-30` or a typo in `easter`), compilation stops with an error that names the bad rule.

`holidays.csv` comes set up for Germany (Hesse). Add or remove lines to match your country or
state. The two files work the same way. The only difference is that they can use separate
colours (`holiday-color` and `extra-color`).

Some holidays follow neither a fixed date nor Easter. One example is Buß- und Bettag in Saxony,
the Wednesday before 23 November. Add these as one-off `YYYY-MM-DD` entries for each year.

## Settings

All settings are at the top of `calendar.typ`.

| Setting | Default | Description |
|---|---|---|
| `calyear` | `2026` | Year |
| `sheet-layout` | `"grid"` | `"grid"` or `"line"`. You can also set it with `--input layout=…` |
| `page-width`, `page-height`, `page-margin` | 20cm, 8cm, 1cm | Page format |
| `font` | Source Sans Pro / 3 | Font family (list of fallbacks) |
| `month-size` | 18pt | Month name |
| `weekday-size`, `day-size` | 6pt, 13pt | Weekday names and day numbers (grid) |
| `line-weekday-size`, `line-day-size` | 7pt, 10pt | Weekday names and day numbers (line) |
| `label-size` | 8pt | Holiday line at the bottom |
| `text-color` | black | Ordinary days |
| `month-color`, `weekday-color` | black | Month name, weekday names |
| `sunday-color` | red | Sundays |
| `holiday-color` | red | Holidays, and the separators in the holiday line |
| `extra-color` | red | Days from `extra_days.csv` |

### Grid layout geometry

| Setting | Default | Description |
|---|---|---|
| `grid-col` | 2.45cm | Horizontal distance between weekday columns |
| `grid-row` | 0.6cm | Vertical distance between weeks |
| `y-month` | 43.4pt | Baseline of the month name, measured from the top edge of the page |
| `y-weekday` | 61.8pt | Baseline of the weekday row |
| `y-first` | 82.1pt | Baseline of the first week |
| `label-gap` | 17.7pt | Last week → holiday line |

### Line layout geometry

| Setting | Default | Description |
|---|---|---|
| `line-y-month` | 72pt | Baseline of the month name, measured from the top edge of the page |
| `line-title-gap` | 23pt | Month name → weekday row |
| `line-row-gap` | 17pt | Weekday row → day row |
| `line-label-gap` | 24pt | Day row → holiday line |
| `line-cell` | `auto` | Distance between days. `auto` fills the row, and a length such as `6.5mm` sets a fixed spacing with the row centred on the page |
| `line-margin` | 0.5cm | Left/right space when `line-cell` is `auto` |

Cell width is always sized for 31 days, so the same date sits in the same position in every month.

## Notes

- The week always starts on Monday.
- If two entries fall on the same day, both appear in the holiday line. The day number takes the
  colour of the first one, and holidays come before your own days.
- If `line-cell` is set so large that 31 days don't fit, the row runs off the page. No warning
  is shown.
