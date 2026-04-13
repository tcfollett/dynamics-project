#let homework(
  course: "COURSE 000",
  semester: "Spring 20XX",
  number: "X",
  author: "Tobias Follett",
  date: datetime.today(),
  doc,
) = {
  set text(font: "New Computer Modern")

  set document(
    title: course + " " + semester + " - Report " + number,
    author: author,
    date: date,
  )

  set page(
    numbering: "1",
    header: context {
      if counter(page).get().first() > 1 [
        #set text(style: "italic")
        #course -- Drive Cycle Report #number
        #h(1fr)
        #author
        #block(line(length: 100%, stroke: 0.5pt), above: 0.6em)
      ]
    },
  )

  show raw.where(block: true): it => {
    align(center,
      block(
        width: 80%,
        radius: 4pt,
        fill: luma(235),
        inset: (x: 10pt, y: 8pt),
        align(left)[
          #show raw.line: l => context {
            box(
              width: measure([#it.lines.last().count]).width,
              align(right,
                text(fill: luma(150), size: 9pt)[#l.number]
              )
            )
            h(8pt)
            text(size: 9pt, l.body)
          }
          #it
        ]
      )
    )
  }

  align(center, {
    text(size: 16pt, weight: "bold")[#course #semester \ Drive Cycle Report #number]
    linebreak()
    text(size: 12pt)[#author]
    linebreak()
    emph[#date.display("[month repr:long] [day], [year]")]
    v(0.5em)
    line(length: 100%)
  })

  v(0.5em)
  doc
}

#show: homework.with(
  course: "ENGR 120",
  semester: "Spring 2026",
  number: "",
  date: datetime(year: 2026, month: 3, day: 24),
)

= Introduction 
The EPA defines city and highway drive cycles that auto manufacturers use to measure fleet fuel economy under CAFE regulations. This project computes the work and power a vehicle requires to complete each cycle, identifies the dominant resistive forces, estimates the maximum possible fuel economy, and quantifies the braking energy for recovery in a hybrid drivetrain.

Three forces resist vehicle motion. Aerodynamic drag depends on the square of the vehicle speed, air density, frontal area, and a drag coefficient. Rolling resistance depends on vehicle weight and a rolling resistance coefficient. Inertial resistance depends on vehicle mass and acceleration. The net force of the vehicle is the sum of all three forces. When positive, the engine supplies motive force, when negative the brakes absorb energy.

The MATLAB script converts the velocity profile from miles per hour to meters per second and computes acceleration by a forward finite difference at each one second time step. Cumulative distance accumulates using the trapezoidal rule. Forces are computed at each time step from the instantaneous velocity and acceleration. Work for each force integrates over distance, giving cumulative work in kilojoules. Motive power is the product of motive force and velocity, converted to kilowatts. Fuel economy follows from total motive work and distance, assuming a gasoline energy content of 125,000 kilojoules per gallon.

= Velocity, Acceleration, Distance, and Power

Figures 1-4 show the kinematic and power profiles for the city and highway cycles.

#figure(
  image("plot1.png", width: 80%),
  caption: [City cycle velocity profile, instantaneous acceleration, and cumulative distance traveled. Frequent stops and low average speed characterize this cycle, producing repeated acceleration events and short cruise intervals.],
) <plot1>

#figure(
  image("powercity.png", width: 80%),
  caption: [City cycle motive power as a function of time. Brief high-power spikes correspond to acceleration from rest; power drops to zero during deceleration events.],
) <plot2>

#figure(
  image("plot3.png", width: 80%),
  caption: [Highway cycle velocity profile, instantaneous acceleration, and cumulative distance traveled. The cycle is characterized by sustained high-speed cruising with infrequent acceleration events.],
) <plot3>

#figure(
  image("powerhighway.png", width: 80%),
  caption: [Highway cycle motive power as a function of time. Power remains elevated and relatively steady during cruise phases, reflecting the dominance of aerodynamic drag at highway speeds.],
) <plot4>


= Work Integrals
@table1 lists the cumlative work for each force component at the end of each cycle, normalized by distance (kJ/km) and as a percentage of total motive work.

#figure(
  caption: [Work integrals per unit distance and as a fraction of motive work.],
  table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr),
    fill: (col, row) => if row == 0 { rgb("#2c7fb8") } else { white },

    table.header(
      text(fill: white, weight: "bold")[Work Component],
      text(fill: white, weight: "bold")[City (kJ/km)],
      text(fill: white, weight: "bold")[City (%)],
      text(fill: white, weight: "bold")[Highway (kJ/km)],
      text(fill: white, weight: "bold")[Highway (%)],
    ),

    [Motive ($W_m$)],  [473.8], [100], [437.6], [100],
    [Inertia ($W_i$)], [216.6], [45.7],  [43.9], [10.0],
    [Aero drag ($W_d$)],       [100.3], [21.2],  [236.7], [54.1],
    [Rolling resist. ($W_r$)], [156.9], [33.1],  [157.0], [35.9],
    [Braking ($W_b$)], [182.7], [38.6],  [40.7], [9.3],
  ) 
) <table1>

= Summary
The city cycle yields a maximum fuel economy of 164 mpg and the highway cycle yields 178 mpg. These values assume 100% drivetrain efficiency; real vehicles achieve roughly one-third of these values due to engine thermal losses. The highway cycle produces a higher figure because the vehicle spends less energy on repeated acceleration from rest.

The work distributions differ substantially between cycles. On the city cycle, inertia accounts for 46% of motive work, aerodynamic drag 21%, and rolling resistance 33%; inertia dominates because the vehicle accelerates frequently from rest at low average speed. On the highway cycle the distribution shifts: drag rises to 54% due to its quadratic dependence on speed, while inertia falls to 10% and rolling resistance remains at 36%.

The city cycle peak motive power is 36 kW with an average of 4 kW. The highway cycle reaches a peak of 29 kW with an average of 9 kW. The highway cycle demands higher sustained power because aerodynamic drag at speed is large; the city cycle has brief high-power spikes during acceleration but a lower average.

Braking energy equals 39% of motive work on the city cycle and 9% on the highway cycle. A hybrid drivetrain that recovers 70% of braking energy would reduce city cycle fuel consumption by roughly 27%, raising effective fuel economy to approximately 225 mpg. The city cycle offers the larger relative gain because stop-and-go driving dissipates more energy in braking.

