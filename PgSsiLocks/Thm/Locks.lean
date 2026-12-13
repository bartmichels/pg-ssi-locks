module

public import PgSsiLocks.Locks

namespace PgSsiLocks

namespace LockMode

public theorem numberIsInjective (left right : LockMode) :
    (number left == number right) = (left == right) := by
  cases left <;> cases right <;> rfl

public theorem numberFollowsDeclarationOrder (mode : LockMode) :
    number mode = mode.ctorIdx + 1 := by
  cases mode <;> rfl

public theorem numbersAreTheLockHeaderNumbers :
    all.map number = [1, 2, 3, 4, 5, 6, 7, 8] := by rfl

public theorem allContainsEveryMode (mode : LockMode) : mode ∈ all := by
  cases mode <;> decide

end LockMode

namespace RowLockMode

public theorem numberIsInjective (left right : RowLockMode) :
    (number left == number right) = (left == right) := by
  cases left <;> cases right <;> rfl

public theorem numberFollowsDeclarationOrder (mode : RowLockMode) :
    number mode = mode.ctorIdx := by
  cases mode <;> rfl

public theorem numbersAreTheHeapHeaderNumbers : all.map number = [0, 1, 2, 3] := by rfl

public theorem allContainsEveryMode (mode : RowLockMode) : mode ∈ all := by
  cases mode <;> decide

end RowLockMode

namespace LockTag

public theorem pathsOverlapIsSymmetric :
    ∀ left right : List TagComponent, pathsOverlap left right = pathsOverlap right left := by
  intro left
  induction left with
  | nil => intro right; cases right <;> rfl
  | cons leftHead leftRest inductiveHypothesis =>
      intro right
      cases right with
      | nil => rfl
      | cons rightHead rightRest =>
          have headsCommute : (leftHead == rightHead) = (rightHead == leftHead) := by
            by_cases headsEqual : leftHead = rightHead
            · subst headsEqual; rfl
            · rw [beq_eq_false_iff_ne.mpr headsEqual,
                  beq_eq_false_iff_ne.mpr (Ne.symm headsEqual)]
          simp [pathsOverlap, headsCommute, inductiveHypothesis rightRest]

public theorem pathsOverlapIsReflexive :
    ∀ path : List TagComponent, pathsOverlap path path = true := by
  intro path
  induction path with
  | nil => rfl
  | cons head rest inductiveHypothesis => simp [pathsOverlap, inductiveHypothesis]

public theorem overlapsIsSymmetric (left right : LockTag) :
    overlaps left right = overlaps right left := by
  simp [overlaps, pathsOverlapIsSymmetric]

public theorem overlapsIsReflexive (tag : LockTag) : overlaps tag tag = true := by
  simp [overlaps, pathsOverlapIsReflexive]

public theorem relationContainsItsPages (database relationName : String) (blockNumber : Nat) :
    overlaps (.relation database relationName) (.page database relationName blockNumber) = true := by
  simp [overlaps, path, pathsOverlap]

public theorem relationContainsItsTuples (database relationName : String)
    (blockNumber offsetNumber : Nat) :
    overlaps (.relation database relationName)
      (.tuple database relationName blockNumber offsetNumber) = true := by
  simp [overlaps, path, pathsOverlap]

public theorem pageContainsItsTuples (database relationName : String)
    (blockNumber offsetNumber : Nat) :
    overlaps (.page database relationName blockNumber)
      (.tuple database relationName blockNumber offsetNumber) = true := by
  simp [overlaps, path, pathsOverlap]

public theorem differentRelationsNeverOverlap (database leftRelation rightRelation : String)
    (differing : leftRelation ≠ rightRelation) :
    overlaps (.relation database leftRelation) (.relation database rightRelation) = false := by
  simp [overlaps, path, pathsOverlap, differing]

end LockTag

end PgSsiLocks
