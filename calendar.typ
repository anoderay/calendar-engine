// Monthly calendar – Typst
// Build: typst compile calendar.typ
//
// Customisable via data files (separator ";", lines starting with "#" are comments):
//   months.csv      month names    (01;Januar ...)
//   weekdays.csv    weekday names  (1;Montag;Mo ...)
//   holidays.csv    holiday rules  (MM-DD or easter+N / easter-N)
//   extra_days.csv  custom days    (MM-DD yearly or YYYY-MM-DD one-off)

// ================= Settings =================
#let calyear = 2026

// "grid": one week per row (classic month sheet)
// "line": all days of the month in a single row
// can also be set on the command line: typst compile --input layout=line ...
#let sheet-layout = sys.inputs.at("layout", default: "grid")

// page
#let page-width  = 20cm
#let page-height = 8cm
#let page-margin = 1cm

// fonts
#let font = ("Source Sans Pro", "Source Sans 3")
#let month-size   = 18pt
#let weekday-size = 6pt      // grid: full names
#let day-size     = 13pt     // grid
#let line-weekday-size = 7pt // line: short names
#let line-day-size     = 10pt
#let label-size   = 8pt      // holiday line at the bottom

// colours
#let text-color    = black              // ordinary days
#let month-color   = black
#let weekday-color = black
#let sunday-color  = rgb("#ff0000")     // Sundays (numbers and weekday name)
#let holiday-color = rgb("#ff0000")     // holidays (numbers and labels)
#let extra-color   = rgb("#ff0000")     // custom days (birthdays, ...)

// grid layout geometry
#let grid-col = 2.45cm       // column distance
#let grid-row = 0.6cm        // row distance

// vertical positions: baselines, measured from the top edge of the page
#let y-month   = 43.4pt
#let y-weekday = 61.8pt      // grid
#let y-first   = 82.1pt      // grid: first week row
#let label-gap = 17.7pt      // grid: last week row -> holiday line
// line layout geometry
#let line-y-month     = 72pt   // baseline of the month name
#let line-title-gap   = 23pt   // month name -> weekday row
#let line-row-gap     = 17pt   // weekday row -> day row
#let line-label-gap   = 24pt   // day row -> holiday line
#let line-cell        = auto   // horizontal distance between days; auto = fill the row
#let line-margin      = 0.5cm  // left/right space (with line-cell: auto)
                               // with a fixed line-cell the row is centred on the page

// ================= Helpers =================
// read ";"-separated lines; skips empty lines and "#" comments
// (a UTF-8 byte order mark, as written by Excel/Notepad, is removed)
#let read-rows(path) = (read(path).replace("\u{feff}", "").split("\n")
  .map(l => l.trim())
  .filter(l => l != "" and not l.starts-with("#") and l.contains(";"))
  .map(l => l.split(";").map(f => f.trim())))

// Easter Sunday (Gregorian calendar, Gauss/Meeus algorithm)
#let easter(y) = {
  let a = calc.rem(y, 19)
  let b = calc.quo(y, 100)
  let c = calc.rem(y, 100)
  let d = calc.quo(b, 4)
  let e = calc.rem(b, 4)
  let f = calc.quo(b + 8, 25)
  let g = calc.quo(b - f + 1, 3)
  let h = calc.rem(19 * a + b - d - g + 15, 30)
  let i = calc.quo(c, 4)
  let k = calc.rem(c, 4)
  let l = calc.rem(32 + 2 * e + 2 * i - h - k, 7)
  let m = calc.quo(a + 11 * h + 22 * l, 451)
  let n = h + l - 7 * m + 114
  datetime(year: y, month: calc.quo(n, 31), day: calc.rem(n, 31) + 1)
}

#let is-leap(y) = calc.rem(y, 4) == 0 and (calc.rem(y, 100) != 0 or calc.rem(y, 400) == 0)
#let days-in-month(y, m) = (31, if is-leap(y) { 29 } else { 28 }, 31, 30, 31, 30,
                            31, 31, 30, 31, 30, 31).at(m - 1)

// rule -> date in the calendar year (none if it does not fall in this year,
// e.g. a one-off date of another year or 02-29 in a non-leap year)
#let resolve(rule, y) = {
  let bad = "invalid date rule \"" + rule + "\" (expected MM-DD, YYYY-MM-DD or easter±N)"
  if rule.starts-with("easter") {
    let off = rule.slice(6).replace("+", "").trim()
    assert(off.match(regex("^-?\d*$")) != none, message: bad)
    easter(y) + duration(days: if off == "" { 0 } else { int(off) })
  } else {
    assert(rule.match(regex("^(\d{4}-)?\d{1,2}-\d{1,2}$")) != none, message: bad)
    let p = rule.split("-").map(int)
    let (yy, mm, dd) = if p.len() == 3 { p } else { (y,) + p }
    // reject impossible dates (02-30, 2027-02-29 ...); a yearly 02-29 is allowed
    let max-days = if p.len() == 3 { days-in-month(yy, mm) } else { days-in-month(2000, mm) }
    assert(mm >= 1 and mm <= 12 and dd >= 1 and dd <= max-days, message: bad)
    if yy != y or dd > days-in-month(y, mm) { none }
    else { datetime(year: y, month: mm, day: dd) }
  }
}

