module

public import PgSsiLocks.Acquisition

namespace PgSsiLocks

namespace LockMode

@[expose] public def lockConflicts : LockMode → List LockMode
  | .AccessShareLock => [.AccessExclusiveLock]
  | .RowShareLock => [.ExclusiveLock, .AccessExclusiveLock]
  | .RowExclusiveLock =>
      [.ShareLock, .ShareRowExclusiveLock, .ExclusiveLock, .AccessExclusiveLock]
  | .ShareUpdateExclusiveLock =>
      [.ShareUpdateExclusiveLock, .ShareLock, .ShareRowExclusiveLock, .ExclusiveLock,
       .AccessExclusiveLock]
  | .ShareLock =>
      [.RowExclusiveLock, .ShareUpdateExclusiveLock, .ShareRowExclusiveLock, .ExclusiveLock,
       .AccessExclusiveLock]
  | .ShareRowExclusiveLock =>
      [.RowExclusiveLock, .ShareUpdateExclusiveLock, .ShareLock, .ShareRowExclusiveLock,
       .ExclusiveLock, .AccessExclusiveLock]
  | .ExclusiveLock =>
      [.RowShareLock, .RowExclusiveLock, .ShareUpdateExclusiveLock, .ShareLock,
       .ShareRowExclusiveLock, .ExclusiveLock, .AccessExclusiveLock]
  | .AccessExclusiveLock => all

@[expose] public def conflictsWith (requested held : LockMode) : Bool :=
  (lockConflicts requested).contains held

end LockMode

namespace RowLockMode

@[expose] public def lockConflicts : RowLockMode → List RowLockMode
  | .ForKeyShare => [.ForUpdate]
  | .ForShare => [.ForNoKeyUpdate, .ForUpdate]
  | .ForNoKeyUpdate => [.ForShare, .ForNoKeyUpdate, .ForUpdate]
  | .ForUpdate => all

@[expose] public def conflictsWith (requested held : RowLockMode) : Bool :=
  (lockConflicts requested).contains held

end RowLockMode

namespace Acquisition

@[expose] public def readWriteDependency : Acquisition → Acquisition → Bool
  | .predicate readTag, .write writtenTag => readTag.overlaps writtenTag
  | .write writtenTag, .predicate readTag => writtenTag.overlaps readTag
  | _, _ => false

@[expose] public def blockingConflict : Acquisition → Acquisition → Bool
  | .heavyweight leftTag leftMode, .heavyweight rightTag rightMode =>
      LockMode.conflictsWith leftMode rightMode && leftTag.overlaps rightTag
  | .rowMark leftTag leftMode, .rowMark rightTag rightMode =>
      RowLockMode.conflictsWith leftMode rightMode && leftTag.overlaps rightTag
  | _, _ => false

@[expose] public def conflictsWith (left right : Acquisition) : Bool :=
  blockingConflict left right || readWriteDependency left right

end Acquisition

namespace Transaction

@[expose] public def conflictsWith (left right : Transaction) : Bool :=
  left.any fun leftAcquisition =>
    right.any fun rightAcquisition => Acquisition.conflictsWith leftAcquisition rightAcquisition

@[expose] public def invalidates (writer reader : Transaction) : Bool :=
  writer.any fun writeAcquisition =>
    reader.any fun readAcquisition =>
      Acquisition.readWriteDependency writeAcquisition readAcquisition

end Transaction

end PgSsiLocks
