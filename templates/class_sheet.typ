// Class sheet: one A4 page per class with what a player needs to build the hero
// (stats, starting kit, resource) and the table of what each level gives, from 1 to 20.
// It replaces cards that would only list choices by level (README.txt, global house rules).
// Each class has its sheet in game/class/<class>/<class>_class_sheet.typ; tools/export_cards.py exports it
// to build/game/class/<class>/. Rules already on a card are not repeated here: the sheet names the card.

#import "creat_frame.typ": icon_image, ink, hair
#import "/templates/style.typ": reminder_color
#import "/templates/table.typ": game_table, table_label
#import "/templates/version.typ": version_stamp
#import "/templates/codex_marks.typ": codex_entries, page_footer

#let sheet_tracking = 2pt

#let section_title(body) = {
  v(5mm, weak: true)
  text(size: 8pt, tracking: sheet_tracking, weight: "bold", upper(body))
  v(2.5mm)
}

// Features of a subclass, or any list by level: the level on the left.
#let by_level(..rows) = grid(columns: (6mm, 1fr), row-gutter: 1.8mm,
  ..rows.pos().map(((lvl, body)) => (text(weight: "bold", str(lvl)), body)).flatten())

// A stat increase or other minor line of the table, in gray.
#let minor(body) = text(fill: reminder_color, body)

// A five-pointed star, filled or outlined, drawn so both kinds have the same size.
#let star(filled, size: 3.6mm) = {
  let pts = range(10).map(i => {
    let r = if calc.even(i) { size / 2 } else { size / 5 }
    let a = -90deg + i * 36deg
    (size / 2 + r * calc.cos(a), size / 2 + r * calc.sin(a))
  })
  box(width: size, height: size, baseline: 20%, place(polygon(
    fill: if filled { ink } else { none },
    stroke: 0.6pt + ink,
    ..pts)))
}

// Difficulty: 1 to 3 stars and a word.
#let difficulty_value(n) = box(range(3).map(i => star(i < n)).join(h(0.8mm)))

// A subclass that isn't open to everyone at level 3 (the GM unlocks it): a padlock before
// its title.
#let locked(title) = [#box(baseline: 12%, icon_image("sheets/padlock.svg", 2.8mm)) #h(1mm) #title]

// name: class name. icon: file in art/icons/. intro: one sentence.
// info: ((label, value), ...). resource: content or none.
// levels: 20 entries of (tier, features), tier being none before spells (or always, for a
// class without spells: the Tier column is then hidden).
// boxes: ((title, content), ...) shown side by side under the table.
#let class_sheet(name: "", icon: none, intro: none, difficulty: none, description: none, info: (), resource: none, levels: (), boxes: ()) = {
  set page(paper: "a4", margin: (x: 14mm, y: 12mm), header: none,
    footer: page_footer(version_stamp("Class sheet: " + name, size: 6pt)))
  set text(size: 9.5pt)
  set par(leading: 0.45em)
  codex_entries()

  // Header: icon, name, and under the name how the class plays (gray italics), or its old
  // one-sentence intro.
  let new_layout = description != none or difficulty != none
  let step(body) = text(size: 6.5pt, tracking: 1.2pt, weight: "bold", fill: reminder_color, upper(body))
  let facts = if difficulty != none { (("Difficulty", difficulty_value(difficulty)),) + info } else { info }
  let facts_line = grid(columns: facts.len(), column-gutter: 7mm, align: horizon,
    ..facts.map(((l, v)) => grid(columns: 2, column-gutter: 2.2mm, align: horizon, step(l), v)))
  grid(columns: (auto, 1fr), column-gutter: 6mm, align: horizon,
    if icon != none { icon_image(icon, if new_layout { 26mm } else { 16mm }) },
    stack(spacing: 1.8mm,
      text(size: 24pt, tracking: 6pt, upper(name)),
      if description != none {
        par(justify: true, leading: 0.6em, text(size: 9.5pt, style: "italic", fill: reminder_color, description))
      } else if intro != none { text(size: 9pt, style: "italic", fill: reminder_color, intro) }),
  )
  v(1.5mm)

  // The class panel, one gray block, centered: the class's facts on one line (Difficulty first,
  // then Vitality and Armor, each small-capitals label before its value), then what every level
  // gives, the same for every class, one row for level 1 and one for the others.
  let head(body) = text(size: 6pt, tracking: 1.2pt, fill: reminder_color, upper(body))
  let progression = table(
    columns: (auto, 30mm, 30mm, 30mm), align: (left + horizon,) + (center + horizon,) * 3,
    stroke: none, inset: (x: 2mm, y: 1mm),
    [], head[HP], head[Stat points], head[Skill points],
    step[Level 1], [10 + Vitality], [5], [10],
    step[Levels 2–20], [+Vitality], [+1], [+2],
  )
  // The rule between the two parts is as wide as the wider one, so the block stays compact.
  context {
    let w = calc.max(measure(facts_line).width, measure(progression).width)
    align(center, block(fill: luma(244), radius: 2mm, inset: (x: 6mm, y: 2.4mm), stack(
      align(center, facts_line),
      v(2mm), line(length: w, stroke: 0.5pt + luma(210)), v(1mm),
      align(center, progression))))
  }
  if resource != none {
    v(3mm)
    block(width: 100%, inset: (x: 3mm, y: 2.2mm), stroke: hair + ink, radius: 1.5mm, resource)
  }
  v(if new_layout { 2.5mm } else { 6mm })

  // Level table: Lvl, Tier (only for spellcasting classes), then the RANK and the magic items you
  // carry, the same for every class (game/rules/adventure.typ, Leveling up), then the features.
  // In the Tier, Rank and Max magic items columns, a value is in bold at the level it goes up, gray after.
  let rank_at(l) = 2 + calc.div-euclid(l, 4)
  let items_at(l) = 2 + calc.div-euclid(l, 5)
  let column_cell(value, previous) = if value == none { minor[—] }
    else if value != previous { text(weight: "bold", str(value)) } else { minor(str(value)) }
  let casts = levels.any(((tier, _)) => tier != none)
  let headers = ("Lvl",) + if casts { ("Tier",) } else { () } + ("Rank", table_label[Max\ magic\ items], "You gain")
  game_table(
    columns: (9mm,) + if casts { (11mm,) } else { () } + (13mm, 15mm, 1fr),
    align: (center + horizon,) * (headers.len() - 1) + (left + horizon,),
    inset: (x: 2mm, y: if new_layout { 1.7mm } else { 2.3mm }),
    header: headers,
    ..levels.enumerate().map(((i, (tier, features))) => {
      let l = i + 1
      let previous_tier = if i == 0 { none } else { levels.at(i - 1).at(0) }
      (
        text(weight: "bold", str(l)),
        ..if casts { (column_cell(tier, previous_tier),) },
        column_cell(rank_at(l), if l == 1 { none } else { rank_at(l - 1) }),
        column_cell(items_at(l), if l == 1 { none } else { items_at(l - 1) }),
        if features == [] { minor[—] } else { features },
      )
    }).flatten(),
  )

  // Boxes under the table, two by two.
  if boxes.len() > 0 {
    v(2mm)
    grid(columns: (1fr,) * boxes.len(), column-gutter: 6mm,
      ..boxes.map(((title, content)) => block(breakable: false, { section_title(title); content })))
  }
}