#let load-days(path, color) = (read-rows(path)
  .map(r => (date: resolve(r.at(0), calyear), name: r.slice(1).join(";"), color: color))
  .filter(e => e.date != none))

// ================= Data =================
#let monthnames = read-rows("months.csv").sorted(key: r => int(r.at(0))).map(r => r.at(1))
#let weekday-rows = read-rows("weekdays.csv").sorted(key: r => int(r.at(0)))
#let weekdays = weekday-rows.map(r => r.at(1))
#let weekdays-short = weekday-rows.map(r => r.at(2, default: r.at(1).clusters().slice(0, 2).join()))
#assert(monthnames.len() == 12, message: "months.csv must contain 12 month names")
#assert(weekdays.len() == 7, message: "weekdays.csv must contain 7 weekdays")
#assert(sheet-layout in ("grid", "line"),
  message: "unknown layout \"" + sheet-layout + "\" (use grid or line)")
#let specials = (load-days("holidays.csv", holiday-color)
              + load-days("extra_days.csv", extra-color)
  ).sorted(key: e => e.date.ordinal())

// ================= Layout =================
#set page(width: page-width, height: page-height, margin: page-margin)
#set text(font: font)

// place text with its baseline at y, left/right-aligned or centred at x
// (x and y measured from the top-left corner of the page)
#let at(x, y, al, body) = context {
  let w = measure(body).width
  let dx = if al == left { x } else if al == right { x - w } else { x - w / 2 }
  place(top + left, dx: dx - page-margin, dy: y - page-margin,
    text(top-edge: "baseline", bottom-edge: "baseline", body))
}

#let month-info(m) = {
  let first = datetime(year: calyear, month: m, day: 1)
  (
    days: days-in-month(calyear, m),
    offset: first.weekday() - 1,             // Monday = 0
    specials: specials.filter(e => e.date.month() == m),
  )
}

// colour of a day number: custom day / holiday > Sunday > normal
#let day-color(info, day, weekday) = {
  let hit = info.specials.filter(e => e.date.day() == day)
  if hit.len() > 0 { hit.at(0).color }
  else if weekday == 6 { sunday-color } else { text-color }
}

#let holiday-line(info) = text(label-size, info.specials
  .map(e => text(fill: e.color, str(e.date.day()) + " " + e.name))
  .join(text(fill: holiday-color, " | ")))

#let month-title(m, y: y-month) = at(page-width / 2, y, center,
  text(month-size, fill: month-color, monthnames.at(m - 1)))

// ---------- layout "grid": one week per row ----------
#let grid-page(m) = context {
  let info = month-info(m)
  let nrows = calc.ceil((info.offset + info.days) / 7)

  // centre the block: x0 = right edge of column 0, west = left edge of first weekday label
  let lw = measure(text(weekday-size, weekdays.at(0))).width
  let x0 = page-width / 2 + (lw - 6 * grid-col) / 2
  let west = x0 - lw

  month-title(m)

  for (i, d) in weekdays.enumerate() {
    at(x0 + i * grid-col, y-weekday, right,
      text(weekday-size, fill: if i == 6 { sunday-color } else { weekday-color }, d))
  }

  for day in range(1, info.days + 1) {
    let pos = info.offset + day - 1
    let wd = calc.rem(pos, 7)
    at(x0 + wd * grid-col, y-first + calc.quo(pos, 7) * grid-row, right,
      text(day-size, fill: day-color(info, day, wd), str(day)))
  }

  if info.specials.len() > 0 {
    at(west, y-first + (nrows - 1) * grid-row + label-gap, left, holiday-line(info))
  }
}

// ---------- layout "line": all days in one row ----------
#let line-page(m) = {
  let info = month-info(m)
  // fixed cell width for every month (sized for 31 days), so all months line up
  let cell = if line-cell == auto { (page-width - 2 * line-margin) / 31 } else { line-cell }
  let x-start = (page-width - 31 * cell) / 2
  let y-weekday = line-y-month + line-title-gap
  let y-day = y-weekday + line-row-gap

  month-title(m, y: line-y-month)

  for day in range(1, info.days + 1) {
    let wd = calc.rem(info.offset + day - 1, 7)
    let x = x-start + (day - 0.5) * cell     // centre of the cell
    at(x, y-weekday, center,
      text(line-weekday-size, fill: if wd == 6 { sunday-color } else { weekday-color },
        weekdays-short.at(wd)))
    at(x, y-day, center,
      text(line-day-size, fill: day-color(info, day, wd), str(day)))
  }

  if info.specials.len() > 0 {
    at(x-start, y-day + line-label-gap, left, holiday-line(info))
  }
}

#for m in range(1, 13) {
  page(if sheet-layout == "line" { line-page(m) } else { grid-page(m) })
}
