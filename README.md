## Another Beltmatic Solver (on Minizinc)

It is file for [Minizinc solver](https://www.minizinc.org/) to help solve some tasks from videogame Beltmatic.

## How to use

1. Install Minizinc solver.
2. edit [](beltmatic_solver.mzn), block INPUT.
  ```
  % --------------------------
  % INPUT DATA
  % --------------------------

  int: RESULT = 396;  % what to get
  int: MAX = 9;  % maximum avaiable number (1..MAX)
  int: OPERANDS_AVAIALABLE = -3;  % -3 sub mul add, -2 mul add, -1 add
  int: MAX_N = 15;  % max number of operands/operators in expression

  ```
3. Set constraints in the end if needed (`solve`).
4. run `minizinc beltmatic_solver.mzn`.

## TODO

- [ ] other input formats
- [ ] reuse of values
- [ ] custom set of values (now it is range)
- [ ] parallelism runner