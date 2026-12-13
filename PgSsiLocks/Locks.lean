module

namespace PgSsiLocks

public inductive LockMode where
  | AccessShareLock
  | RowShareLock
  | RowExclusiveLock
  | ShareUpdateExclusiveLock
  | ShareLock
  | ShareRowExclusiveLock
  | ExclusiveLock
  | AccessExclusiveLock
  deriving DecidableEq, Repr, Inhabited

namespace LockMode

@[expose] public def number : LockMode → Nat
  | .AccessShareLock => 1
  | .RowShareLock => 2
  | .RowExclusiveLock => 3
  | .ShareUpdateExclusiveLock => 4
  | .ShareLock => 5
  | .ShareRowExclusiveLock => 6
  | .ExclusiveLock => 7
  | .AccessExclusiveLock => 8

@[expose] public def all : List LockMode :=
  [.AccessShareLock, .RowShareLock, .RowExclusiveLock, .ShareUpdateExclusiveLock,
   .ShareLock, .ShareRowExclusiveLock, .ExclusiveLock, .AccessExclusiveLock]

end LockMode

public inductive RowLockMode where
  | ForKeyShare
  | ForShare
  | ForNoKeyUpdate
  | ForUpdate
  deriving DecidableEq, Repr, Inhabited

namespace RowLockMode

@[expose] public def number : RowLockMode → Nat
  | .ForKeyShare => 0
  | .ForShare => 1
  | .ForNoKeyUpdate => 2
  | .ForUpdate => 3

@[expose] public def all : List RowLockMode :=
  [.ForKeyShare, .ForShare, .ForNoKeyUpdate, .ForUpdate]

end RowLockMode

public inductive TagComponent where
  | name (text : String)
  | number (value : Nat)
  deriving DecidableEq, Repr, Inhabited

public inductive LockTag where
  | relation (database relationName : String)
  | page (database relationName : String) (blockNumber : Nat)
  | tuple (database relationName : String) (blockNumber offsetNumber : Nat)
  deriving DecidableEq, Repr, Inhabited

namespace LockTag

@[expose] public def path : LockTag → List TagComponent
  | .relation database relationName => [.name database, .name relationName]
  | .page database relationName blockNumber =>
      [.name database, .name relationName, .number blockNumber]
  | .tuple database relationName blockNumber offsetNumber =>
      [.name database, .name relationName, .number blockNumber, .number offsetNumber]

@[expose] public def pathsOverlap : List TagComponent → List TagComponent → Bool
  | [], _ => true
  | _ :: _, [] => true
  | leftHead :: leftRest, rightHead :: rightRest =>
      leftHead == rightHead && pathsOverlap leftRest rightRest

@[expose] public def overlaps (left right : LockTag) : Bool :=
  pathsOverlap left.path right.path

end LockTag

end PgSsiLocks
