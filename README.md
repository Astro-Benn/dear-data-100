# Machine Rhythms

Dear Data 100, Part 2. IN1007 Creative Coding, City St George's, University of London.

![Machine Rhythms in the rings view](DearDataLaptopRhythms.png)

## Run it

Open `DearDataLaptopRhythms/DearDataLaptopRhythms.pde` in Processing 4 and press Run. Keep both Processing tabs and the `data` folder together.

- Hover over a mark to see its number, date, time, type and gap.
- Press **G** to switch between the rings and the numbered grid.
- Press **S** to save the current view as `DearDataLaptopRhythms.png`.

## What it shows

The CSV contains 123 laptop events from 5 to 9 December 2026. There are 19, 36, 29, 32 and 7 rows for the five days in order. It only includes events from 07:00 to 23:59 and does not include the laptop's hostname.

Each row becomes a `LaptopEvent`. The date sets the ring, the time sets the angle and the event type sets the shape and colour. The earliest day is the inner ring. Midnight is at the top and time goes clockwise. A short tail means the gap from the previous included event was over 15 minutes. That gap can cross overnight.

| Group | Mark | Count |
| --- | --- | ---: |
| Wake / Open | Teal triangle | 25 |
| Sleep / Close | Indigo circle | 18 |
| AC / Battery | Amber square | 47 |
| Energy Mode | Plum ring | 33 |

## Design

The rings combine five days on the same clock face so it's easy to compare what happened at the same time on different days. Small offsets help separate marks that fall close together. The grid puts the same events in order and gives each one its own space, which makes them easier to count.

The design was inspired by Giorgia Lupi and Stefanie Posavec's [Dear Data postcards](http://www.dear-data.com/) and the SCAMPER material from IN1007 Creative Coding.
