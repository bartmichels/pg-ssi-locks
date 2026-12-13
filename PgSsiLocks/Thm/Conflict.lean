module

public import PgSsiLocks.Conflict
public import PgSsiLocks.Thm.Locks

namespace PgSsiLocks

namespace LockMode

public theorem conflictsWithIsSymmetric (requested held : LockMode) :
    conflictsWith requested held = conflictsWith held requested := by
  cases requested <;> cases held <;> rfl

public theorem accessExclusiveConflictsWithEveryMode (mode : LockMode) :
    conflictsWith .AccessExclusiveLock mode = true := by
  cases mode <;> rfl

public theorem accessShareConflictsOnlyWithAccessExclusive (mode : LockMode) :
    conflictsWith .AccessShareLock mode = (mode == .AccessExclusiveLock) := by
  cases mode <;> rfl

public theorem shareDoesNotConflictWithItself :
    conflictsWith .ShareLock .ShareLock = false := by rfl

public theorem rowExclusiveDoesNotConflictWithItself :
    conflictsWith .RowExclusiveLock .RowExclusiveLock = false := by rfl

public theorem shareUpdateExclusiveConflictsWithItself :
    conflictsWith .ShareUpdateExclusiveLock .ShareUpdateExclusiveLock = true := by rfl

public theorem shareRowExclusiveConflictsWithItself :
    conflictsWith .ShareRowExclusiveLock .ShareRowExclusiveLock = true := by rfl

end LockMode

namespace RowLockMode

public theorem conflictsWithIsSymmetric (requested held : RowLockMode) :
    conflictsWith requested held = conflictsWith held requested := by
  cases requested <;> cases held <;> rfl

public theorem forUpdateConflictsWithEveryMode (mode : RowLockMode) :
    conflictsWith .ForUpdate mode = true := by
  cases mode <;> rfl

public theorem forKeyShareConflictsOnlyWithForUpdate (mode : RowLockMode) :
    conflictsWith .ForKeyShare mode = (mode == .ForUpdate) := by
  cases mode <;> rfl

public theorem forShareDoesNotConflictWithItself :
    conflictsWith .ForShare .ForShare = false := by rfl

public theorem forNoKeyUpdateConflictsWithItself :
    conflictsWith .ForNoKeyUpdate .ForNoKeyUpdate = true := by rfl

end RowLockMode

namespace Acquisition

public theorem readWriteDependencyIsSymmetric (left right : Acquisition) :
    readWriteDependency left right = readWriteDependency right left := by
  cases left <;> cases right <;>
    simp [readWriteDependency, LockTag.overlapsIsSymmetric]

public theorem blockingConflictIsSymmetric (left right : Acquisition) :
    blockingConflict left right = blockingConflict right left := by
  cases left <;> cases right <;>
    simp [blockingConflict, LockMode.conflictsWithIsSymmetric,
      RowLockMode.conflictsWithIsSymmetric, LockTag.overlapsIsSymmetric]

public theorem conflictsWithIsSymmetric (left right : Acquisition) :
    conflictsWith left right = conflictsWith right left := by
  simp [conflictsWith, blockingConflictIsSymmetric left right,
    readWriteDependencyIsSymmetric left right]

public theorem predicateLocksNeverConflict (readTag otherReadTag : LockTag) :
    conflictsWith (.predicate readTag) (.predicate otherReadTag) = false := by rfl

public theorem writesNeverConflictWithEachOther (leftTag rightTag : LockTag) :
    conflictsWith (.write leftTag) (.write rightTag) = false := by rfl

end Acquisition

namespace Transaction

public theorem conflictsWithIsSymmetric (left right : Transaction) :
    conflictsWith left right = conflictsWith right left := by
  rw [Bool.eq_iff_iff]
  simp only [conflictsWith, List.any_eq_true]
  constructor
  · rintro ⟨leftAcquisition, leftMember, rightAcquisition, rightMember, conflicting⟩
    exact ⟨rightAcquisition, rightMember, leftAcquisition, leftMember,
      (Acquisition.conflictsWithIsSymmetric leftAcquisition rightAcquisition) ▸ conflicting⟩
  · rintro ⟨rightAcquisition, rightMember, leftAcquisition, leftMember, conflicting⟩
    exact ⟨leftAcquisition, leftMember, rightAcquisition, rightMember,
      (Acquisition.conflictsWithIsSymmetric rightAcquisition leftAcquisition) ▸ conflicting⟩

public theorem emptyTransactionConflictsWithNothing (other : Transaction) :
    conflictsWith [] other = false := by rfl

end Transaction

end PgSsiLocks
