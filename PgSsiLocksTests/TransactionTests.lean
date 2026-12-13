module

import PgSsiLocks
meta import PgSsiLocks

namespace PgSsiLocks
namespace TransactionTests

open Transaction

def cacheEntries : LockTag := .relation "feather" "cache_entries"
def otherTable : LockTag := .relation "feather" "other_table"
def pageSeven : LockTag := .page "feather" "cache_entries" 7
def pageTwelve : LockTag := .page "feather" "cache_entries" 12
def tupleOnPageSeven : LockTag := .tuple "feather" "cache_entries" 7 3
def anotherTupleOnPageSeven : LockTag := .tuple "feather" "cache_entries" 7 9
def tupleOnPageTwelve : LockTag := .tuple "feather" "cache_entries" 12 5

#guard LockTag.overlaps cacheEntries pageSeven
#guard LockTag.overlaps pageSeven tupleOnPageSeven
#guard LockTag.overlaps cacheEntries tupleOnPageSeven
#guard !LockTag.overlaps pageSeven pageTwelve
#guard !LockTag.overlaps tupleOnPageSeven anotherTupleOnPageSeven
#guard !LockTag.overlaps cacheEntries otherTable

def modePairs : List (LockMode × LockMode) :=
  LockMode.all.flatMap fun requested => LockMode.all.map fun held => (requested, held)

def rowModePairs : List (RowLockMode × RowLockMode) :=
  RowLockMode.all.flatMap fun requested => RowLockMode.all.map fun held => (requested, held)

#guard modePairs.all fun pair =>
  conflictsWith [.heavyweight tupleOnPageSeven pair.1] [.heavyweight tupleOnPageSeven pair.2]
    == LockMode.conflictsWith pair.1 pair.2

#guard rowModePairs.all fun pair =>
  conflictsWith [.rowMark tupleOnPageSeven pair.1] [.rowMark tupleOnPageSeven pair.2]
    == RowLockMode.conflictsWith pair.1 pair.2

def sequentialScanSelect : Transaction := serializableSelect cacheEntries cacheEntries
def indexScanSelect : Transaction := serializableSelect cacheEntries pageSeven
def readWithoutReadSet : Transaction := selectWithoutReadSet cacheEntries

def insertOnAnotherPage : Transaction := insertRow cacheEntries tupleOnPageTwelve
def insertOnPageSeven : Transaction := insertRow cacheEntries anotherTupleOnPageSeven
def insertWithUnknownKey : Transaction := insertRowWithGeneratedKey cacheEntries
def updateOnPageSeven : Transaction := updateRow cacheEntries tupleOnPageSeven

#guard conflictsWith sequentialScanSelect insertOnAnotherPage
#guard conflictsWith sequentialScanSelect insertOnPageSeven
#guard conflictsWith sequentialScanSelect updateOnPageSeven

#guard !conflictsWith indexScanSelect insertOnAnotherPage
#guard conflictsWith indexScanSelect insertOnPageSeven
#guard conflictsWith indexScanSelect updateOnPageSeven

#guard !conflictsWith readWithoutReadSet insertOnAnotherPage
#guard !conflictsWith readWithoutReadSet insertOnPageSeven

#guard !conflictsWith insertOnPageSeven insertOnAnotherPage
#guard !conflictsWith (insertRow cacheEntries tupleOnPageSeven)
                      (insertRow cacheEntries tupleOnPageSeven)

#guard conflictsWith insertWithUnknownKey sequentialScanSelect
#guard conflictsWith insertWithUnknownKey indexScanSelect
#guard !conflictsWith insertWithUnknownKey insertOnAnotherPage

#guard conflictsWith (dropTable cacheEntries) readWithoutReadSet
#guard conflictsWith (dropTable cacheEntries) sequentialScanSelect
#guard !conflictsWith (dropTable otherTable) sequentialScanSelect

#guard !conflictsWith (createIndex cacheEntries) readWithoutReadSet
#guard conflictsWith (createIndex cacheEntries) insertOnPageSeven
#guard conflictsWith (vacuum cacheEntries) (vacuum cacheEntries)
#guard !conflictsWith (vacuum cacheEntries) readWithoutReadSet

#guard conflictsWith (selectForUpdate cacheEntries tupleOnPageSeven)
                     (selectForUpdate cacheEntries tupleOnPageSeven)

#guard invalidates insertOnPageSeven indexScanSelect
#guard !invalidates insertOnAnotherPage indexScanSelect
#guard invalidates insertOnAnotherPage sequentialScanSelect
#guard !invalidates indexScanSelect indexScanSelect
#guard !invalidates (dropTable cacheEntries) sequentialScanSelect

def transactionSamples : List Transaction :=
  [sequentialScanSelect, indexScanSelect, readWithoutReadSet, insertOnAnotherPage,
   insertOnPageSeven, insertWithUnknownKey, updateOnPageSeven, dropTable cacheEntries,
   createIndex cacheEntries, vacuum cacheEntries,
   selectForUpdate cacheEntries tupleOnPageSeven, []]

#guard transactionSamples.all fun left =>
  transactionSamples.all fun right => conflictsWith left right == conflictsWith right left

#guard transactionSamples.all fun other => !conflictsWith [] other

end TransactionTests
end PgSsiLocks
