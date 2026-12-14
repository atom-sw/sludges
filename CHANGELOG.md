# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

Racket package versions are not semantic versions: `valid-version?` accepts
`X.Y` or `X.Y.Z[.W]`, and rejects anything ending in `.0` past the
two-component form.  So this project numbers releases `1.0`, `1.1`, `1.0.1`,
and never `1.0.0` or `2.0.0`.

## [Unreleased]

## [1.7] - 2026-12-14

### Added

- `check-nonterminating`, a test that an expression does not finish within
  a bound of function calls, 100000 by default, as in
  `(check-nonterminating (fact -1))`.  A `check-expect` on such an
  expression would hang the program.  Available from ISL up.

### Fixed

- The stepper stopped with "recon-source: no matching clause for syntax"
  at a `define-struct` with field types.  It now steps over every
  `define-struct` as over a native one, and displays it as written:
  previously, a `define-struct` without types was shown as, for example,
  `(intermediate-define-struct p (a))`.

## [1.6] - 2026-12-11

### Added

- `check-type` and `check-not-type`, tests that a value does or does not
  satisfy a signature, as in `(check-type 5 Natural+)` and
  `(check-not-type 0 Natural+)`.  Together they test that a type accepts
  the right values and rejects the wrong ones.  `check-expect` on a
  function declared with the signature is no substitute: in DrRacket a
  violation is only reported, so such a test still passes.

## [1.5] - 2026-12-01

### Changed

- Interval forms such as `(integer-from-to 1 10)` now work wherever a
  signature does: in `:` declarations and typed struct fields, and nested
  in other signatures such as `(ListOf (integer-from-to 1 3))`, also within
  `define-type`.  Before, they worked only directly inside `define-type`,
  and anywhere else failed with "invalid signature".  A violation of an
  interval written directly reads "expected a value in
  (integer-from-to 1 10), but got 11".

### Fixed

- In ASL, the setters of a typed struct check the new value.  Before, a
  wrong-typed value was stored unchecked, and the violation surfaced only
  when a selector later read it, so `check-error` around the setter call
  failed.

## [1.4] - 2026-11-12

### Added

- `ignore-types` evaluates an expression without signature checks, and
  `ignore-all-types` turns them off for the rest of the program, in every
  file.  A check can cost far more than the computation it guards: a
  recursive type such as `(one-of (enum 1) (Add1 Natural+))` takes time and
  memory proportional to the number it checks, so a function declared on it
  runs out of memory on a 9-digit argument.

## [1.3]

### Added

- `provide`, re-exported from `racket/base`, so that a student program
  using sludges can be split over several files.  Requiring `racket/base`
  for it instead does not work: it clashes with sludges' `define-struct`.

## [1.2.1]

### Fixed

- Documentation of `define-struct`: explain how the struct name becomes
  the signature name, and that a camel-case name such as `personWithAge`
  produces the signature `Personwithage`, not `PersonWithAge`.
- Documentation of untyped `define-struct`: make the example's struct
  name, constructor, and selectors agree.

## [1.2]

### Changed

- `check-error` counts a signature violation in its tested expression as
  the expected error: the test passes, and the violation is not reported.
  Before, the violation was reported separately, and the test passed only
  if the function happened to crash on the bad value afterwards.

### Fixed

- Documentation: fix typos and clarify last section of `IMPL.md`
  notes.
- Documentation of `define-type-constructor`: state that the recognizer
  must be a total function, and that each selector goes from the new
  type to its component type.

## [1.1.2]

### Fixed

- Documentation: fix two typos, and inconsistencies in the examples of
  `define-type`.

## [1.1.1]

### Fixed

- The package build service reported a failing test for
  `sludges/examples/readme-examples.rkt`.  That file demonstrates the README's
  signature violations, and a violation lets execution continue, so it goes on
  to raise: it is a demonstration that `raco test` can only score as a failure.
  It is no longer run as a test, and is still compiled.

## [1.1]

### Added

- `define-type-constructor`, which introduces a new type constructor from a
  recognizer and one selector per parameter, the way `ConsOf` and `PosnOf`
  head a type form.
- `Cons`, another name for the student languages' `ConsOf`, capitalizing
  `cons` the way `Add1` capitalizes `add1`. The two spellings are
  interchangeable, including within one definition.
- `Add1`, a positive exact integer whose predecessor satisfies its argument,
  so that the natural numbers can be described by the recursion that defines
  them: `(define-type Natural (one-of (enum 0) (Add1 Natural)))`. It is `add1`
  with its domain restricted to the nonnegative exact integers, and so is
  deliberately narrower than `add1`, which also accepts negative and
  non-integer numbers: a faithful lift would make that recursion run forever
  on `-1` instead of rejecting it.

### Changed

- `define-type` now reports a head that is not a type constructor when the
  definition is evaluated, naming the type, the source location and the form
  to use instead. Writing `(cons Any L)` or `(add1 N)` in a type used to be
  accepted silently and then fail inside DeinProgramm on first use.

## [1.0]

First public release.

### Added

- `define-type`, which binds a signature form to a name, including parametric
  and mutually recursive definitions.
- `define-struct/typed`, and a `define-struct` that also accepts field
  signatures, shadowing the student languages' own.
- `define-header` and `define-template`, for the intermediate steps of the
  design recipe.
- `one-of`, an alias of `mixed` that mirrors how HtDP describes itemizations in
  prose.
- Interval types: `integer-from-to`, `integer-from`, `integer-to`,
  `number-from-to`, `number-from<-to`, `number-from-<to`, `number-from<-<to`,
  `number-from`, `number-from<`, `number-to`, `number-<to`.
- Predefined types beyond those the student languages already offer: `Posn`,
  `PosnOf`, `List`, `Maybe`, `Image`, `KeyEvent`, `MouseEvent`, `Vector`,
  `VectorOf`, `Void`.
- Support for `predicate` types in BSL and BSL+, when defined through
  `define-type`.
- Signature violations reported as "expected a T, but got V".
- A standalone teachpack, `sludges/dist/sludges.rkt`, that can be added in
  DrRacket without installing the package.

[Unreleased]: https://github.com/atom-sw/sludges/compare/v1.7...HEAD
[1.7]: https://github.com/atom-sw/sludges/compare/v1.6...v1.7
[1.6]: https://github.com/atom-sw/sludges/compare/v1.5...v1.6
[1.5]: https://github.com/atom-sw/sludges/compare/v1.4...v1.5
[1.4]: https://github.com/atom-sw/sludges/compare/v1.3...v1.4
[1.3]: https://github.com/atom-sw/sludges/releases/tag/v1.3
[1.2.1]: https://github.com/atom-sw/sludges/releases/tag/v1.2.1
[1.2]: https://github.com/atom-sw/sludges/releases/tag/v1.2
[1.1.2]: https://github.com/atom-sw/sludges/releases/tag/v1.1.2
[1.1.1]: https://github.com/atom-sw/sludges/releases/tag/v1.1.1
[1.1]: https://github.com/atom-sw/sludges/releases/tag/v1.1
[1.0]: https://github.com/atom-sw/sludges/releases/tag/v1.0
