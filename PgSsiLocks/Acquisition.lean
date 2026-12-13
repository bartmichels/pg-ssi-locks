module

public import PgSsiLocks.Locks

namespace PgSsiLocks

public inductive Acquisition where
  | heavyweight (tag : LockTag) (mode : LockMode)
  | rowMark (tag : LockTag) (mode : RowLockMode)
  | predicate (tag : LockTag)
  | write (tag : LockTag)
  deriving DecidableEq, Repr, Inhabited

namespace Acquisition

@[expose] public def tag : Acquisition → LockTag
  | .heavyweight tag _ => tag
  | .rowMark tag _ => tag
  | .predicate tag => tag
  | .write tag => tag

end Acquisition

public abbrev Transaction := List Acquisition

namespace Transaction

@[expose] public def serializableSelect (relation examined : LockTag) : Transaction :=
  [.heavyweight relation .AccessShareLock, .predicate examined]

@[expose] public def selectWithoutReadSet (relation : LockTag) : Transaction :=
  [.heavyweight relation .AccessShareLock]

@[expose] public def insertRow (relation newTuple : LockTag) : Transaction :=
  [.heavyweight relation .RowExclusiveLock, .write newTuple]

@[expose] public def insertRowWithGeneratedKey (relation : LockTag) : Transaction :=
  [.heavyweight relation .RowExclusiveLock, .write relation]

@[expose] public def updateRow (relation existingTuple : LockTag) : Transaction :=
  [.heavyweight relation .RowExclusiveLock, .predicate existingTuple, .write existingTuple]

@[expose] public def deleteRow (relation existingTuple : LockTag) : Transaction :=
  [.heavyweight relation .RowExclusiveLock, .predicate existingTuple, .write existingTuple]

@[expose] public def selectForUpdate (relation existingTuple : LockTag) : Transaction :=
  [.heavyweight relation .RowShareLock, .predicate existingTuple,
   .rowMark existingTuple .ForUpdate]

@[expose] public def createIndex (relation : LockTag) : Transaction :=
  [.heavyweight relation .ShareLock]

@[expose] public def vacuum (relation : LockTag) : Transaction :=
  [.heavyweight relation .ShareUpdateExclusiveLock]

@[expose] public def dropTable (relation : LockTag) : Transaction :=
  [.heavyweight relation .AccessExclusiveLock]

end Transaction

end PgSsiLocks
