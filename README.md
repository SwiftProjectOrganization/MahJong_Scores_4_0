# MahJong Scores 4.0

## Purpose

MahJong Scores 4.0 is an iOS application to keep scores of one or more MahJong tournaments.
This project uses CloudKit to sync owner's devices. Version 4 includes support for American rule sets and JSON backup and restore on macOS.

A traditional MahJong tournament consists of all four players being the wind players for all 4 winds. Thus in total at least 16 games, but usually more. An American tournament plays `4 × number of rounds` games.

Completion of a tournament can take days, weeks or even much longer. That's why I developed this little app.

## New Features (Version 4.0)

### JSON Backup and Restore

On macOS the app can back up all tournaments as JSON to a folder you choose, and restore them from a backup file. Tournaments are converted with Data Transfer Objects (DTOs) in `Model/DTO/TournamentDTO.swift`.

## Usage

### Creating and Managing Tournaments

Create a tournament by tapping the "+" and choosing a rule set. Select the newly created tournament. In a Traditional tournament all players start with 2000 points; in an American tournament they start with 0. Press "Game completed" and, if necessary, rotate the players and enter the computed scores.

### Backup and Restore (macOS)

1. Choose **Back Up Now** in the Backup menu in the toolbar
2. The first time, pick the backup folder (for example `~/Documents/Mahjong_Scores`); the app remembers it
3. Each backup writes all tournaments to a new `Tournaments-yyyy-MM-dd_HHmmss.json` file in that folder

**Restore from Backup…** reads a backup file, updating the matching local tournaments instead of creating duplicates and recreating any that are missing. **Change Backup Folder…** picks a different folder.

## Notes

The "computed scores" are the game results for each player.

## To do

1. Is it useful to keep an overall average player score across tournaments?
2. Develop an easy way to enter the stones for all 4 players at the end of the game and compute the score.
3. Strategy tutorial?
4. Support both traditional and American tournaments in the above.
5. Enter American scoring cards?
