# TODO

## Before Evaluation

- [x] GUI
  - [x] App themes
    - [x] Light
    - [x] Dark
  - [x] Make new drills
    - [x] Show drill conditions
    - [x] ~Maybe a hint about the concept or documentation~ (a lesson screen now)
    - [x] Submit and update FSRS parameters
  - [x] Save drills
  - [x] Show retainability percent
  - [x] Show due date of when to review
- [x] Generating drills
  - [x] Java
    - [x] Do While
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] Rust
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Loop (infinite)
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] SQL
- [x] Parser + Abstract Syntax Tree
  - [x] Error free for the pre-generated answer
  - [x] Still parses after non-fatal errors
- [x] Checking
  - [x] Set grade based on fatal and non-fatal parsing errors
  - [x] Check if conditions have been fulfilled
  - [x] Java
    - [x] Do While
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] Rust
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Loop (infinite)
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] SQL
- [x] FSRS
  - [x] Check retainability after a few days
  - [x] Set due dates to review

## After Evaluation

- [x] Remove flutter rust bridge async limitation due to CORS (maybe it'll help
      in mitigating the sluggishness in some browsers)

## After Defense

- [x] Add lessons in the home screen
  - [x] Java
    - [x] Do While
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] Rust
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Loop (infinite)
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] SQL
- [x] Add a box where one can see the expected output of the code (maybe to help
      visualize what happens? but it was suggested we add it)
  - How to do this in portrait?
  - [x] Java
    - [x] Do While
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] Rust
    - [x] For Loop
    - [x] Functions
    - [x] If Statements
    - [x] Loop (infinite)
    - [x] Switch Case
    - [x] Variable Declaration
    - [x] While Loop
  - [x] SQL

## For the future and beyond

- [ ] Parser bug fixing and making it more strict (parsing what we can't before
      eval)
  - [ ] Actually use the edit distance for most comparisons (unless it breaks
        things)
  - [ ] Clean up the parser state methods
    - [ ] Maybe add a configuration style so functions just goes straight
          through and not have multiple versions of the same thing
