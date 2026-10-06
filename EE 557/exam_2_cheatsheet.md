## Register Renaming

| Design | Renamed to | Values live in | Book's term |
|---|---|---|---|
| Basic Tomasulo | issue-queue entry # | issue queues, then register file | "a form of dynamic register renaming" (slide 97) |
| Speculative Tomasulo | **ROB entry #** | ROB until retire, then register file | renaming via the ROB / implicit (slide 143) |
| Physical register file | **physical register #** | physical registers, always | **explicit register renaming** (§3.4.6) |
