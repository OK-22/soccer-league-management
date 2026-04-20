# Soccer League Management System

A comprehensive SAP R/3 league management application built with ABAP. Manages player registration, team operations, match scheduling, and statistical reporting using Object-Oriented ABAP principles.

## Features

- Player registration and profile management
- Team creation and squad management
- Match scheduling and result recording
- Automated standings table calculation
- Statistical reports (top scorers, team form, league table)
- Interactive GUI using Dynpro/Module Pool Programming
- Custom function modules for reusable business logic

## Tech Stack

- **ABAP** (Object-Oriented)
- **SAP R/3 / SAP ECC**
- **ABAP Workbench** — development environment
- **Dynpro / Module Pool** — interactive GUI screens
- **SAP Database** — persistent data storage via standard SELECT/INSERT/UPDATE

## Project Structure

```
soccer-league-management/
├── src/
│   ├── ZCL_LEAGUE_MANAGER.abap       # Main class — league operations
│   ├── ZCL_PLAYER.abap               # Player entity class
│   ├── ZCL_TEAM.abap                 # Team entity class
│   ├── ZFM_REGISTER_PLAYER.abap      # Function module: player registration
│   ├── ZFM_RECORD_RESULT.abap        # Function module: match result entry
│   └── ZDYNPRO_LEAGUE_MAIN.abap      # Module Pool main screen
├── docs/
│   ├── data_model.md                 # Database table design
│   └── screen_flows.md               # Dynpro screen flow diagrams
├── README.md
└── transport_request_notes.md
```

## How to Deploy in SAP

1. Open **ABAP Workbench** (SE80) in your SAP system
2. Create a new package `ZSOCCER_LEAGUE`
3. Import each `.abap` file via the code editor
4. Activate all objects in the package
5. Run the main program via transaction `SA38` or the created transaction code

## Data Model Overview

| Table | Key Fields | Description |
|-------|-----------|-------------|
| `ZPLAYER` | PLAYER_ID | Player master data |
| `ZTEAM` | TEAM_ID | Team master data |
| `ZMATCH` | MATCH_ID | Match schedule and results |
| `ZSTANDINGS` | TEAM_ID, SEASON | League standings |

## Author

**Oluwakayode Rawa** — [LinkedIn](https://www.linkedin.com/in/oluwakayode-rawa) | [GitHub](https://github.com/YOUR_USERNAME)
